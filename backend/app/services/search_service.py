import math
from typing import List
from sqlalchemy.orm import Session, joinedload
from sqlalchemy import or_, and_, exists, func, select

from app.models.protein import Protein, ProteinAlias
from app.models.structure import Structure
from app.models.family import Family
from app.models.species import Species
from app.models.property import ProteinProperty
from app.schemas.search import SearchFilters

TAXONOMIC_SYNONYMS = {
    "cobra": "Elapidae", "cobras": "Elapidae",
    "mamba": "Elapidae", "mambas": "Elapidae",
    "krait": "Elapidae", "kraits": "Elapidae",
    "taipan": "Elapidae", "taipans": "Elapidae",
    "viper": "Viperidae", "vipers": "Viperidae",
    "rattlesnake": "Viperidae", "rattlesnakes": "Viperidae",
    "adder": "Viperidae", "adders": "Viperidae"
}

def search_proteins(
    db: Session, 
    filters: SearchFilters,
    skip: int = 0, 
    limit: int = 20
) -> tuple[int, int, List[Protein]]:
    
    # We join species explicitly because we need it for similarity calculation
    # We outerjoin Family to search by family code/name
    # We use joinedload to prevent N+1 queries during serialization
    query = db.query(Protein).join(Species, Protein.species_id == Species.id).outerjoin(Family, Protein.family_id == Family.id).options(
        joinedload(Protein.species),
        joinedload(Protein.family),
        joinedload(Protein.subgroup),
        joinedload(Protein.aliases)
    )

    if filters.q:
        search_term = filters.q
        search_lower = search_term.lower().strip()
        
        # Subquery to get max similarity from aliases for this protein
        alias_sim_subquery = (
            select(func.max(func.similarity(ProteinAlias.name, search_term)))
            .where(ProteinAlias.protein_id == Protein.id)
            .scalar_subquery()
        )
        
        # Check synonyms
        taxonomic_search_term = TAXONOMIC_SYNONYMS.get(search_lower, search_term)
        
        # Calculate max similarity across all fields
        max_sim = func.greatest(
            func.similarity(Protein.name, search_term),
            func.similarity(Protein.uniprot_id, search_term),
            func.similarity(Species.scientific_name, search_term),
            func.coalesce(func.similarity(Species.common_name, search_term), 0.0),
            func.similarity(Species.genus, search_term),
            func.similarity(Species.taxonomic_family, taxonomic_search_term),
            func.coalesce(func.similarity(Family.name, search_term), 0.0),
            func.coalesce(func.similarity(Family.code, search_term), 0.0),
            func.coalesce(alias_sim_subquery, 0.0)
        )
        
        # Filter by a fuzzy similarity threshold (e.g. 0.2 is a good default for pg_trgm)
        query = query.filter(max_sim > 0.2)
        
        # Order by best match
        query = query.order_by(max_sim.desc())
    else:
        query = query.order_by(Protein.id)

    if filters.species_id:
        query = query.filter(Protein.species_id == filters.species_id)

    if filters.protein_family:
        query = query.filter(Family.code == filters.protein_family)
        
    if filters.taxonomic_family:
        query = query.filter(Species.taxonomic_family.ilike(filters.taxonomic_family))
        
    if filters.has_experimental_structure:
        query = query.filter(
            exists().where(
                and_(
                    Structure.protein_id == Protein.id,
                    Structure.source == 'EXPERIMENTAL'
                )
            )
        )
        
    if filters.reviewed_only:
        query = query.filter(Protein.reviewed == True)
        
    if filters.min_mw is not None or filters.max_mw is not None:
        query = query.join(ProteinProperty, Protein.id == ProteinProperty.protein_id)
        if filters.min_mw is not None:
            query = query.filter(ProteinProperty.molecular_weight >= filters.min_mw)
        if filters.max_mw is not None:
            query = query.filter(ProteinProperty.molecular_weight <= filters.max_mw)

    total = query.count()
    pages = math.ceil(total / limit) if limit > 0 else 1
    items = query.offset(skip).limit(limit).all()

    return total, pages, items
