from typing import List
from sqlalchemy.orm import Session
from app.models.family import Family

def get_all_families(db: Session) -> List[Family]:
    return db.query(Family).order_by(Family.name).all()

def get_family_by_code(db: Session, code: str) -> Family:
    return db.query(Family).filter(Family.code == code).first()
