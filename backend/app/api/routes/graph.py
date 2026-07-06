from fastapi import APIRouter, Depends
from sqlalchemy.orm import Session
from app.core.database import get_db
from app.models.protein import Protein
from app.models.species import Species
from app.models.family import Family
from app.models.go_term import GoTerm
from pydantic import BaseModel
from typing import List

router = APIRouter(prefix="/graph", tags=["graph"])

class Node(BaseModel):
    id: str
    group: str
    label: str

class Link(BaseModel):
    source: str
    target: str
    label: str

class GraphData(BaseModel):
    nodes: List[Node]
    links: List[Link]

@router.get("/data", response_model=GraphData)
def get_graph_data(db: Session = Depends(get_db)):
    """
    Returns the knowledge graph nodes and edges.
    Note: As the database scales, this should be cached or pre-computed.
    Currently it dynamically queries the relations.
    """
    nodes = {}
    links = []

    # 1. Add Species and Families
    species_list = db.query(Species).all()
    for s in species_list:
        node_id = f"species_{s.id}"
        nodes[node_id] = Node(id=node_id, group="species", label=s.scientific_name)

    families = db.query(Family).all()
    for f in families:
        node_id = f"family_{f.id}"
        nodes[node_id] = Node(id=node_id, group="family", label=f.name)

    # 2. Add Proteins and their links to Species/Family
    proteins = db.query(Protein).all()
    for p in proteins:
        p_node_id = f"protein_{p.id}"
        nodes[p_node_id] = Node(id=p_node_id, group="protein", label=p.uniprot_id)
        
        # Link to Species
        if p.species_id:
            links.append(Link(source=p_node_id, target=f"species_{p.species_id}", label="found_in"))
            
        # Link to Family
        if p.family_id:
            links.append(Link(source=p_node_id, target=f"family_{p.family_id}", label="belongs_to"))

    # 3. Add GO Terms (deduplicating by go_id to create central nodes)
    go_terms = db.query(GoTerm).all()
    for go in go_terms:
        # Only use molecular function or biological process to keep the graph focused on biology/targets
        if go.category in ["molecular_function", "biological_process"]:
            go_node_id = f"go_{go.go_id}"
            if go_node_id not in nodes:
                nodes[go_node_id] = Node(id=go_node_id, group="go_term", label=go.term)
            
            # Link Protein to GO Term
            links.append(Link(source=f"protein_{go.protein_id}", target=go_node_id, label="has_function"))

    return GraphData(
        nodes=list(nodes.values()),
        links=links
    )
