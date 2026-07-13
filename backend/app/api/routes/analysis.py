from fastapi import APIRouter, Depends, HTTPException, BackgroundTasks, status
from sqlalchemy.orm import Session

from app.core.database import get_db
from app.models.protein import Protein
from app.models.structure import Structure
from app.models.analysis import ProteinPocket, ProteinMotif
from app.services.pocket_service import run_pocket_detection
from app.services.foldseek_service import submit_folddisco_job_async
from app.services.analysis_manager import trigger_full_analysis
from app.schemas.pagination import PaginatedResponse
from app.schemas.analysis import AnalysisDashboardItem
from fastapi import Query
from sqlalchemy import func
import os
import logging

logger = logging.getLogger(__name__)

router = APIRouter(prefix="/analysis", tags=["analysis"])

@router.get("/dashboard", response_model=PaginatedResponse[AnalysisDashboardItem])
def get_analysis_dashboard(
    skip: int = Query(0, ge=0),
    limit: int = Query(50, ge=1, le=100),
    db: Session = Depends(get_db)
):
    from app.models.analysis import ProteinPocket, ProteinMotif
    from app.models.interaction import ProteinInteraction
    from app.models.binding import ProteinLigand
    
    total = db.query(Protein).count()
    proteins = db.query(Protein).order_by(Protein.id).offset(skip).limit(limit).all()
    
    items = []
    for p in proteins:
        has_structure = len(p.structures) > 0
        
        pocket = db.query(ProteinPocket).filter(ProteinPocket.protein_id == p.id).first()
        motif = db.query(ProteinMotif).filter(ProteinMotif.protein_id == p.id).first()
        interaction = db.query(ProteinInteraction).filter(ProteinInteraction.protein_id == p.id).first()
        ligand = db.query(ProteinLigand).filter(ProteinLigand.protein_id == p.id).first()
        
        items.append(AnalysisDashboardItem(
            protein_id=p.id,
            uniprot_id=p.uniprot_id,
            name=p.name,
            has_structure=has_structure,
            pockets_status=pocket.status if pocket else "not_started",
            motifs_status=motif.status if motif else "not_started",
            interactions_status="no_data" if interaction and interaction.partner_string_id == "NO_DATA" else "completed" if interaction else "not_started",
            ligands_status="no_data" if ligand and ligand.monomer_id == "NO_DATA" else "completed" if ligand else "not_started"
        ))
        
    pages = (total + limit - 1) // limit
    return {
        "total": total,
        "page": (skip // limit) + 1 if limit > 0 else 1,
        "size": limit,
        "pages": pages,
        "items": items,
    }

def get_best_structure_file(protein_id: int, db: Session) -> str:
    # Prefer experimental over AlphaFold
    structures = db.query(Structure).filter(Structure.protein_id == protein_id).order_by(Structure.source).all()
    if not structures:
        raise HTTPException(status_code=404, detail="No structure found for this protein.")
    
    for struct in structures:
        if struct.file_path and os.path.exists(struct.file_path):
            return struct.file_path
            
    raise HTTPException(status_code=404, detail="Structure file not found on disk.")


def process_all_analyses_background(db: Session, background_tasks: BackgroundTasks):
    """Run all analyses for all proteins that need them."""
    proteins = db.query(Protein).all()
    for p in proteins:
        try:
            # Try to get structure file — not all proteins have one
            try:
                file_path = get_best_structure_file(p.id, db)
            except HTTPException:
                file_path = None
            
            # Pockets (local — fast, no external API)
            if file_path:
                pocket = db.query(ProteinPocket).filter(ProteinPocket.protein_id == p.id).first()
                if not pocket or pocket.status not in ["pending", "completed"]:
                    background_tasks.add_task(run_pocket_detection, p.id, file_path)
            
            # Motifs (Foldseek — external but reliable)
            if file_path:
                motif = db.query(ProteinMotif).filter(ProteinMotif.protein_id == p.id).first()
                if not motif or motif.status not in ["pending", "completed"]:
                    background_tasks.add_task(submit_folddisco_job_async, p.id, file_path)
                    
            # Interactions & Ligands (these update db synchronously)
            try:
                from app.services.string_service import get_or_fetch_interactions
                from app.services.bindingdb_service import get_or_fetch_ligands
                get_or_fetch_interactions(p.id, db)
                get_or_fetch_ligands(p.id, db)
            except Exception:
                pass
                
        except Exception as e:
            logger.error(f"Error scheduling analysis for protein {p.id}: {e}")

@router.post("/trigger-all")
def trigger_all_analyses(background_tasks: BackgroundTasks, db: Session = Depends(get_db)):
    """Triggers analysis for all proteins that haven't been started yet."""
    background_tasks.add_task(process_all_analyses_background, db, background_tasks)
    return {"message": "Global analysis sweep started in background."}

@router.post("/{protein_id}")
def run_full_analysis(protein_id: int, background_tasks: BackgroundTasks, db: Session = Depends(get_db)):
    """
    Triggers or checks the status of all analysis tools for a protein.
    Returns a combined status object.
    """
    return trigger_full_analysis(protein_id, background_tasks, db)

@router.post("/pockets/{protein_id}")
def analyze_pockets(protein_id: int, background_tasks: BackgroundTasks, db: Session = Depends(get_db)):
    """Triggers local pocket detection using BioPython SASA analysis."""
    protein = db.query(Protein).filter(Protein.id == protein_id).first()
    if not protein:
        raise HTTPException(status_code=404, detail="Protein not found")
        
    pocket_record = db.query(ProteinPocket).filter(ProteinPocket.protein_id == protein_id).first()
    if pocket_record and pocket_record.status in ["pending", "completed"]:
        return {"status": pocket_record.status, "message": f"Job is {pocket_record.status}"}

    # If a previous failed record exists, reset it
    if pocket_record and pocket_record.status == "failed":
        pocket_record.status = "pending"
        db.commit()
    elif not pocket_record:
        pocket_record = ProteinPocket(protein_id=protein_id, status="pending")
        db.add(pocket_record)
        db.commit()
        
    file_path = get_best_structure_file(protein_id, db)
    background_tasks.add_task(run_pocket_detection, protein_id, file_path)
    
    return {"status": "pending", "message": "Job submitted in background."}


@router.get("/pockets/{protein_id}")
def get_pockets(protein_id: int, db: Session = Depends(get_db)):
    """Retrieves the pocket prediction results."""
    pocket_record = db.query(ProteinPocket).filter(ProteinPocket.protein_id == protein_id).first()
    if not pocket_record:
        raise HTTPException(status_code=404, detail="No pocket analysis found. Trigger a POST request first.")
        
    return {
        "status": pocket_record.status,
        "job_id": pocket_record.job_id,
        "computed_at": pocket_record.computed_at,
        "pockets": pocket_record.pockets_data if pocket_record.status == "completed" else None
    }


@router.post("/motifs/{protein_id}")
def analyze_motifs(protein_id: int, background_tasks: BackgroundTasks, db: Session = Depends(get_db)):
    """Triggers or checks the status of Foldseek structural similarity search."""
    protein = db.query(Protein).filter(Protein.id == protein_id).first()
    if not protein:
        raise HTTPException(status_code=404, detail="Protein not found")
        
    motif_record = db.query(ProteinMotif).filter(ProteinMotif.protein_id == protein_id).first()
    if motif_record and motif_record.status in ["pending", "completed"]:
        return {"status": motif_record.status, "message": f"Job is {motif_record.status}"}

    # If a previous failed record exists, reset it
    if motif_record and motif_record.status == "failed":
        motif_record.status = "pending"
        db.commit()
    elif not motif_record:
        motif_record = ProteinMotif(protein_id=protein_id, status="pending")
        db.add(motif_record)
        db.commit()
        
    file_path = get_best_structure_file(protein_id, db)
    background_tasks.add_task(submit_folddisco_job_async, protein_id, file_path)
    
    return {"status": "pending", "message": "Job submitted in background."}


@router.get("/motifs/{protein_id}")
def get_motifs(protein_id: int, db: Session = Depends(get_db)):
    """Retrieves the Foldseek structural similarity search results."""
    motif_record = db.query(ProteinMotif).filter(ProteinMotif.protein_id == protein_id).first()
    if not motif_record:
        raise HTTPException(status_code=404, detail="No motif analysis found. Trigger a POST request first.")

    # Return raw data — let frontend handle the nested Foldseek JSON
    return {
        "status": motif_record.status,
        "job_id": motif_record.job_id,
        "computed_at": motif_record.computed_at,
        "motifs": motif_record.motifs_data if motif_record.status == "completed" else None
    }
