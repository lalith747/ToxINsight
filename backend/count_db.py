import sys
import os
sys.path.append(os.path.join(os.path.dirname(__file__)))

from app.core.database import SessionLocal
from app.models.protein import Protein
from app.models.family import Family
from app.models.species import Species
from app.models.structure import Structure
from app.models.property import ProteinProperty
from app.models.go_term import GoTerm
from app.models.reference import Reference
from sqlalchemy import func

def count_all():
    db = SessionLocal()
    try:
        counts = {
            "Proteins": db.query(func.count(Protein.id)).scalar(),
            "Families": db.query(func.count(Family.id)).scalar(),
            "Species": db.query(func.count(Species.id)).scalar(),
            "Structures": db.query(func.count(Structure.id)).scalar(),
            "Properties": db.query(func.count(ProteinProperty.id)).scalar(),
            "GO Terms": db.query(func.count(GoTerm.id)).scalar(),
            "References": db.query(func.count(Reference.id)).scalar()
        }
        for k, v in counts.items():
            print(f"{k}: {v}")
    finally:
        db.close()

if __name__ == "__main__":
    count_all()
