from pydantic import BaseModel
from typing import List, Optional
from .species import SpeciesResponse

class TaxonomyGroupCount(BaseModel):
    name: str
    species_count: int
    protein_count: int

class TaxonomyGroupDetail(BaseModel):
    name: str
    species: List[SpeciesResponse]
