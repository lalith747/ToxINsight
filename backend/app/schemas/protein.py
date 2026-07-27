from typing import List, Optional

from pydantic import BaseModel

from .family import FamilyResponse
from .go_term import GoTermResponse
from .property import PropertyResponse
from .reference import ReferenceResponse
from .species import SpeciesResponse
from .structure import StructureResponse


class ProteinSummary(BaseModel):
    id: int
    uniprot_id: str
    name: str
    function: Optional[str] = None
    length: int
    reviewed: bool = True
    species: SpeciesResponse
    family: FamilyResponse

    class Config:
        from_attributes = True


class ProteinDetail(ProteinSummary):
    sequence: str
    signal_peptide: Optional[str] = None
    domains: Optional[str] = None

    properties: Optional[PropertyResponse] = None
    structures: List[StructureResponse] = []
    go_terms: List[GoTermResponse] = []
    references: List[ReferenceResponse] = []

    class Config:
        from_attributes = True
