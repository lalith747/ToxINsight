from typing import List

from fastapi import APIRouter, Depends
from sqlalchemy.orm import Session

from app.core.database import get_db
from app.schemas.species import SpeciesResponse
from app.services import species_service

router = APIRouter(prefix="/species", tags=["species"])


@router.get("/", response_model=List[SpeciesResponse])
def get_all_species(db: Session = Depends(get_db)):
    return species_service.get_all_species(db)
