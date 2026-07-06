from typing import Optional
from pydantic import BaseModel


class StructureResponse(BaseModel):
    id: int
    pdb_id: Optional[str] = None
    source: str
    method: Optional[str] = None
    resolution: Optional[float] = None
    chains: Optional[str] = None
    ligands: Optional[str] = None
    plddt: Optional[float] = None
    ptm: Optional[float] = None
    iptm: Optional[float] = None
    file_path: Optional[str] = None

    class Config:
        from_attributes = True
