import sys
import os
sys.path.append(os.path.join(os.path.dirname(__file__)))

from app.core.database import SessionLocal
from app.models.protein import Protein
from sqlalchemy import text

db = SessionLocal()

res = db.execute(text("SELECT uniprot_id, name FROM proteins WHERE reviewed = false LIMIT 10;")).fetchall()
print("Sample unreviewed proteins:")
for r in res:
    print(f"{r[0]}: {r[1]}")

db.close()
