from pydantic import BaseModel


class FamilyBase(BaseModel):
    code: str
    name: str


class FamilyResponse(FamilyBase):
    id: int

    class Config:
        from_attributes = True
