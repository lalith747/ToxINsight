import sys
import os
sys.path.append(os.path.join(os.path.dirname(__file__)))

from sqlalchemy.orm import Session
from sqlalchemy import text, func
from app.core.database import SessionLocal
from app.models.protein import Protein
from app.models.family import Family
from app.models.species import Species

db = SessionLocal()

# 1. Get counts
print("DB Counts by Family:")
counts = db.query(Family.name, func.count(Protein.id)).join(Protein, Family.id == Protein.family_id).group_by(Family.name).all()
for f, c in sorted(counts, key=lambda x: x[1], reverse=True):
    print(f"{f}: {c}")

# 2. Check GIN indexes and performance
print("\nChecking EXPLAIN ANALYZE for Species Genus search:")
res = db.execute(text("EXPLAIN ANALYZE SELECT * FROM species WHERE genus ILIKE '%Bothrops%';")).fetchall()
for r in res:
    print(r[0])
    
print("\nChecking EXPLAIN ANALYZE for Protein name search:")
res = db.execute(text("EXPLAIN ANALYZE SELECT * FROM proteins WHERE name ILIKE '%toxin%';")).fetchall()
for r in res:
    print(r[0])

print("\nChecking References Count (should not be 0):")
res = db.execute(text("SELECT count(*) FROM references;")).scalar()
print(f"Total references: {res}")

db.close()
