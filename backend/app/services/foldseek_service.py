import requests
import time
import logging
import os
from app.core.database import SessionLocal
from app.models.analysis import ProteinMotif

logger = logging.getLogger(__name__)

FOLDSEEK_BASE_URL = "https://search.foldseek.com/api"
MAX_RETRIES = 60
POLL_INTERVAL = 5  # seconds

def submit_folddisco_job_async(protein_id: int, file_path: str):
    """Executes the Foldseek structural motif search synchronously in a background thread."""
    db = SessionLocal()
    
    # Update status to pending
    motif_record = db.query(ProteinMotif).filter(ProteinMotif.protein_id == protein_id).first()
    if not motif_record:
        motif_record = ProteinMotif(protein_id=protein_id, status="pending")
        db.add(motif_record)
    else:
        motif_record.status = "pending"
    db.commit()

    try:
        logger.info(f"Uploading {file_path} to Foldseek...")
        with open(file_path, "rb") as f:
            file_bytes = f.read()
            
        data = (
            ("mode", "3diaa"),
            ("database[]", "pdb100"),
            ("database[]", "afdb50")
        )
        files = {"q": (os.path.basename(file_path), file_bytes)}
        
        max_ticket_retries = 3
        for attempt in range(max_ticket_retries):
            ticket_resp = requests.post(
                f"{FOLDSEEK_BASE_URL}/ticket",
                data=data,
                files=files,
                timeout=30
            )
            if ticket_resp.status_code == 429:
                sleep_time = 30 * (attempt + 1)
                logger.warning(f"Rate limit hit (429). Sleeping for {sleep_time} seconds before retry...")
                time.sleep(sleep_time)
                continue
            ticket_resp.raise_for_status()
            break
            
        ticket_data = ticket_resp.json()
        
        ticket_id = ticket_data.get("id")
        if not ticket_id:
            raise Exception(f"No ticket ID returned from Foldseek: {ticket_data}")
            
        motif_record.job_id = ticket_id
        db.commit()
        
        # 2. Poll for completion
        completed = False
        for _ in range(MAX_RETRIES):
            poll_resp = requests.get(f"{FOLDSEEK_BASE_URL}/ticket/{ticket_id}", timeout=30)
            poll_resp.raise_for_status()
            poll_data = poll_resp.json()
            
            status = poll_data.get("status")
            if status == "COMPLETE":
                completed = True
                break
            elif status == "ERROR":
                raise Exception(f"Foldseek job failed: {poll_data}")
            
            time.sleep(POLL_INTERVAL)
            
        if not completed:
            raise Exception("Timeout waiting for Foldseek job to complete.")
            
        # 3. Fetch results
        result_resp = requests.get(f"{FOLDSEEK_BASE_URL}/result/{ticket_id}/0", timeout=30)
        result_resp.raise_for_status()
        result_data = result_resp.json()
        
        # 4. Save to DB
        motif_record.motifs_data = result_data
        motif_record.status = "completed"
        db.commit()
        logger.info(f"Foldseek completed successfully for protein {protein_id}")
            
    except Exception as e:
        logger.error(f"Foldseek job failed for protein {protein_id}: {str(e)}")
        motif_record.status = "failed"
        motif_record.motifs_data = {"error": str(e)}
        db.commit()
    finally:
        db.close()
