from typing import List
from fastapi import APIRouter, Depends, HTTPException
from sqlalchemy.orm import Session
from sqlalchemy import func
from pydantic import BaseModel

from app.core.database import get_db
from app.models.species import Species
from app.models.protein import Protein
from app.schemas.taxonomy import TaxonomyGroupCount, TaxonomyGroupDetail

router = APIRouter(prefix="/taxonomy", tags=["taxonomy"])


# ── Tree endpoint schemas ─────────────────────────────────────────────────────
class SpeciesNode(BaseModel):
    id: int
    scientific_name: str
    common_name: str | None
    protein_count: int

class GenusNode(BaseModel):
    name: str
    species: List[SpeciesNode]
    protein_count: int

class FamilyNode(BaseModel):
    name: str
    genera: List[GenusNode]
    species_count: int
    protein_count: int

class TaxonomyTree(BaseModel):
    families: List[FamilyNode]


@router.get("/families", response_model=List[TaxonomyGroupCount])
def get_taxonomic_families(db: Session = Depends(get_db)):
    """Return a list of all taxonomic families with their species and protein counts."""
    results = (
        db.query(
            func.coalesce(Species.taxonomic_family, "Unclassified Family").label("name"),
            func.count(Species.id.distinct()).label("species_count"),
            func.count(Protein.id.distinct()).label("protein_count")
        )
        .outerjoin(Protein, Protein.species_id == Species.id)
        .group_by(func.coalesce(Species.taxonomic_family, "Unclassified Family"))
        .order_by(func.coalesce(Species.taxonomic_family, "Unclassified Family"))
        .all()
    )
    return results


@router.get("/families/{family_name}", response_model=TaxonomyGroupDetail)
def get_taxonomic_family_detail(family_name: str, db: Session = Depends(get_db)):
    """Return details and species for a specific taxonomic family."""
    if family_name.lower() == "unclassified family":
        species_list = (
            db.query(Species)
            .filter(Species.taxonomic_family.is_(None))
            .order_by(Species.scientific_name)
            .all()
        )
        proper_name = "Unclassified Family"
    else:
        species_list = (
            db.query(Species)
            .filter(Species.taxonomic_family.ilike(family_name))
            .order_by(Species.scientific_name)
            .all()
        )
        if not species_list:
            raise HTTPException(status_code=404, detail="Taxonomic family not found")
        proper_name = species_list[0].taxonomic_family
    return {"name": proper_name, "species": species_list}


@router.get("/genera", response_model=List[TaxonomyGroupCount])
def get_taxonomic_genera(db: Session = Depends(get_db)):
    """Return a list of all genera with their species and protein counts."""
    results = (
        db.query(
            func.coalesce(Species.genus, "Unclassified Genus").label("name"),
            func.count(Species.id.distinct()).label("species_count"),
            func.count(Protein.id.distinct()).label("protein_count")
        )
        .outerjoin(Protein, Protein.species_id == Species.id)
        .group_by(func.coalesce(Species.genus, "Unclassified Genus"))
        .order_by(func.coalesce(Species.genus, "Unclassified Genus"))
        .all()
    )
    return results


@router.get("/genera/{genus_name}", response_model=TaxonomyGroupDetail)
def get_taxonomic_genus_detail(genus_name: str, db: Session = Depends(get_db)):
    """Return details and species for a specific genus."""
    if genus_name.lower() == "unclassified genus":
        species_list = (
            db.query(Species)
            .filter(Species.genus.is_(None))
            .order_by(Species.scientific_name)
            .all()
        )
        proper_name = "Unclassified Genus"
    else:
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


@router.get("/tree", response_model=TaxonomyTree)
def get_taxonomy_tree(db: Session = Depends(get_db)):
    """
    Return the full taxonomy hierarchy: Family → Genus → Species → protein count.
    Efficient single-query approach with in-Python aggregation.
    """
    rows = (
        db.query(
            Species.id,
            Species.scientific_name,
            Species.common_name,
            Species.taxonomic_family,
            Species.genus,
            func.count(Protein.id).label("protein_count")
        )
        .outerjoin(Protein, Protein.species_id == Species.id)
        .group_by(Species.id)
        .order_by(Species.taxonomic_family, Species.genus, Species.scientific_name)
        .all()
    )

    # Aggregate in Python: family → genus → species
    from collections import defaultdict, OrderedDict

    family_map: dict = OrderedDict()

    for row in rows:
        fam = row.taxonomic_family or "Unclassified Family"
        gen = row.genus or "Unclassified Genus"
        pcount = row.protein_count or 0

        if fam not in family_map:
            family_map[fam] = {"genera": OrderedDict(), "species_count": 0, "protein_count": 0}
        if gen not in family_map[fam]["genera"]:
            family_map[fam]["genera"][gen] = {"species": [], "protein_count": 0}

        family_map[fam]["genera"][gen]["species"].append(SpeciesNode(
            id=row.id,
            scientific_name=row.scientific_name,
            common_name=row.common_name,
            protein_count=pcount
        ))
        family_map[fam]["genera"][gen]["protein_count"] += pcount
        family_map[fam]["species_count"] += 1
        family_map[fam]["protein_count"] += pcount

    families = []
    for fam_name, fam_data in family_map.items():
        genera = [
            GenusNode(name=gen_name, species=gen_data["species"], protein_count=gen_data["protein_count"])
            for gen_name, gen_data in fam_data["genera"].items()
        ]
        families.append(FamilyNode(
            name=fam_name,
            genera=genera,
            species_count=fam_data["species_count"],
            protein_count=fam_data["protein_count"]
        ))

    return TaxonomyTree(families=families)
