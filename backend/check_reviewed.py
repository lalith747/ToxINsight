import sys
import os
sys.path.append(os.path.join(os.path.dirname(__file__)))

from sqlalchemy import text
from app.core.database import SessionLocal

db = SessionLocal()

print("Reviewed status count:")
res = db.execute(text("SELECT reviewed, count(*) FROM proteins GROUP BY reviewed;")).fetchall()
for r in res:
    print(f"Reviewed={r[0]}: {r[1]}")

print("\nTrEMBL (Unreviewed) counts by Family:")
res = db.execute(text("""
    SELECT f.name, count(*) 
    FROM proteins p
    JOIN families f ON p.family_id = f.id
    WHERE p.reviewed = false
    GROUP BY f.name;
""")).fetchall()
for r in res:
    print(f"{r[0]}: {r[1]}")

db.close()
