from __future__ import annotations

import logging
import os
from fastapi import BackgroundTasks, HTTPException
from sqlalchemy.orm import Session

from app.models.protein import Protein
from app.models.structure import Structure
from app.models.analysis import ProteinPocket, ProteinMotif
from app.services.dogsite_service import submit_dogsite_job_async
from app.services.foldseek_service import submit_folddisco_job_async
from app.services.string_service import get_or_fetch_interactions
from app.services.bindingdb_service import get_or_fetch_ligands

logger = logging.getLogger(__name__)

def get_best_structure_file(protein_id: int, db: Session) -> str | None:
    """Helper to get the best structure file for a protein."""
    structures = db.query(Structure).filter(Structure.protein_id == protein_id).order_by(Structure.source).all()
    if not structures:
        return None
    
    for struct in structures:
        if struct.file_path and os.path.exists(struct.file_path):
            return struct.file_path
            
    return None

def trigger_full_analysis(protein_id: int, background_tasks: BackgroundTasks, db: Session) -> dict:
    """
    Orchestrates the full analysis pipeline for a protein.
    Triggers missing jobs and returns a combined status object.
    """
    protein = db.query(Protein).filter(Protein.id == protein_id).first()
    if not protein:
        raise HTTPException(status_code=404, detail="Protein not found")

    file_path = get_best_structure_file(protein_id, db)
    
    # 1. Pockets (DoGSite3)
    pocket_status = "unavailable"
    pocket_job = None
    if file_path:
        pocket_record = db.query(ProteinPocket).filter(ProteinPocket.protein_id == protein_id).first()
        if not pocket_record or pocket_record.status not in ["pending", "completed"]:
            background_tasks.add_task(submit_dogsite_job_async, protein_id, file_path)
            pocket_status = "pending"
        else:
            pocket_status = pocket_record.status
            pocket_job = pocket_record.job_id
    else:
        pocket_status = "error_no_structure"

    # 2. Motifs (Folddisco)
    motif_status = "unavailable"
    motif_job = None
    if file_path:
        motif_record = db.query(ProteinMotif).filter(ProteinMotif.protein_id == protein_id).first()
        if not motif_record or motif_record.status not in ["pending", "completed"]:
            background_tasks.add_task(submit_folddisco_job_async, protein_id, file_path)
            motif_status = "pending"
        else:
            motif_status = motif_record.status
            motif_job = motif_record.job_id
    else:
        motif_status = "error_no_structure"

    # 3. Interactions (STRING)
    # This is currently a synchronous/blocking cache check or fetch.
    # It typically takes 1-2 seconds if fetching, so it's acceptable inline for now.
    interactions_status = "pending"
    try:
        ixs = get_or_fetch_interactions(protein_id, db)
        interactions_status = "completed" if ixs else "not_found"
    except Exception as e:
        logger.error(f"Failed to fetch interactions: {e}")
        interactions_status = "failed"
        
    # 4. Ligands (BindingDB)
    ligands_status = "pending"
    try:
        ligands = get_or_fetch_ligands(protein_id, db)
        ligands_status = "completed" if ligands else "not_found"
    except Exception as e:
        logger.error(f"Failed to fetch ligands: {e}")
        ligands_status = "failed"
        
    return {
        "protein_id": protein_id,
        "pockets": {
            "status": pocket_status,
            "job_id": pocket_job
        },
        "motifs": {
            "status": motif_status,
            "job_id": motif_job
        },
        "interactions": {
            "status": interactions_status
        },
        "ligands": {
            "status": ligands_status
        }
    }
