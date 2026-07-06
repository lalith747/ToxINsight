from fastapi import APIRouter, Depends, Query
from sqlalchemy.orm import Session

from app.core.database import get_db
from app.schemas.search import SearchFilters, SearchResult
from app.services import search_service

router = APIRouter(prefix="/search", tags=["search"])


@router.post("/", response_model=SearchResult)
def search_proteins(
    filters: SearchFilters,
    skip: int = Query(0, ge=0),
    limit: int = Query(20, ge=1, le=100),
    db: Session = Depends(get_db),
):
    total, pages, items = search_service.search_proteins(
        db, filters=filters, skip=skip, limit=limit
    )
    return {
        "total": total,
        "page": (skip // limit) + 1 if limit > 0 else 1,
        "size": limit,
        "pages": pages,
        "items": items,
    }
