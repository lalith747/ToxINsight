import httpx
import asyncio
import logging
from sqlalchemy.orm import Session
from app.models.analysis import ProteinMotif
from app.models.protein import Protein
import os

logger = logging.getLogger(__name__)

FOLDSEEK_BASE_URL = "https://search.foldseek.com/api"
MAX_RETRIES = 60
POLL_INTERVAL = 5  # seconds

async def run_folddisco_job(protein_id: int, file_path: str, db: Session):
    """Executes the Folddisco (Foldseek) structural motif search."""
    
    # Update status to pending
    motif_record = db.query(ProteinMotif).filter(ProteinMotif.protein_id == protein_id).first()
    if not motif_record:
        motif_record = ProteinMotif(protein_id=protein_id, status="pending")
        db.add(motif_record)
    else:
        motif_record.status = "pending"
    db.commit()

    try:
        async with httpx.AsyncClient(timeout=60.0) as client:
            # 1. Submit ticket
            logger.info(f"Uploading {file_path} to Foldseek for folddisco...")
            
            with open(file_path, "rb") as f:
                files = {"q": (os.path.basename(file_path), f)}
                data = {
                    "mode": "folddisco",
                    "database[]": ["pdb", "afdb50"]
                }
                
                ticket_resp = await client.post(
                    f"{FOLDSEEK_BASE_URL}/ticket",
                    data=data,
                    files=files
                )
            
            ticket_resp.raise_for_status()
            ticket_data = ticket_resp.json()
            
            ticket_id = ticket_data.get("id")
            if not ticket_id:
                raise Exception(f"No ticket ID returned from Foldseek: {ticket_data}")
                
            motif_record.job_id = ticket_id
            db.commit()
            
            # 2. Poll for completion
            completed = False
            for _ in range(MAX_RETRIES):
                poll_resp = await client.get(f"{FOLDSEEK_BASE_URL}/ticket/{ticket_id}")
                poll_resp.raise_for_status()
                poll_data = poll_resp.json()
                
                status = poll_data.get("status")
                if status == "COMPLETE":
                    completed = True
                    break
                elif status == "ERROR":
                    raise Exception(f"Foldseek job failed: {poll_data}")
                
                await asyncio.sleep(POLL_INTERVAL)
                
            if not completed:
                raise Exception("Timeout waiting for Foldseek job to complete.")
                
            # 3. Fetch results
            result_resp = await client.get(f"{FOLDSEEK_BASE_URL}/result/{ticket_id}/0")
            result_resp.raise_for_status()
            result_data = result_resp.json()
            
            # 4. Save to DB
            motif_record.motifs_data = result_data
            motif_record.status = "completed"
            db.commit()
            logger.info(f"Folddisco completed successfully for protein {protein_id}")
            
    except Exception as e:
        logger.error(f"Folddisco job failed for protein {protein_id}: {str(e)}")
        motif_record.status = "failed"
        motif_record.motifs_data = {"error": str(e)}
        db.commit()

def submit_folddisco_job_async(protein_id: int, file_path: str, db: Session):
    """Wrapper to run the async job in a sync background task."""
    asyncio.run(run_folddisco_job(protein_id, file_path, db))
