import sys
import os

sys.path.insert(0, os.path.dirname(os.path.dirname(os.path.abspath(__file__))))

from app.core.database import SessionLocal
from app.models.protein import Protein
from app.models.structure import Structure
from app.models.property import ProteinProperty
from app.models.analysis import ProteinPocket, ProteinMotif
from app.models.binding import ProteinLigand
from app.models.interaction import ProteinInteraction
from sqlalchemy import func

def main():
    db = SessionLocal()
    
    total = db.query(Protein).count()
    structures = db.query(Protein.id).join(Structure).distinct().count()
    properties = db.query(Protein.id).join(ProteinProperty).distinct().count()
    pockets = db.query(Protein.id).join(ProteinPocket).filter(ProteinPocket.status == 'completed').distinct().count()
    motifs = db.query(Protein.id).join(ProteinMotif).filter(ProteinMotif.status == 'completed').distinct().count()
    ligands = db.query(ProteinLigand.protein_id).filter(ProteinLigand.monomer_id != 'NO_DATA').distinct().count()
    interactions = db.query(ProteinInteraction.protein_id).filter(ProteinInteraction.partner_string_id != 'NO_DATA').distinct().count()
    
    print(f"Total Proteins: {total}")
    print(f"Structures: {structures}")
    print(f"Properties: {properties}")
    print(f"Pockets (DoGSite/Folds): {pockets}")
    print(f"Motifs (Foldseek): {motifs}")
    print(f"Ligands: {ligands}")
    print(f"Interactions: {interactions}")
    
    db.close()

if __name__ == '__main__':
    main()
