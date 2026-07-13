"""
Retry failed Foldseek motif searches with proper rate limiting.
Runs sequentially — one job at a time — to avoid 429 Too Many Requests.
"""
from __future__ import annotations

import sys
import os
import time
import logging

sys.path.insert(0, os.path.dirname(os.path.dirname(os.path.abspath(__file__))))

from app.core.database import SessionLocal
from app.models.protein import Protein
from app.models.structure import Structure
from app.models.analysis import ProteinMotif
from app.services.foldseek_service import submit_folddisco_job_async

logging.basicConfig(level=logging.INFO, format="%(asctime)s %(levelname)s %(message)s")
logger = logging.getLogger(__name__)


def get_structure_file(protein_id: int, db) -> str | None:
    structs = db.query(Structure).filter(
        Structure.protein_id == protein_id
    ).order_by(Structure.source).all()
    for s in structs:
        if s.file_path and os.path.exists(s.file_path):
            return s.file_path
    return None


def retry_failed_motifs(limit: int = 0):
    db = SessionLocal()
    try:
        query = db.query(ProteinMotif).filter(ProteinMotif.status == "failed")
        if limit > 0:
            query = query.limit(limit)
        failed = query.all()
        total = len(failed)
        logger.info(f"Found {total} failed motif jobs to retry")

        done = 0
        still_failed = 0

        for i, motif in enumerate(failed):
            protein = db.query(Protein).filter(Protein.id == motif.protein_id).first()
            label = protein.uniprot_id if protein else f"protein_{motif.protein_id}"

            file_path = get_structure_file(motif.protein_id, db)
            if not file_path:
                logger.warning(f"[{i+1}/{total}] {label}: no structure file, skipping")
                still_failed += 1
                continue

            logger.info(f"[{i+1}/{total}] Submitting Foldseek for {label} ...")
            db.close()  # Release session before blocking call

            try:
                submit_folddisco_job_async(motif.protein_id, file_path)
            except Exception as e:
                logger.error(f"  ✗ Exception: {e}")

            # Reopen session to check result
            db = SessionLocal()
            updated = db.query(ProteinMotif).filter(
                ProteinMotif.protein_id == motif.protein_id
            ).first()

            if updated and updated.status == "completed":
                done += 1
                logger.info(f"  ✓ Done")
            else:
                still_failed += 1
                err = (updated.motifs_data or {}).get("error", "unknown") if updated else "no record"
                logger.warning(f"  ✗ Still failed: {err[:80]}")

            # Rate limit: wait 5s between jobs to avoid 429
            if i < total - 1:
                logger.info("  Waiting 5s before next job...")
                time.sleep(5)

        logger.info(
            f"\n=== MOTIFS RETRY COMPLETE === "
            f"Done: {done} | Still failed: {still_failed}"
        )
    finally:
        db.close()


if __name__ == "__main__":
    import argparse
    parser = argparse.ArgumentParser()
    parser.add_argument("--limit", type=int, default=0, help="Max jobs to retry (0=all)")
    args = parser.parse_args()
    retry_failed_motifs(limit=args.limit)
