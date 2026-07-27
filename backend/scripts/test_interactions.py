import sys
import os
sys.path.insert(0, os.path.dirname(os.path.dirname(os.path.abspath(__file__))))
from app.core.database import SessionLocal
from app.models.interaction import ProteinInteraction
db = SessionLocal()
all_ints = db.query(ProteinInteraction).all()

proteins_with_valid = set(i.protein_id for i in all_ints if i.partner_string_id != "NO_DATA")
proteins_with_nodata = set(i.protein_id for i in all_ints if i.partner_string_id == "NO_DATA")
intersection = proteins_with_valid.intersection(proteins_with_nodata)
print(f"Proteins with BOTH valid and NO_DATA interactions: {len(intersection)}")
print(f"Total valid proteins: {len(proteins_with_valid)}")
db.close()
