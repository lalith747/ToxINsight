from typing import List

from pydantic import BaseModel


class FamilyStat(BaseModel):
    code: str
    name: str
    protein_count: int


class DashboardStats(BaseModel):
    total_proteins: int
    total_structures: int
    total_species: int
    families: List[FamilyStat]

class CompositionStat(BaseModel):
    family_name: str
    protein_count: int
    percentage: float

class CompositionResponse(BaseModel):
    species_id: int
    species_name: str
    composition: List[CompositionStat]
