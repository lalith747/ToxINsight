from typing import Optional
from pydantic import BaseModel


class SpeciesBase(BaseModel):
    taxonomy_id: int
    scientific_name: str
    common_name: Optional[str] = None
    lineage: Optional[str] = None


class SpeciesResponse(SpeciesBase):
    id: int

    class Config:
        from_attributes = True
