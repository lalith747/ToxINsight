"""
Batch-run all pending analyses: local pockets + retry failed Foldseek motifs.
Pockets run 100% locally (fast). Foldseek is rate-limited to avoid 429s.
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
from app.models.analysis import ProteinPocket, ProteinMotif
from app.services.pocket_service import detect_pockets

logging.basicConfig(level=logging.INFO, format="%(asctime)s %(levelname)s %(message)s")
logger = logging.getLogger(__name__)


def get_best_structure_file(protein_id: int, db) -> str | None:
    structures = db.query(Structure).filter(
        Structure.protein_id == protein_id
    ).order_by(Structure.source).all()
    for s in structures:
        if s.file_path and os.path.exists(s.file_path):
            return s.file_path
    return None


def run_all_pockets():
    """Run local pocket detection for every protein that doesn't have completed pockets."""
    db = SessionLocal()
    try:
        proteins = db.query(Protein).order_by(Protein.id).all()
        total = len(proteins)
        done = 0
        skipped = 0
        failed = 0

        for i, p in enumerate(proteins):
            # Check if already completed
            existing = db.query(ProteinPocket).filter(
                ProteinPocket.protein_id == p.id,
                ProteinPocket.status == "completed"
            ).first()
            if existing:
                skipped += 1
                continue

            file_path = get_best_structure_file(p.id, db)
            if not file_path:
                skipped += 1
                continue

            try:
                pockets = detect_pockets(file_path)

                # Upsert
                record = db.query(ProteinPocket).filter(
                    ProteinPocket.protein_id == p.id
                ).first()
                if not record:
                    record = ProteinPocket(protein_id=p.id)
                    db.add(record)

                record.pockets_data = pockets
                record.status = "completed"
                db.commit()
                done += 1
                logger.info(
                    f"[{i+1}/{total}] Protein {p.uniprot_id}: "
                    f"{len(pockets)} pockets found"
                )
            except Exception as e:
                logger.error(f"[{i+1}/{total}] Protein {p.uniprot_id} FAILED: {e}")
                record = db.query(ProteinPocket).filter(
                    ProteinPocket.protein_id == p.id
                ).first()
                if not record:
                    record = ProteinPocket(protein_id=p.id)
                    db.add(record)
                record.status = "failed"
                record.pockets_data = {"error": str(e)}
                db.commit()
                failed += 1

        logger.info(f"\n=== POCKETS COMPLETE === Done: {done} | Skipped: {skipped} | Failed: {failed}")
    finally:
        db.close()


def retry_failed_motifs():
    """Retry Foldseek for proteins where it previously failed (rate-limited)."""
    from app.services.foldseek_service import submit_folddisco_job_async

    db = SessionLocal()
    try:
        failed_motifs = db.query(ProteinMotif).filter(
            ProteinMotif.status == "failed"
        ).all()
        total = len(failed_motifs)
        logger.info(f"Found {total} failed motif jobs to retry")

        done = 0
        still_failed = 0

        for i, motif in enumerate(failed_motifs):
            protein = db.query(Protein).filter(Protein.id == motif.protein_id).first()
            if not protein:
                continue

            file_path = get_best_structure_file(motif.protein_id, db)
            if not file_path:
                continue

            logger.info(
                f"[{i+1}/{total}] Retrying Foldseek for {protein.uniprot_id} ..."
            )

            try:
                # Run synchronously (submit_folddisco_job_async creates its own DB session)
                db.close()  # Release our session so the service can use its own
                submit_folddisco_job_async(motif.protein_id, file_path)
                db = SessionLocal()  # Reopen

                # Check result
                updated = db.query(ProteinMotif).filter(
                    ProteinMotif.protein_id == motif.protein_id
                ).first()
                if updated and updated.status == "completed":
                    done += 1
                    logger.info(f"  ✓ Completed")
                else:
                    still_failed += 1
                    logger.warning(f"  ✗ Still failed")

            except Exception as e:
                db = SessionLocal()
                still_failed += 1
                logger.error(f"  ✗ Error: {e}")

            # Rate limit: Foldseek allows ~1 request per 2 seconds
            time.sleep(3)

        logger.info(
            f"\n=== MOTIFS RETRY COMPLETE === "
            f"Done: {done} | Still failed: {still_failed}"
        )
    finally:
        db.close()


if __name__ == "__main__":
    import argparse
    parser = argparse.ArgumentParser(description="Batch-run analyses")
    parser.add_argument("--pockets", action="store_true", help="Run local pocket detection")
    parser.add_argument("--motifs", action="store_true", help="Retry failed Foldseek motifs")
    parser.add_argument("--all", action="store_true", help="Run everything")
    args = parser.parse_args()

    if args.all or args.pockets:
        run_all_pockets()

    if args.all or args.motifs:
        retry_failed_motifs()

    if not (args.all or args.pockets or args.motifs):
        print("Usage: python batch_analysis.py --pockets | --motifs | --all")
