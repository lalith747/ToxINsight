import httpx
from fastapi import APIRouter, HTTPException
from pydantic import BaseModel, Field

from scripts.compute_properties import compute_for_protein, _clean_sequence

router = APIRouter(prefix="/predict", tags=["Prediction"])

class PredictionRequest(BaseModel):
    sequence: str = Field(..., description="Raw amino acid sequence")

class PredictionResponse(BaseModel):
    pdb_content: str
    properties: dict

@router.post("/structure", response_model=PredictionResponse)
async def predict_structure(req: PredictionRequest):
    clean_seq = _clean_sequence(req.sequence)
    if not clean_seq:
        raise HTTPException(
            status_code=400, 
            detail="Sequence contains non-standard amino acids or is invalid."
        )

    # Calculate properties using the existing Biopython pipeline
    try:
        props = compute_for_protein(clean_seq)
    except Exception as e:
        raise HTTPException(
            status_code=500,
            detail=f"Failed to compute properties: {e}"
        )

    # Hit ESMFold API
    # ESMFold REST API URL
    url = "https://api.esmatlas.com/foldSequence/v1/pdb/"
    
    async with httpx.AsyncClient(timeout=60.0) as client:
        try:
            response = await client.post(url, data=clean_seq)
            response.raise_for_status()
            pdb_content = response.text
        except httpx.HTTPStatusError as exc:
            raise HTTPException(
                status_code=exc.response.status_code,
                detail=f"ESMFold API error: {exc.response.text}"
            )
        except httpx.RequestError as exc:
            raise HTTPException(
                status_code=503,
                detail=f"ESMFold API unreachable: {exc}"
            )

    return PredictionResponse(
        pdb_content=pdb_content,
        properties=props
    )
