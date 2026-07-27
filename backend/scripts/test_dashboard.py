import sys
import os

sys.path.insert(0, os.path.dirname(os.path.dirname(os.path.abspath(__file__))))

from app.core.database import SessionLocal
from app.models.protein import Protein

def main():
    db = SessionLocal()
    from app.models.analysis import ProteinPocket, ProteinMotif
    from app.models.interaction import ProteinInteraction
    from app.models.binding import ProteinLigand
    
    print("Imports successful")
    
    total = db.query(Protein).count()
    proteins = db.query(Protein).order_by(Protein.id).offset(0).limit(50).all()
    
    print(f"Got {len(proteins)} proteins")
    
    for p in proteins:
        has_structure = len(p.structures) > 0
        pocket = db.query(ProteinPocket).filter(ProteinPocket.protein_id == p.id).first()
        motif = db.query(ProteinMotif).filter(ProteinMotif.protein_id == p.id).first()
        interaction = db.query(ProteinInteraction).filter(ProteinInteraction.protein_id == p.id).first()
        ligand = db.query(ProteinLigand).filter(ProteinLigand.protein_id == p.id).first()
        
    print("Loop successful")
    db.close()

if __name__ == '__main__':
    main()
