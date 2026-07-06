from typing import List, Optional
import math
from sqlalchemy.orm import Session, joinedload
from sqlalchemy import or_

from app.models.protein import Protein
from app.models.structure import Structure
from app.models.species import Species
from app.models.family import Family
from app.models.property import ProteinProperty
from fastapi import HTTPException

def get_proteins(
    db: Session, 
    skip: int = 0, 
    limit: int = 20, 
    search: Optional[str] = None
) -> tuple[int, int, List[Protein]]:
    query = db.query(Protein).options(
        joinedload(Protein.species),
        joinedload(Protein.family)
    )

    if search:
        search_term = f"%{search}%"
        query = query.filter(
            or_(
                Protein.uniprot_id.ilike(search_term),
                Protein.name.ilike(search_term)
            )
        )

    total = query.count()
    pages = math.ceil(total / limit) if limit > 0 else 1
    items = query.order_by(Protein.id).offset(skip).limit(limit).all()

    return total, pages, items

def get_protein_by_uniprot_id(db: Session, uniprot_id: str) -> Protein:
    protein = db.query(Protein).options(
        joinedload(Protein.species),
        joinedload(Protein.family),
        joinedload(Protein.properties),
        joinedload(Protein.structures),
        joinedload(Protein.go_terms),
        joinedload(Protein.references)
    ).filter(Protein.uniprot_id == uniprot_id).first()
    
    if not protein:
        raise HTTPException(status_code=404, detail="Protein not found")
    return protein
