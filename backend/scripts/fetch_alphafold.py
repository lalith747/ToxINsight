"""
Fetch AlphaFold predicted structures for proteins in the VenomScope database.

This script should run AFTER protein ingestion (ingest_proteins_from_uniprot.py)
because it reads UniProt IDs from the proteins table.

What it does:
  For each protein in the database:
  1. Checks if an AlphaFold prediction exists via the AlphaFold DB API
  2. If yes, downloads the CIF file to data/structures/alphafold/
  3. Creates a Structure row with source=ALPHAFOLD and available quality metrics

AlphaFold DB API:
  - Endpoint: https://alphafold.ebi.ac.uk/api/prediction/{uniprot_id}
  - Returns: JSON array of predictions (usually 1 entry per UniProt ID)
  - Key fields: cifUrl, pdbUrl, paeImageUrl
  - No API key required (public API)
  - Rate limit: be respectful, we use 5 req/sec

Key design decisions:
  - Idempotent: skips proteins that already have an ALPHAFOLD structure row.
  - Downloads CIF (not PDB) because CIF is the modern standard.
  - If the API response doesn't include quality metrics (pLDDT, pTM, ipTM),
    those fields are left NULL — they can be extracted from the CIF later.
  - Files are saved as {uniprot_id}.cif for easy lookup.

Run from the backend/ directory:
    python -m scripts.fetch_alphafold
    python -m scripts.fetch_alphafold --dry-run
"""

from __future__ import annotations

import argparse
import sys
from pathlib import Path

import requests

sys.path.append(str(Path(__file__).resolve().parents[1]))

from app.core.database import SessionLocal  # noqa: E402
from app.models.protein import Protein  # noqa: E402
from app.models.structure import Structure, StructureSource  # noqa: E402
from scripts.utils import RateLimiter, print_progress  # noqa: E402

BASE_DIR = Path(__file__).resolve().parents[1]
ALPHAFOLD_API = "https://alphafold.ebi.ac.uk/api/prediction"
ALPHAFOLD_DIR = BASE_DIR / "data" / "structures" / "alphafold"


def fetch_alphafold_prediction(
    uniprot_id: str,
    session: requests.Session,
    rate_limiter: RateLimiter,
) -> dict | None:
    """
    Fetch the AlphaFold prediction metadata for a UniProt ID.

    The API returns a JSON array. We take the first entry (most complete model).

    Returns:
        First prediction dict from the API, or None if no prediction exists.
    """
    rate_limiter.wait()

    url = f"{ALPHAFOLD_API}/{uniprot_id}"
    try:
        resp = session.get(url, timeout=30)
    except requests.RequestException as e:
        print(f"\n  [error] Network error for {uniprot_id}: {e}")
        return None

    if resp.status_code == 404:
        return None
    if resp.status_code == 429:
        import time
        retry_after = int(resp.headers.get("Retry-After", 10))
        print(f"\n  [rate-limit] Waiting {retry_after}s...")
        time.sleep(retry_after)
        rate_limiter.wait()
        resp = session.get(url, timeout=30)

    if resp.status_code != 200:
        return None

    data = resp.json()
    if isinstance(data, list) and len(data) > 0:
        return data[0]
    return None


def download_cif_file(
    url: str,
    dest_path: Path,
    session: requests.Session,
    rate_limiter: RateLimiter,
) -> bool:
    """
    Download a CIF file from AlphaFold.

    Returns:
        True if download succeeded, False otherwise.
    """
    rate_limiter.wait()

    try:
        resp = session.get(url, timeout=60, stream=True)
        resp.raise_for_status()
    except requests.RequestException as e:
        print(f"\n  [error] Download failed for {dest_path.name}: {e}")
        return False

    dest_path.parent.mkdir(parents=True, exist_ok=True)
    with open(dest_path, "wb") as f:
        for chunk in resp.iter_content(chunk_size=8192):
            f.write(chunk)

    return True


def fetch_all_alphafold(
    dry_run: bool = False,
    batch_size: int = 50,
) -> dict[str, int]:
    """
    Fetch AlphaFold structures for all proteins in the database.

    Args:
        dry_run: If True, check API but don't download files or write to DB.
        batch_size: Number of structures to commit in each batch.

    Returns:
        Dict with counts: {"fetched", "skipped", "not_available", "errors"}
    """
    db = SessionLocal()

    # Find proteins that already have AlphaFold structures
    existing = {
        pid for (pid,) in db.query(Structure.protein_id).filter(
            Structure.source == StructureSource.ALPHAFOLD
        ).all()
    }

    all_proteins = db.query(Protein.id, Protein.uniprot_id).all()
    to_process = [p for p in all_proteins if p.id not in existing]

    total = len(to_process)
    print(f"\n{'='*60}")
    print(f"  AlphaFold Structure Fetcher")
    print(f"  Proteins to check:     {total}")
    print(f"  Already have AlphaFold: {len(existing)}")
    print(f"  Mode: {'DRY RUN' if dry_run else 'LIVE'}")
    print(f"{'='*60}\n")

    if total == 0:
        print("Nothing to do — all proteins already have AlphaFold entries.\n")
        db.close()
        return {"fetched": 0, "skipped": len(existing),
                "not_available": 0, "errors": 0}

    http_session = requests.Session()
    http_session.headers.update({
        "Accept": "application/json",
        "User-Agent": "VenomScope/1.0 (bioinformatics research)",
    })

    rate_limiter = RateLimiter(requests_per_second=5.0)

    fetched, not_available, errors = 0, 0, 0
    batch_count = 0

    try:
        for i, (protein_id, uniprot_id) in enumerate(to_process):
            print_progress(i + 1, total, prefix="AlphaFold")

            # ── Check AlphaFold API ──
            try:
                prediction = fetch_alphafold_prediction(
                    uniprot_id, http_session, rate_limiter
                )
            except Exception as e:
                print(f"\n  [error] {uniprot_id}: API check failed ({e})")
                errors += 1
                continue

            if prediction is None:
                not_available += 1
                continue

            # ── Extract metadata ──
            cif_url = prediction.get("cifUrl")
            if not cif_url:
                # Some older entries might only have pdbUrl
                cif_url = prediction.get("pdbUrl")
            if not cif_url:
                print(f"\n  [warn] {uniprot_id}: prediction exists but no download URL")
                not_available += 1
                continue

            # Quality metrics — field names vary across API versions
            plddt = prediction.get("globalMetrics", {}).get("ptm") if prediction.get("globalMetrics") else None
            ptm = prediction.get("globalMetrics", {}).get("ptm") if prediction.get("globalMetrics") else None
            iptm = prediction.get("globalMetrics", {}).get("iptm") if prediction.get("globalMetrics") else None

            # Try alternative field locations
            if plddt is None:
                plddt = prediction.get("plddt")
            if ptm is None:
                ptm = prediction.get("ptm")
            if iptm is None:
                iptm = prediction.get("iptm")

            if dry_run:
                print(f"\n  [dry] {uniprot_id}: AlphaFold available at {cif_url}")
                if plddt or ptm:
                    print(f"         Metrics: pLDDT={plddt} pTM={ptm} ipTM={iptm}")
                fetched += 1
                continue

            # ── Download CIF file ──
            dest_path = ALPHAFOLD_DIR / f"{uniprot_id}.cif"
            if dest_path.exists():
                print(f"\n  [skip] {uniprot_id}: CIF file already exists at {dest_path.name}")
            else:
                success = download_cif_file(cif_url, dest_path, http_session, rate_limiter)
                if not success:
                    errors += 1
                    continue

            # ── Create Structure row ──
            try:
                structure_row = Structure(
                    protein_id=protein_id,
                    source=StructureSource.ALPHAFOLD,
                    pdb_id=None,  # AlphaFold structures don't have PDB IDs
                    method="AlphaFold prediction",
                    resolution=None,  # not applicable for predictions
                    chains=None,
                    ligands=None,
                    plddt=plddt,
                    ptm=ptm,
                    iptm=iptm,
                    file_path=str(dest_path.relative_to(BASE_DIR)),
                )
                db.add(structure_row)
                fetched += 1
                batch_count += 1

                # ── Batch commit ──
                if batch_count >= batch_size:
                    db.commit()
                    batch_count = 0

            except Exception as e:
                print(f"\n  [error] {uniprot_id}: DB insert failed ({e})")
                db.rollback()
                errors += 1
                batch_count = 0
                continue

        # ── Commit remaining ──
        if batch_count > 0:
            db.commit()

    except KeyboardInterrupt:
        print("\n\n[interrupted] Committing work done so far...")
        try:
            db.commit()
        except Exception:
            db.rollback()
    finally:
        db.close()
        http_session.close()

    results = {
        "fetched": fetched,
        "skipped": len(existing),
        "not_available": not_available,
        "errors": errors,
    }
    print(f"\n{'='*60}")
    print(f"  Results: fetched={fetched}, already_existed={len(existing)}, "
          f"not_available={not_available}, errors={errors}")
    print(f"{'='*60}\n")
    return results


def main() -> None:
    parser = argparse.ArgumentParser(
        description="Fetch AlphaFold predicted structures for VenomScope proteins.",
        formatter_class=argparse.RawDescriptionHelpFormatter,
        epilog="""
Examples:
  # Fetch AlphaFold structures for all proteins:
  python -m scripts.fetch_alphafold

  # Dry run (check availability without downloading):
  python -m scripts.fetch_alphafold --dry-run
        """,
    )
    parser.add_argument(
        "--dry-run",
        action="store_true",
        help="Check AlphaFold availability but don't download or write to DB.",
    )
    parser.add_argument(
        "--batch-size",
        type=int,
        default=50,
        help="Number of structures to commit per batch (default: 50).",
    )
    args = parser.parse_args()

    fetch_all_alphafold(dry_run=args.dry_run, batch_size=args.batch_size)


if __name__ == "__main__":
    main()
