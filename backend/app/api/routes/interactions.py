from fastapi import APIRouter, Depends, HTTPException
from sqlalchemy.orm import Session
from app.core.database import get_db
from app.models.protein import Protein
from app.services.string_service import get_or_fetch_interactions

router = APIRouter(prefix="/proteins", tags=["interactions"])

@router.get("/{protein_id}/interactions")
def get_protein_interactions(protein_id: int, db: Session = Depends(get_db)):
    """
    Retrieves interaction partners for a given protein from STRING DB.
    Includes score sorting and caching for performance.
    """
    protein = db.query(Protein).filter(Protein.id == protein_id).first()
    if not protein:
        raise HTTPException(status_code=404, detail="Protein not found")
        
    try:
        interactions = get_or_fetch_interactions(protein_id, db)
    except Exception as e:
        raise HTTPException(
            status_code=503, 
            detail="Failed to communicate with STRING DB. Please try again later."
        )
    
    # Note from user: sort by score descending and label if the top hit is low confidence (<30%)
    # Confidence in STRING is usually 0.0 - 1.0 (or 0 - 1000). A score < 300 is considered low confidence.
    
    note = None
    if interactions:
        top_score = interactions[0].combined_score or 0
        if top_score < 300:
            note = "no strong matches found, showing closest available"
            
    response_data = []
    for ix in interactions:
        response_data.append({
            "partner_string_id": ix.partner_string_id,
            "partner_name": ix.partner_name,
            "combined_score": ix.combined_score,
            "experimental_score": ix.experimental_score,
            "database_score": ix.database_score,
            "textmining_score": ix.textmining_score,
        })
        
    return {
        "protein_id": protein_id,
        "note": note,
        "interactions": response_data
    }
