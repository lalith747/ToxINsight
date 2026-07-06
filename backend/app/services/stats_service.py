from sqlalchemy.orm import Session
from sqlalchemy import func
from app.models.protein import Protein
from app.models.structure import Structure
from app.models.species import Species
from app.models.family import Family
from app.schemas.stats import DashboardStats, FamilyStat, CompositionStat, CompositionResponse
from fastapi import HTTPException

def get_dashboard_stats(db: Session) -> DashboardStats:
    total_proteins = db.query(Protein).count()
    total_structures = db.query(Structure).count()
    total_species = db.query(Species).count()
    
    # Get protein count per family
    family_counts = (
        db.query(Family.code, Family.name, func.count(Protein.id))
        .join(Protein, Family.id == Protein.family_id)
        .group_by(Family.code, Family.name)
        .all()
    )
    
    families = [
        FamilyStat(code=code, name=name, protein_count=count)
        for code, name, count in family_counts
    ]
    
    return DashboardStats(
        total_proteins=total_proteins,
        total_structures=total_structures,
        total_species=total_species,
        families=families
    )

def get_species_composition(db: Session, species_id: int) -> CompositionResponse:
    species = db.query(Species).filter(Species.id == species_id).first()
    if not species:
        raise HTTPException(status_code=404, detail="Species not found")
        
    total_proteins_in_species = db.query(Protein).filter(Protein.species_id == species_id).count()
    if total_proteins_in_species == 0:
        return CompositionResponse(species_id=species.id, species_name=species.scientific_name, composition=[])
        
    family_counts = (
        db.query(Family.name, func.count(Protein.id))
        .join(Protein, Family.id == Protein.family_id)
        .filter(Protein.species_id == species_id)
        .group_by(Family.name)
        .all()
    )
    
    composition = [
        CompositionStat(
            family_name=name,
            protein_count=count,
            percentage=round((count / total_proteins_in_species) * 100, 2)
        )
        for name, count in family_counts
    ]
    
    return CompositionResponse(
        species_id=species.id,
        species_name=species.scientific_name,
        composition=composition
    )
