from app.core.database import SessionLocal
from app.models.structure import Structure
from app.models.protein import Protein
db = SessionLocal()
print("Structures:")
for s in db.query(Structure).limit(5).all():
    print(s.pdb_id)
print("\nProtein:")
p = db.query(Protein).filter(Protein.uniprot_id == 'P0C1Z0').first()
print(p.uniprot_id, p.name)
if p.properties:
    print(p.properties.molecular_weight)
