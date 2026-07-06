from fastapi import APIRouter, Depends, Query
from sqlalchemy.orm import Session

from app.core.database import get_db
from app.schemas.pagination import PaginatedResponse
from app.schemas.protein import ProteinDetail, ProteinSummary
from app.services import protein_service

router = APIRouter(prefix="/proteins", tags=["proteins"])


@router.get("/", response_model=PaginatedResponse[ProteinSummary])
def list_proteins(
    skip: int = Query(0, ge=0),
    limit: int = Query(20, ge=1, le=100),
    search: str = None,
    db: Session = Depends(get_db),
):
    total, pages, items = protein_service.get_proteins(
        db, skip=skip, limit=limit, search=search
    )
    return {
        "total": total,
        "page": (skip // limit) + 1 if limit > 0 else 1,
        "size": limit,
        "pages": pages,
        "items": items,
    }


@router.get("/{uniprot_id}", response_model=ProteinDetail)
def get_protein(uniprot_id: str, db: Session = Depends(get_db)):
    return protein_service.get_protein_by_uniprot_id(db, uniprot_id)
