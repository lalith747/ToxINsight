from typing import List
from sqlalchemy.orm import Session
from app.models.species import Species

def get_all_species(db: Session) -> List[Species]:
    return db.query(Species).order_by(Species.scientific_name).all()

def get_species_by_id(db: Session, species_id: int) -> Species:
    return db.query(Species).filter(Species.id == species_id).first()
