from fastapi import APIRouter, Depends, HTTPException, BackgroundTasks, status
from sqlalchemy.orm import Session

from app.core.database import get_db
from app.models.protein import Protein
from app.models.structure import Structure
from app.models.analysis import ProteinPocket, ProteinMotif
from app.services.dogsite_service import submit_dogsite_job_async
from app.services.foldseek_service import submit_folddisco_job_async
from app.services.analysis_manager import trigger_full_analysis
import os

router = APIRouter(prefix="/analysis", tags=["analysis"])

def get_best_structure_file(protein_id: int, db: Session) -> str:
    # Prefer experimental over AlphaFold
    structures = db.query(Structure).filter(Structure.protein_id == protein_id).order_by(Structure.source).all()
    if not structures:
        raise HTTPException(status_code=404, detail="No structure found for this protein.")
    
    for struct in structures:
        if struct.file_path and os.path.exists(struct.file_path):
            return struct.file_path
            
    raise HTTPException(status_code=404, detail="Structure file not found on disk.")

@router.post("/{protein_id}")
def run_full_analysis(protein_id: int, background_tasks: BackgroundTasks, db: Session = Depends(get_db)):
    """
    Triggers or checks the status of all analysis tools for a protein.
    Returns a combined status object.
    """
    return trigger_full_analysis(protein_id, background_tasks, db)

@router.post("/pockets/{protein_id}")
def analyze_pockets(protein_id: int, background_tasks: BackgroundTasks, db: Session = Depends(get_db)):
    """Triggers or checks the status of DoGSite3 pocket prediction."""
    protein = db.query(Protein).filter(Protein.id == protein_id).first()
    if not protein:
        raise HTTPException(status_code=404, detail="Protein not found")
        
    pocket_record = db.query(ProteinPocket).filter(ProteinPocket.protein_id == protein_id).first()
    if pocket_record and pocket_record.status in ["pending", "completed"]:
        return {"status": pocket_record.status, "message": f"Job is {pocket_record.status}"}
        
    file_path = get_best_structure_file(protein_id, db)
    background_tasks.add_task(submit_dogsite_job_async, protein_id, file_path)
    
    return {"status": "pending", "message": "Job submitted in background."}


@router.get("/pockets/{protein_id}")
def get_pockets(protein_id: int, db: Session = Depends(get_db)):
    """Retrieves the DoGSite3 prediction results."""
    pocket_record = db.query(ProteinPocket).filter(ProteinPocket.protein_id == protein_id).first()
    if not pocket_record:
        raise HTTPException(status_code=404, detail="No pocket analysis found. Trigger a POST request first.")
        
    if pocket_record.status == "failed":
        raise HTTPException(status_code=500, detail="Job failed during processing.")
        
    return {
        "status": pocket_record.status,
        "job_id": pocket_record.job_id,
        "computed_at": pocket_record.computed_at,
        "pockets": pocket_record.pockets_data if pocket_record.status == "completed" else None
    }


@router.post("/motifs/{protein_id}")
def analyze_motifs(protein_id: int, background_tasks: BackgroundTasks, db: Session = Depends(get_db)):
    """Triggers or checks the status of Folddisco motif search."""
    protein = db.query(Protein).filter(Protein.id == protein_id).first()
    if not protein:
        raise HTTPException(status_code=404, detail="Protein not found")
        
    motif_record = db.query(ProteinMotif).filter(ProteinMotif.protein_id == protein_id).first()
    if motif_record and motif_record.status in ["pending", "completed"]:
        return {"status": motif_record.status, "message": f"Job is {motif_record.status}"}
        
    file_path = get_best_structure_file(protein_id, db)
    background_tasks.add_task(submit_folddisco_job_async, protein_id, file_path)
    
    return {"status": "pending", "message": "Job submitted in background."}


@router.get("/motifs/{protein_id}")
def get_motifs(protein_id: int, db: Session = Depends(get_db)):
    """Retrieves the Folddisco motif search results."""
    motif_record = db.query(ProteinMotif).filter(ProteinMotif.protein_id == protein_id).first()
    if not motif_record:
        raise HTTPException(status_code=404, detail="No motif analysis found. Trigger a POST request first.")
        
    if motif_record.status == "failed":
        raise HTTPException(status_code=500, detail="Job failed during processing.")
        
    return {
        "status": motif_record.status,
        "job_id": motif_record.job_id,
        "computed_at": motif_record.computed_at,
        "motifs": motif_record.motifs_data if motif_record.status == "completed" else None
    }
