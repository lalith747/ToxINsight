"""
Compute physicochemical properties for all proteins in the VenomScope database.

This script should run AFTER protein ingestion (ingest_proteins_from_uniprot.py)
because it reads protein sequences from the database.

What it does:
  For each protein that doesn't have a ProteinProperty row yet, it computes:
    - Molecular weight (Da)
    - Isoelectric point (pI)
    - Net charge at pH 7.0
    - GRAVY (Grand Average of Hydropathicity)
    - Instability index (>40 = predicted unstable)
    - Aliphatic index (thermostability indicator)
    - Aromaticity (fraction of Phe + Trp + Tyr)
    - Extinction coefficient (assumes all Cys reduced, M⁻¹ cm⁻¹)

Uses Biopython's Bio.SeqUtils.ProtParam module for all calculations.

Key design decisions:
  - Idempotent: only processes proteins missing a ProteinProperty row.
  - Skips sequences with non-standard amino acids (X, B, Z, J, U, O)
    because ProtParam cannot handle them.
  - Batch commits for performance.
  - Safe to re-run after adding new proteins.

Run from the backend/ directory:
    python -m scripts.compute_properties
    python -m scripts.compute_properties --dry-run
"""

from __future__ import annotations

import argparse
import sys
from pathlib import Path

from Bio.SeqUtils.ProtParam import ProteinAnalysis

sys.path.append(str(Path(__file__).resolve().parents[1]))

from app.core.database import SessionLocal  # noqa: E402
from app.models.property import ProteinProperty  # noqa: E402
from app.models.protein import Protein  # noqa: E402
from scripts.utils import print_progress  # noqa: E402

# Amino acids that ProtParam cannot handle — if a sequence contains any of
# these, we skip it and log a warning rather than crashing.
NON_STANDARD_AAS = set("XBZJUO")


def _clean_sequence(sequence: str) -> str | None:
    """
    Validate and clean a protein sequence for ProtParam analysis.

    Returns:
        Cleaned uppercase sequence, or None if it contains non-standard residues.
    """
    seq = sequence.upper().strip()

    # Remove any whitespace or newlines that might be in the DB
    seq = "".join(seq.split())

    # Check for non-standard amino acids
    bad_chars = set(seq) & NON_STANDARD_AAS
    if bad_chars:
        return None

    # Check it's not empty
    if not seq:
        return None

    return seq


def compute_for_protein(sequence: str) -> dict[str, float | None]:
    """
    Compute all physicochemical properties for a single protein sequence.

    Args:
        sequence: Clean uppercase amino acid sequence (standard AAs only).

    Returns:
        Dict with property names as keys and computed values.
        Individual values may be None if computation fails for that property.
    """
    analysis = ProteinAnalysis(sequence)

    props: dict[str, float | None] = {}

    # Each property is wrapped in try/except individually so one failure
    # doesn't prevent computing the rest.

    try:
        props["molecular_weight"] = round(analysis.molecular_weight(), 2)
    except Exception:
        props["molecular_weight"] = None

    try:
        props["isoelectric_point"] = round(analysis.isoelectric_point(), 4)
    except Exception:
        props["isoelectric_point"] = None

    try:
        props["charge"] = round(analysis.charge_at_pH(7.0), 4)
    except Exception:
        props["charge"] = None

    try:
        props["gravy"] = round(analysis.gravy(), 4)
    except Exception:
        props["gravy"] = None

    try:
        props["instability_index"] = round(analysis.instability_index(), 4)
    except Exception:
        props["instability_index"] = None

    try:
        props["aliphatic_index"] = round(
            _compute_aliphatic_index(sequence), 4
        )
    except Exception:
        props["aliphatic_index"] = None

    try:
        props["aromaticity"] = round(analysis.aromaticity(), 6)
    except Exception:
        props["aromaticity"] = None

    try:
        # molar_extinction_coefficient() returns a tuple:
        # (Cys reduced, Cys oxidized). We use index [0] = Cys reduced.
        ext = analysis.molar_extinction_coefficient()
        props["extinction_coefficient"] = float(ext[0])
    except Exception:
        props["extinction_coefficient"] = None

    return props


def _compute_aliphatic_index(sequence: str) -> float:
    """
    Compute the aliphatic index manually.

    Formula:  AI = X(Ala) + a*X(Val) + b*(X(Ile) + X(Leu))
    where X(aa) = mole percent of that amino acid,
    a = 2.9, b = 3.9 (relative volumes of side chains).

    Biopython doesn't have a built-in aliphatic_index method in all versions,
    so we compute it ourselves for reliability.
    """
    length = len(sequence)
    if length == 0:
        return 0.0

    ala = sequence.count("A") / length * 100
    val = sequence.count("V") / length * 100
    ile = sequence.count("I") / length * 100
    leu = sequence.count("L") / length * 100

    return ala + 2.9 * val + 3.9 * (ile + leu)


def compute_all_properties(
    dry_run: bool = False,
    batch_size: int = 100,
) -> dict[str, int]:
    """
    Compute properties for all proteins that don't have them yet.

    Args:
        dry_run: If True, compute and print but don't write to DB.
        batch_size: Number of properties to commit in each batch.

    Returns:
        Dict with counts: {"computed", "skipped_existing", "skipped_nonstandard", "errors"}
    """
    db = SessionLocal()

    # Find all proteins that don't have a ProteinProperty row yet
    # This is the idempotency check — already-computed proteins are skipped.
    existing_ids = {
        pid for (pid,) in db.query(ProteinProperty.protein_id).all()
    }

    all_proteins = db.query(Protein.id, Protein.uniprot_id, Protein.sequence).all()
    to_process = [p for p in all_proteins if p.id not in existing_ids]

    total = len(to_process)
    print(f"\n{'='*60}")
    print(f"  Physicochemical Properties Computation")
    print(f"  Proteins to process: {total}")
    print(f"  Already computed:    {len(existing_ids)}")
    print(f"  Mode: {'DRY RUN' if dry_run else 'LIVE'}")
    print(f"{'='*60}\n")

    if total == 0:
        print("Nothing to do — all proteins already have properties.\n")
        db.close()
        return {"computed": 0, "skipped_existing": len(existing_ids),
                "skipped_nonstandard": 0, "errors": 0}

    computed, skipped_nonstandard, errors = 0, 0, 0
    batch_count = 0

    try:
        for i, (protein_id, uniprot_id, sequence) in enumerate(to_process):
            print_progress(i + 1, total, prefix="Properties")

            # ── Validate sequence ──
            clean_seq = _clean_sequence(sequence)
            if clean_seq is None:
                bad = set(sequence.upper()) & NON_STANDARD_AAS
                print(f"\n  [skip] {uniprot_id}: non-standard residues {bad}")
                skipped_nonstandard += 1
                continue

            # ── Compute ──
            try:
                props = compute_for_protein(clean_seq)
            except Exception as e:
                print(f"\n  [error] {uniprot_id}: computation failed ({e})")
                errors += 1
                continue

            if dry_run:
                print(f"\n  [dry] {uniprot_id}: MW={props['molecular_weight']} "
                      f"pI={props['isoelectric_point']} "
                      f"GRAVY={props['gravy']}")
                computed += 1
                continue

            # ── Create ProteinProperty row ──
            prop_row = ProteinProperty(
                protein_id=protein_id,
                molecular_weight=props["molecular_weight"],
                isoelectric_point=props["isoelectric_point"],
                charge=props["charge"],
                gravy=props["gravy"],
                instability_index=props["instability_index"],
                aliphatic_index=props["aliphatic_index"],
                aromaticity=props["aromaticity"],
                extinction_coefficient=props["extinction_coefficient"],
            )
            db.add(prop_row)
            computed += 1
            batch_count += 1

            # ── Batch commit ──
            if batch_count >= batch_size:
                db.commit()
                batch_count = 0

        # ── Commit remaining ──
        if batch_count > 0:
            db.commit()

    except KeyboardInterrupt:
        print("\n\n[interrupted] Committing work done so far...")
        try:
            db.commit()
        except Exception:
            db.rollback()
    except Exception:
        db.rollback()
        raise
    finally:
        db.close()

    results = {
        "computed": computed,
        "skipped_existing": len(existing_ids),
        "skipped_nonstandard": skipped_nonstandard,
        "errors": errors,
    }
    print(f"\n{'='*60}")
    print(f"  Results: computed={computed}, already_existed={len(existing_ids)}, "
          f"skipped_nonstandard={skipped_nonstandard}, errors={errors}")
    print(f"{'='*60}\n")
    return results


def main() -> None:
    parser = argparse.ArgumentParser(
        description="Compute physicochemical properties for VenomScope proteins.",
        formatter_class=argparse.RawDescriptionHelpFormatter,
        epilog="""
Examples:
  # Compute properties for all proteins missing them:
  python -m scripts.compute_properties

  # Dry run (compute but don't save):
  python -m scripts.compute_properties --dry-run
        """,
    )
    parser.add_argument(
        "--dry-run",
        action="store_true",
        help="Compute and print properties but don't write to database.",
    )
    parser.add_argument(
        "--batch-size",
        type=int,
        default=100,
        help="Number of property rows to commit per batch (default: 100).",
    )
    args = parser.parse_args()

    compute_all_properties(dry_run=args.dry_run, batch_size=args.batch_size)


if __name__ == "__main__":
    main()
