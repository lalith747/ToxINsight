import sys
import os
sys.path.insert(0, os.path.dirname(os.path.dirname(os.path.abspath(__file__))))
from app.core.database import SessionLocal
from app.models.binding import ProteinLigand
db = SessionLocal()
all_ligands = db.query(ProteinLigand).all()
no_data_count = sum(1 for l in all_ligands if l.monomer_id == "NO_DATA")
valid_count = sum(1 for l in all_ligands if l.monomer_id != "NO_DATA")
print(f"Total rows: {len(all_ligands)}, NO_DATA: {no_data_count}, Valid: {valid_count}")
proteins_with_valid = len(set(l.protein_id for l in all_ligands if l.monomer_id != "NO_DATA"))
print(f"Proteins with valid ligands: {proteins_with_valid}")
db.close()
