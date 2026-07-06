from fastapi import APIRouter, Depends
from fastapi.responses import StreamingResponse
from sqlalchemy.orm import Session

from app.core.database import get_db
from app.schemas.search import SearchFilters
from app.services import download_service

router = APIRouter(prefix="/downloads", tags=["downloads"])


@router.post("/fasta", response_class=StreamingResponse)
def download_fasta(filters: SearchFilters, db: Session = Depends(get_db)):
    return download_service.generate_fasta_export(db, filters)


@router.post("/csv", response_class=StreamingResponse)
def download_csv(filters: SearchFilters, db: Session = Depends(get_db)):
    return download_service.generate_csv_export(db, filters)
