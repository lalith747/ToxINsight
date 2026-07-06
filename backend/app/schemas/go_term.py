from typing import Optional
from pydantic import BaseModel


class GoTermResponse(BaseModel):
    id: int
    go_id: str
    category: Optional[str] = None
    term: str

    class Config:
        from_attributes = True
