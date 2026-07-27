from pydantic import BaseModel, field_validator
from typing import Optional


class MSASubmitRequest(BaseModel):
    protein_ids: list[int]

    @field_validator("protein_ids")
    @classmethod
    def require_at_least_two(cls, v: list[int]) -> list[int]:
        if len(v) < 2:
            raise ValueError(
                "At least 2 protein IDs are required for multiple sequence alignment."
            )
        return v


class MSAJobResponse(BaseModel):
    job_id: str
    status: str


class MSAResultResponse(BaseModel):
    job_id: str
    status: str
    alignment: Optional[str] = None
    protein_ids: list[int]
