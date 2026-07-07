from fastapi import APIRouter, Depends, HTTPException
from sqlalchemy.orm import Session
from typing import Optional
from pydantic import BaseModel
from datetime import datetime

from app.core.database import get_db
from app.models.protein import Protein
from app.services.bindingdb_service import get_or_fetch_ligands

router = APIRouter(prefix="/proteins", tags=["ligands"])

class ProteinLigandSchema(BaseModel):
    id: int
    protein_id: int
    monomer_id: str
    smiles: Optional[str]
    affinity_type: str
    affinity_value: float
    affinity_unit: str
    fetched_at: datetime
    status: str
    
    class Config:
        from_attributes = True

class LigandsResponse(BaseModel):
    protein_id: int
    note: Optional[str] = None
    ligands: list[ProteinLigandSchema]

@router.get("/{protein_id}/ligands", response_model=LigandsResponse)
def get_protein_ligands(protein_id: int, db: Session = Depends(get_db)):
    """
    Retrieves known BindingDB ligands for a given protein.
    Returns an empty list if no ligands are found.
    """
    protein = db.query(Protein).filter(Protein.id == protein_id).first()
    if not protein:
        raise HTTPException(status_code=404, detail="Protein not found")
        
    try:
        ligands = get_or_fetch_ligands(protein_id, db)
    except Exception as e:
        raise HTTPException(
            status_code=503, 
            detail="Failed to communicate with BindingDB or process the data. Please try again later."
        )
    
    return {
        "protein_id": protein_id,
        "note": "no data found" if not ligands else None,
        "ligands": ligands
    }
