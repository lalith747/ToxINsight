from typing import List
from fastapi import APIRouter, Depends, HTTPException
from sqlalchemy.orm import Session
from sqlalchemy import func

from app.core.database import get_db
from app.models.species import Species
from app.models.protein import Protein
from app.schemas.taxonomy import TaxonomyGroupCount, TaxonomyGroupDetail

router = APIRouter(prefix="/taxonomy", tags=["taxonomy"])


@router.get("/families", response_model=List[TaxonomyGroupCount])
def get_taxonomic_families(db: Session = Depends(get_db)):
    """Return a list of all taxonomic families with their species and protein counts."""
    results = (
        db.query(
            Species.taxonomic_family.label("name"),
            func.count(Species.id.distinct()).label("species_count"),
            func.count(Protein.id.distinct()).label("protein_count")
        )
        .outerjoin(Protein, Protein.species_id == Species.id)
        .filter(Species.taxonomic_family.isnot(None))
        .group_by(Species.taxonomic_family)
        .order_by(Species.taxonomic_family)
        .all()
    )
    return results


@router.get("/families/{family_name}", response_model=TaxonomyGroupDetail)
def get_taxonomic_family_detail(family_name: str, db: Session = Depends(get_db)):
    """Return details and species for a specific taxonomic family."""
    species_list = (
        db.query(Species)
        .filter(Species.taxonomic_family.ilike(family_name))
        .order_by(Species.scientific_name)
        .all()
    )
    if not species_list:
        raise HTTPException(status_code=404, detail="Taxonomic family not found")
    
    # We use the properly cased name from the first match
    proper_name = species_list[0].taxonomic_family
    return {"name": proper_name, "species": species_list}


@router.get("/genera", response_model=List[TaxonomyGroupCount])
def get_taxonomic_genera(db: Session = Depends(get_db)):
    """Return a list of all genera with their species and protein counts."""
    results = (
        db.query(
            Species.genus.label("name"),
            func.count(Species.id.distinct()).label("species_count"),
            func.count(Protein.id.distinct()).label("protein_count")
        )
        .outerjoin(Protein, Protein.species_id == Species.id)
        .filter(Species.genus.isnot(None))
        .group_by(Species.genus)
        .order_by(Species.genus)
        .all()
    )
    return results


@router.get("/genera/{genus_name}", response_model=TaxonomyGroupDetail)
def get_taxonomic_genus_detail(genus_name: str, db: Session = Depends(get_db)):
    """Return details and species for a specific genus."""
    species_list = (
        db.query(Species)
        .filter(Species.genus.ilike(genus_name))
        .order_by(Species.scientific_name)
        .all()
    )
    if not species_list:
        raise HTTPException(status_code=404, detail="Genus not found")
    
    proper_name = species_list[0].genus
    return {"name": proper_name, "species": species_list}
