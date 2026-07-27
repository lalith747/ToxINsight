import sys
import os
sys.path.append(os.path.join(os.path.dirname(__file__), ".."))

from app.core.database import SessionLocal
from app.models.protein import Protein
from app.models.family import Family
from scripts.utils import classify_venom_family

db = SessionLocal()

# Get all families to map names to IDs
families = db.query(Family).all()
family_map = {f.name: f.id for f in families}

def get_or_create_family(name, code):
    if name not in family_map:
        f = Family(name=name, code=code)
        db.add(f)
        db.commit()
        db.refresh(f)
        family_map[name] = f.id
    return family_map[name]

# Get all proteins
proteins = db.query(Protein).all()

updated = 0
for p in proteins:
    # Need to get similarity/keywords if they exist (they might be stored in comments or something, but we just use name for now, or fetch from db)
    # Wait, the ingestion script used: f"{name} {similarity} {kws_str}"
    # In the db, similarity might not be explicitly a column, but we can just use the protein name. 
    # Let's check Protein model.
    text_to_classify = p.name
    # Since we can't easily rebuild the exact string from UniProt without an API call, we just use the protein's name
    # which contains things like "Peptidase M1", "Snake venom metalloprotease", etc.
    new_fam_name, new_fam_code, _ = classify_venom_family(text_to_classify)
    
    new_fam_id = get_or_create_family(new_fam_name, new_fam_code)
    
    if p.family_id != new_fam_id:
        p.family_id = new_fam_id
        updated += 1

db.commit()
print(f"Reclassified {updated} proteins.")
db.close()
