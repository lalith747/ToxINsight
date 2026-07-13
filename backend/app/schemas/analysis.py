from pydantic import BaseModel
from typing import Optional

class AnalysisDashboardItem(BaseModel):
    protein_id: int
    uniprot_id: str
    name: str
    has_structure: bool
    pockets_status: str
    motifs_status: str
    interactions_status: str
    ligands_status: str
