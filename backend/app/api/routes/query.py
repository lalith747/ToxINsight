from fastapi import APIRouter, Depends, HTTPException, Body
from pydantic import BaseModel, Field
from sqlalchemy.orm import Session
from app.core.database import get_db
from app.services.sequence_service import (
    validate_sequence,
    find_local_match,
    resolve_sequence_remote,
    find_similar_sequences
)
from app.services.alphafold_service import fetch_and_store_alphafold_model

router = APIRouter(prefix="/query", tags=["query"])

class SequenceQuery(BaseModel):
    sequence: str = Field(..., description="Raw amino acid sequence to query")

@router.post("/sequence")
def query_by_sequence(query: SequenceQuery, db: Session = Depends(get_db)):
    """
    Queries the database and remote sources using a raw amino acid sequence.
    Returns exact local match, remote exact match, or fallback similarity matches.
    Also attempts to fetch structural data from AlphaFold if an exact match is found.
    """
    sequence = query.sequence.strip().upper()
    
    if not validate_sequence(sequence):
        raise HTTPException(
            status_code=422,
            detail="Invalid sequence. Only standard amino acid characters are allowed."
        )
        
    # 1. Exact Local Match
    local_protein = find_local_match(sequence, db)
    if local_protein:
        # Fetch AlphaFold structure
        try:
            structure = fetch_and_store_alphafold_model(local_protein.id, local_protein.uniprot_id, db)
        except Exception as e:
            raise HTTPException(
                status_code=503, 
                detail="Failed to fetch structural data from AlphaFold. Please try again later."
            )
        
        return {
            "match_type": "exact_local",
            "protein_id": local_protein.id,
            "uniprot_id": local_protein.uniprot_id,
            "name": local_protein.name,
            "structure": {
                "status": "available" if structure else "unavailable",
                "source": "AlphaFold",
                "plddt": structure.plddt if structure else None,
                "file_path": structure.file_path if structure else None
            }
        }
        
    # 2. Remote Exact Match
    try:
        remote_match = resolve_sequence_remote(sequence)
    except Exception as e:
        raise HTTPException(
            status_code=503,
            detail="Failed to communicate with UniProt/UniParc for sequence resolution. Please try again later."
        )
    if remote_match:
        # We don't have a local protein_id yet, but we know the UniProt ID.
        uniprot_id = remote_match["accession"]
        # We can't use fetch_and_store_alphafold_model without a local protein_id easily,
        # but the frontend can use this UniProt ID to trigger ingestion.
        return {
            "match_type": "exact_remote",
            "uniprot_id": uniprot_id,
            "source": remote_match["source"],
            "metadata": remote_match.get("metadata", {}),
            "message": "Found in remote database. Call the UniProt endpoint to ingest and analyze.",
            "structure": {
                "status": "unavailable_until_ingested"
            }
        }
        
    # 3. Fallback: Structural/Sequence Similarity
    similar = find_similar_sequences(sequence, db, top_n=5)
    if similar:
        return {
            "match_type": "similarity_fallback",
            "message": "No exact match found. Showing closest available sequences in database.",
            "matches": similar
        }
        
    # 4. Total Failure
    raise HTTPException(
        status_code=404,
        detail="Sequence not found locally or remotely, and no similar sequences met the threshold."
    )
