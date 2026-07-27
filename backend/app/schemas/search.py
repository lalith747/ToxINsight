from typing import Optional

from pydantic import BaseModel

from .pagination import PaginatedResponse
from .protein import ProteinSummary


class SearchFilters(BaseModel):
    q: Optional[str] = None
    species_id: Optional[int] = None
    protein_family: Optional[str] = None
    taxonomic_family: Optional[str] = None
    has_experimental_structure: Optional[bool] = None
    reviewed_only: Optional[bool] = None
    min_mw: Optional[float] = None
    max_mw: Optional[float] = None


class SearchResult(PaginatedResponse[ProteinSummary]):
    pass
