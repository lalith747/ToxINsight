import requests
import time
import logging
import os
from app.core.database import SessionLocal
from app.models.analysis import ProteinPocket

logger = logging.getLogger(__name__)

DOGSITE_BASE_URL = "https://proteins.plus/api"
MAX_RETRIES = 60
POLL_INTERVAL = 5  # seconds

def upload_structure_to_proteins_plus(file_path: str) -> str:
    """Uploads a structure file to proteins.plus and returns the internal ID."""
    with open(file_path, "rb") as f:
        file_bytes = f.read()
        
    files = {"pdb_file[pathvar]": (os.path.basename(file_path), file_bytes)}
    response = requests.post(
        f"{DOGSITE_BASE_URL}/pdb_files_rest",
        files=files,
        headers={"Accept": "application/json"},
        timeout=30
    )
    
    response.raise_for_status()
    data = response.json()
    
    if "id" in data:
        return data["id"]
    elif "location" in data:
        location_url = data["location"]
        for _ in range(MAX_RETRIES):
            poll_resp = requests.get(location_url, timeout=30)
            poll_resp.raise_for_status()
            poll_data = poll_resp.json()
            if poll_data.get("status_code") == 200:
                return poll_data["id"]
            time.sleep(POLL_INTERVAL)
        raise Exception("Timeout waiting for proteins.plus to process uploaded file.")
    else:
        raise Exception(f"Unexpected response from proteins.plus upload: {data}")


def parse_dogsite_result_table(url: str) -> list:
    """Downloads and parses the DoGSite3 result table (TXT format) into JSON."""
    resp = requests.get(url, timeout=30)
    resp.raise_for_status()
    lines = resp.text.strip().split("\n")
    if not lines:
        return []
    
    headers = lines[0].strip().split("\t")
    pockets = []
    for line in lines[1:]:
        values = line.strip().split("\t")
        pocket_dict = dict(zip(headers, values))
        pockets.append(pocket_dict)
    
    return pockets


def submit_dogsite_job_async(protein_id: int, file_path: str):
    """Executes the full DoGSite3 workflow synchronously in a background thread."""
    db = SessionLocal()
    
    # Update status to pending
    pocket_record = db.query(ProteinPocket).filter(ProteinPocket.protein_id == protein_id).first()
    if not pocket_record:
        pocket_record = ProteinPocket(protein_id=protein_id, status="pending")
        db.add(pocket_record)
    else:
        pocket_record.status = "pending"
    db.commit()

    try:
        # 1. Upload file
        logger.info(f"Uploading {file_path} to proteins.plus...")
        internal_id = upload_structure_to_proteins_plus(file_path)
        
        # 2. Submit DoGSite3 job
        payload = {
            "dogsite3": {
                "pdbCode": internal_id,
                "analysisDetail": "1",
                "bindingSitePredictionGranularity": "1",
                "ligand": "",
                "chain": "",
                "ligandBias": "0"
            }
        }
        submit_resp = requests.post(
            f"{DOGSITE_BASE_URL}/dogsite3_rest",
            json=payload,
            headers={"Accept": "application/json", "Content-Type": "application/json"},
            timeout=30
        )
        submit_resp.raise_for_status()
        submit_data = submit_resp.json()
        
        if submit_data.get("status_code") == 400:
            raise Exception(f"Job submission failed: {submit_data.get('message')}")
            
        location_url = submit_data.get("location")
        if not location_url:
            raise Exception("No location URL provided for job polling.")
            
        pocket_record.job_id = location_url.split("/")[-1]
        db.commit()
        
        # 3. Poll for completion
        completed = False
        result_data = None
        for _ in range(MAX_RETRIES):
            poll_resp = requests.get(location_url, timeout=30)
            poll_resp.raise_for_status()
            poll_data = poll_resp.json()
            
            status_code = poll_data.get("status_code")
            if status_code == 200:
                completed = True
                result_data = poll_data
                break
            elif status_code != 202:
                raise Exception(f"Unexpected status code during polling: {status_code}")
            
            time.sleep(POLL_INTERVAL)
            
        if not completed:
            raise Exception("Timeout waiting for DoGSite3 job to complete.")
            
        # 4. Parse results
        result_table_url = result_data.get("result_table")
        if not result_table_url:
            raise Exception("No result table URL found in completed job.")
            
        pockets_json = parse_dogsite_result_table(result_table_url)
        
        # 5. Save to DB
        pocket_record.pockets_data = pockets_json
        pocket_record.status = "completed"
        db.commit()
        logger.info(f"DoGSite3 completed successfully for protein {protein_id}")
        
    except Exception as e:
        logger.error(f"DoGSite3 job failed for protein {protein_id}: {str(e)}")
        pocket_record.status = "failed"
        pocket_record.pockets_data = {"error": str(e)}
        db.commit()
    finally:
        db.close()
