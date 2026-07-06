from fastapi import APIRouter, Depends
from sqlalchemy.orm import Session

from app.core.database import get_db
from app.services import stats_service

router = APIRouter(prefix="/stats", tags=["stats"])


from app.schemas.stats import DashboardStats, CompositionResponse

@router.get("/", response_model=DashboardStats)
def get_stats(db: Session = Depends(get_db)):
    return stats_service.get_dashboard_stats(db)

@router.get("/composition/{species_id}", response_model=CompositionResponse)
def get_composition(species_id: int, db: Session = Depends(get_db)):
    return stats_service.get_species_composition(db, species_id)
