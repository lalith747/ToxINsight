from typing import Optional
from pydantic import BaseModel


class SpeciesBase(BaseModel):
    taxonomy_id: Optional[str] = None
    scientific_name: str
    common_name: Optional[str] = None
    genus: Optional[str] = None
    taxonomic_family: Optional[str] = None


class SpeciesResponse(SpeciesBase):
    id: int

    class Config:
        from_attributes = True
