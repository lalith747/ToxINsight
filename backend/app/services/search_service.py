import math
from typing import List
from sqlalchemy.orm import Session, joinedload
from sqlalchemy import or_, and_, exists

from app.models.protein import Protein
from app.models.structure import Structure
from app.models.family import Family
from app.models.property import ProteinProperty
from app.schemas.search import SearchFilters

def search_proteins(
    db: Session, 
    filters: SearchFilters,
    skip: int = 0, 
    limit: int = 20
) -> tuple[int, int, List[Protein]]:
    
    query = db.query(Protein).options(
        joinedload(Protein.species),
        joinedload(Protein.family)
    )

    if filters.q:
        search_term = f"%{filters.q}%"
        query = query.filter(
            or_(
                Protein.uniprot_id.ilike(search_term),
                Protein.name.ilike(search_term)
            )
        )

    if filters.species_id:
        query = query.filter(Protein.species_id == filters.species_id)

    if filters.family_code:
        query = query.join(Family).filter(Family.code == filters.family_code)
        
    if filters.has_experimental_structure:
        query = query.filter(
            exists().where(
                and_(
                    Structure.protein_id == Protein.id,
                    Structure.source == 'EXPERIMENTAL'
                )
            )
        )
        
    if filters.min_mw is not None or filters.max_mw is not None:
        query = query.join(ProteinProperty)
        if filters.min_mw is not None:
            query = query.filter(ProteinProperty.molecular_weight >= filters.min_mw)
        if filters.max_mw is not None:
            query = query.filter(ProteinProperty.molecular_weight <= filters.max_mw)

    total = query.count()
    pages = math.ceil(total / limit) if limit > 0 else 1
    items = query.order_by(Protein.id).offset(skip).limit(limit).all()

    return total, pages, items
