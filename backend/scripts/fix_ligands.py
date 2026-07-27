import sys
import os
sys.path.insert(0, os.path.dirname(os.path.dirname(os.path.abspath(__file__))))
from app.core.database import SessionLocal
from app.models.binding import ProteinLigand
db = SessionLocal()
all_ligands = db.query(ProteinLigand).all()
proteins_with_valid = set(l.protein_id for l in all_ligands if l.monomer_id != "NO_DATA")

# Find and delete NO_DATA rows for proteins that also have valid ligands
deleted_count = 0
for l in all_ligands:
    if l.monomer_id == "NO_DATA" and l.protein_id in proteins_with_valid:
        db.delete(l)
        deleted_count += 1

db.commit()
print(f"Deleted {deleted_count} obsolete NO_DATA rows.")
db.close()
