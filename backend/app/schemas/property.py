from typing import Optional
from pydantic import BaseModel


class PropertyResponse(BaseModel):
    id: int
    molecular_weight: Optional[float] = None
    isoelectric_point: Optional[float] = None
    charge_at_ph7: Optional[float] = None
    gravy: Optional[float] = None
    instability_index: Optional[float] = None
    aliphatic_index: Optional[float] = None
    aromaticity: Optional[float] = None
    extinction_coefficient: Optional[float] = None

    class Config:
        from_attributes = True
