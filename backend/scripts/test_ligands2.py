import sys
import os
sys.path.insert(0, os.path.dirname(os.path.dirname(os.path.abspath(__file__))))
from app.core.database import SessionLocal
from app.models.binding import ProteinLigand
db = SessionLocal()
all_ligands = db.query(ProteinLigand).all()

proteins_with_valid = set(l.protein_id for l in all_ligands if l.monomer_id != "NO_DATA")
proteins_with_nodata = set(l.protein_id for l in all_ligands if l.monomer_id == "NO_DATA")
intersection = proteins_with_valid.intersection(proteins_with_nodata)
print(f"Proteins with BOTH valid and NO_DATA: {len(intersection)}")
db.close()
