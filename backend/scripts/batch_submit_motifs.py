"""
Batch-submit Foldseek motif jobs for all proteins that have no ProteinMotif record.
"""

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

def get_best_structure_file(protein_id: int, db) -> str | None:
    structures = db.query(Structure).filter(
        Structure.protein_id == protein_id
    ).order_by(Structure.source).all()
    for s in structures:
        if s.file_path and os.path.exists(s.file_path):
            return s.file_path
    return None

def submit_all_missing_motifs():
    db = SessionLocal()
    try:
        proteins = db.query(Protein).order_by(Protein.id).all()
        total = len(proteins)
        
        # Get all protein IDs that already have a successful motif record
        existing_motif_protein_ids = {
            m.protein_id for m in db.query(ProteinMotif.protein_id)
                                    .filter(ProteinMotif.status.in_(["completed", "pending"]))
                                    .all()
        }
        
        missing_proteins = [p for p in proteins if p.id not in existing_motif_protein_ids]
        missing_total = len(missing_proteins)
        
        logger.info(f"Found {missing_total} proteins without motif records out of {total} total.")
        
        done = 0
        failed = 0
        skipped = 0
        
        for i, p in enumerate(missing_proteins):
            file_path = get_best_structure_file(p.id, db)
            if not file_path:
                logger.warning(f"[{i+1}/{missing_total}] {p.uniprot_id} has no valid structure file. Skipping.")
                skipped += 1
                continue
                
            logger.info(f"[{i+1}/{missing_total}] Submitting Foldseek for {p.uniprot_id}...")
            
            try:
                # Release db connection before slow synchronous call
                db.close()
                submit_folddisco_job_async(p.id, file_path)
                db = SessionLocal()
                
                updated = db.query(ProteinMotif).filter(
                    ProteinMotif.protein_id == p.id
                ).first()
                if updated and updated.status == "completed":
                    done += 1
                    logger.info(f"  ✓ Completed")
                else:
                    failed += 1
                    logger.warning(f"  ✗ Failed or still pending")
                    
            except Exception as e:
                db = SessionLocal()
                failed += 1
                logger.error(f"  ✗ Error: {e}")
                
            # Rate limit
            time.sleep(3)
            
        logger.info(f"\n=== NEW MOTIFS COMPLETE === Done: {done} | Failed: {failed} | Skipped: {skipped}")
        
    finally:
        db.close()

if __name__ == "__main__":
    submit_all_missing_motifs()
