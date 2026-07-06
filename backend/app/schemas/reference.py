from typing import Optional
from pydantic import BaseModel


class ReferenceResponse(BaseModel):
    id: int
    pubmed_id: Optional[str] = None
    doi: Optional[str] = None
    title: Optional[str] = None
    authors: Optional[str] = None
    journal: Optional[str] = None
    year: Optional[int] = None

    class Config:
        from_attributes = True
