"""
Ingest locally downloaded experimental structure files (PDB or mmCIF, from RCSB)
into the `structures` table.

Supports two modes:
  1. AUTO-PARSE (default): Filenames follow the pattern UniProtID_PDBID.cif
     (e.g. P0C1Z0_1JD0.cif). The script extracts both IDs from the filename
     — no CSV mapping needed.
  2. CSV MAPPING (fallback): If filenames are just PDB IDs (e.g. 1JD0.cif),
     fill in data/mapping/pdb_uniprot_map.csv and use --use-csv.

Run from the backend/ directory:
    python -m scripts.ingest_structures [--source-dir PATH] [--use-csv] [--dry-run]

Flags:
    --source-dir   Directory containing structure files (default: data/structures/experimental/)
    --use-csv      Use CSV mapping file instead of filename auto-parsing
    --dry-run      Print what would be done without writing to the database
    --batch-size   Number of structures to commit at once (default: 50)
"""

from __future__ import annotations

import argparse
import csv
import sys
from pathlib import Path

from Bio.PDB import MMCIFParser, PDBParser
from Bio.PDB.MMCIF2Dict import MMCIF2Dict

sys.path.append(str(Path(__file__).resolve().parents[1]))

from app.core.database import SessionLocal  # noqa: E402
from app.models.protein import Protein  # noqa: E402
from app.models.structure import Structure, StructureSource  # noqa: E402
from scripts.utils import (  # noqa: E402
    CRYSTALLIZATION_ARTIFACTS,
    parse_structure_filename,
    print_progress,
    scan_structure_files,
)

BASE_DIR = Path(__file__).resolve().parents[1]
MAPPING_FILE = BASE_DIR / "data" / "mapping" / "pdb_uniprot_map.csv"


def find_structure_file(pdb_id: str, source_dir: Path) -> Path | None:
    """Look for a structure file by PDB ID in the given directory."""
    for ext in (".cif", ".pdb", ".ent"):
        candidate = source_dir / f"{pdb_id}{ext}"
        if candidate.exists():
            return candidate
    return None


def parse_cif(path: Path) -> dict:
    """Extract method, resolution, chains, ligands from an mmCIF file."""
    mmcif_dict = MMCIF2Dict(str(path))

    method = mmcif_dict.get("_exptl.method", [None])[0]

    resolution = None
    for key in ("_refine.ls_d_res_high", "_reflns.d_resolution_high"):
        if key in mmcif_dict:
            try:
                resolution = float(mmcif_dict[key][0])
                break
            except (ValueError, TypeError):
                continue

    parser = MMCIFParser(QUIET=True)
    structure = parser.get_structure(path.stem, str(path))

    chains: set[str] = set()
    ligands: set[str] = set()
    for model in structure:
        for chain in model:
            chains.add(chain.id)
            for residue in chain:
                hetflag = residue.id[0]
                if hetflag.strip() and residue.resname not in CRYSTALLIZATION_ARTIFACTS:
                    ligands.add(residue.resname)
        break  # only need the first model

    return {
        "method": method,
        "resolution": resolution,
        "chains": ",".join(sorted(chains)),
        "ligands": ",".join(sorted(ligands)) if ligands else None,
    }


def parse_pdb(path: Path) -> dict:
    """Extract method, resolution, chains, ligands from a legacy .pdb file."""
    parser = PDBParser(QUIET=True)
    structure = parser.get_structure(path.stem, str(path))
    header = structure.header

    chains: set[str] = set()
    ligands: set[str] = set()
    for model in structure:
        for chain in model:
            chains.add(chain.id)
            for residue in chain:
                hetflag = residue.id[0]
                if hetflag.strip() and residue.resname not in CRYSTALLIZATION_ARTIFACTS:
                    ligands.add(residue.resname)
        break

    return {
        "method": header.get("structure_method"),
        "resolution": header.get("resolution"),
        "chains": ",".join(sorted(chains)),
        "ligands": ",".join(sorted(ligands)) if ligands else None,
    }


def _load_entries_from_filenames(source_dir: Path) -> list[tuple[str, str, Path]]:
    """Auto-parse UniProt ID and PDB ID from filenames like P0C1Z0_1JD0.cif."""
    return scan_structure_files(source_dir)


def _load_entries_from_csv(source_dir: Path) -> list[tuple[str, str, Path]]:
    """Load mapping from the CSV file and resolve file paths."""
    if not MAPPING_FILE.exists():
        print(f"[error] Mapping file not found: {MAPPING_FILE}")
        return []

    entries: list[tuple[str, str, Path]] = []
    with open(MAPPING_FILE, newline="") as f:
        # Filter out comment lines before passing to DictReader
        lines = [row for row in f if row.strip() and not row.strip().startswith("#")]
    
    # Re-parse filtered lines
    import io
    reader = csv.DictReader(io.StringIO("".join(lines)))
    for row in reader:
        pdb_id = row["pdb_id"].strip().upper()
        uniprot_id = row["uniprot_id"].strip()
        file_path = find_structure_file(pdb_id, source_dir)
        if file_path is None:
            print(f"[skip] {pdb_id}: no file found in {source_dir}")
            continue
        entries.append((uniprot_id, pdb_id, file_path))

    return entries


def ingest(
    source_dir: Path,
    use_csv: bool = False,
    dry_run: bool = False,
    batch_size: int = 50,
) -> dict[str, int]:
    """
    Main ingestion function.

    Returns:
        dict with counts: {"ingested": N, "skipped": N, "errors": N}
    """
    # Load entries
    if use_csv:
        entries = _load_entries_from_csv(source_dir)
    else:
        entries = _load_entries_from_filenames(source_dir)

    if not entries:
        print("[warn] No structure entries found. Check your source directory and filenames.")
        return {"ingested": 0, "skipped": 0, "errors": 0}

    print(f"\nFound {len(entries)} structure file(s) to process.\n")

    if dry_run:
        print("=== DRY RUN — no database writes ===\n")

    db = SessionLocal()
    ingested, skipped, errors = 0, 0, 0
    pending: list[Structure] = []

    try:
        for i, (uniprot_id, pdb_id, file_path) in enumerate(entries):
            print_progress(i + 1, len(entries), prefix="Structures")

            # Check protein exists
            protein = db.query(Protein).filter(Protein.uniprot_id == uniprot_id).first()
            if protein is None:
                print(f"  [skip] {pdb_id}: no protein with uniprot_id={uniprot_id}")
                skipped += 1
                continue

            # Check for duplicate
            existing = db.query(Structure).filter(
                Structure.protein_id == protein.id, Structure.pdb_id == pdb_id
            ).first()
            if existing:
                print(f"  [skip] {pdb_id}: already recorded for {uniprot_id}")
                skipped += 1
                continue

            # Parse structure file
            try:
                if file_path.suffix == ".cif":
                    meta = parse_cif(file_path)
                else:
                    meta = parse_pdb(file_path)
            except Exception as exc:
                print(f"  [error] {pdb_id}: parse failed ({exc})")
                errors += 1
                continue

            if dry_run:
                print(f"  [dry] {pdb_id} -> {uniprot_id} | method={meta['method']} "
                      f"resolution={meta['resolution']} chains={meta['chains']} "
                      f"ligands={meta['ligands']}")
                ingested += 1
                continue

            structure_row = Structure(
                protein_id=protein.id,
                source=StructureSource.EXPERIMENTAL,
                pdb_id=pdb_id,
                method=meta["method"],
                resolution=meta["resolution"],
                chains=meta["chains"],
                ligands=meta["ligands"],
                file_path=str(file_path.resolve().relative_to(BASE_DIR)),
            )
            pending.append(structure_row)
            ingested += 1

            print(f"  [ok] {pdb_id} -> {uniprot_id} | method={meta['method']} "
                  f"resolution={meta['resolution']} chains={meta['chains']} "
                  f"ligands={meta['ligands']}")

            # Batch commit
            if len(pending) >= batch_size:
                db.add_all(pending)
                db.commit()
                pending.clear()

        # Commit remaining
        if pending:
            db.add_all(pending)
            db.commit()
            pending.clear()

    except KeyboardInterrupt:
        print("\n\n[interrupted] Committing work done so far...")
        if pending:
            db.add_all(pending)
            db.commit()
    except Exception:
        db.rollback()
        raise
    finally:
        db.close()

    results = {"ingested": ingested, "skipped": skipped, "errors": errors}
    print(f"\nDone. Ingested: {ingested}, skipped: {skipped}, errors: {errors}")
    return results


def main():
    parser = argparse.ArgumentParser(
        description="Ingest experimental structure files into the VenomScope database."
    )
    parser.add_argument(
        "--source-dir",
        type=Path,
        default=BASE_DIR / "data" / "structures" / "experimental",
        help="Directory containing PDB/CIF structure files",
    )
    parser.add_argument(
        "--use-csv",
        action="store_true",
        help="Use CSV mapping file instead of auto-parsing filenames",
    )
    parser.add_argument(
        "--dry-run",
        action="store_true",
        help="Print what would be done without writing to the database",
    )
    parser.add_argument(
        "--batch-size",
        type=int,
        default=50,
        help="Number of structures to commit in each batch (default: 50)",
    )
    args = parser.parse_args()

    if not args.source_dir.exists():
        print(f"[error] Source directory does not exist: {args.source_dir}")
        sys.exit(1)

    ingest(
        source_dir=args.source_dir,
        use_csv=args.use_csv,
        dry_run=args.dry_run,
        batch_size=args.batch_size,
    )


if __name__ == "__main__":
    main()
