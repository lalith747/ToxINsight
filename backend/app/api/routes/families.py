from typing import List

from fastapi import APIRouter, Depends
from sqlalchemy.orm import Session

from app.core.database import get_db
from app.schemas.family import FamilyResponse
from app.services import family_service

router = APIRouter(prefix="/families", tags=["families"])


@router.get("/", response_model=List[FamilyResponse])
def get_all_families(db: Session = Depends(get_db)):
    return family_service.get_all_families(db)
