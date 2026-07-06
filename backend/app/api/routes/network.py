from fastapi import APIRouter, Depends
from sqlalchemy.orm import Session
from app.core.database import get_db
from app.models.similarity import ProteinSimilarity
from app.models.protein import Protein
from pydantic import BaseModel
from typing import List

router = APIRouter(prefix="/network", tags=["network"])

class NetworkNode(BaseModel):
    id: str
    label: str
    family: str

class NetworkLink(BaseModel):
    source: str
    target: str
    value: float  # The sequence identity

class NetworkData(BaseModel):
    nodes: List[NetworkNode]
    links: List[NetworkLink]

@router.get("/similarity", response_model=NetworkData)
def get_similarity_network(db: Session = Depends(get_db)):
    """
    Returns the protein-protein similarity network.
    """
    # Fetch all similarities
    similarities = db.query(ProteinSimilarity).all()
    
    # We need the nodes (proteins) that are actually in the network
    protein_ids_in_network = set()
    for s in similarities:
        protein_ids_in_network.add(s.protein_a_id)
        protein_ids_in_network.add(s.protein_b_id)
        
    proteins = db.query(Protein).filter(Protein.id.in_(protein_ids_in_network)).all()
    
    nodes = []
    for p in proteins:
        nodes.append(NetworkNode(
            id=str(p.id),
            label=p.uniprot_id,
            family=p.family.name if p.family else "Unknown"
        ))
        
    links = []
    for s in similarities:
        links.append(NetworkLink(
            source=str(s.protein_a_id),
            target=str(s.protein_b_id),
            value=s.sequence_identity
        ))
        
    return NetworkData(nodes=nodes, links=links)
