import sys
import os

sys.path.insert(0, os.path.dirname(os.path.dirname(os.path.abspath(__file__))))

from app.core.database import SessionLocal
from app.models.protein import Protein
from app.models.structure import Structure
from app.models.property import ProteinProperty
from app.models.analysis import ProteinPocket
from sqlalchemy import func

def main():
    db = SessionLocal()
    
    total_proteins = db.query(Protein).count()
    
    # query for proteins that have at least one structure, one property, and pocket status = completed
    query = db.query(Protein.id).join(Structure).join(ProteinProperty).join(ProteinPocket).filter(ProteinPocket.status == 'completed')
    
    # we need distinct to avoid double counting if a protein has multiple structures
    fully_populated = query.distinct().count()
    
    print(f"Total Proteins: {total_proteins}")
    print(f"Fully Populated: {fully_populated}")
    
    db.close()

if __name__ == '__main__':
    main()
