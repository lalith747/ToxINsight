import sys
import os
sys.path.append(os.path.join(os.path.dirname(__file__)))

from sqlalchemy import text
from app.core.database import SessionLocal

db = SessionLocal()

print("Indexes on species:")
res = db.execute(text("SELECT indexname, indexdef FROM pg_indexes WHERE tablename = 'species';")).fetchall()
for r in res:
    print(f"- {r[0]}: {r[1]}")

print("\nIndexes on proteins:")
res = db.execute(text("SELECT indexname, indexdef FROM pg_indexes WHERE tablename = 'proteins';")).fetchall()
for r in res:
    print(f"- {r[0]}: {r[1]}")

print("\nReferences count:")
res = db.execute(text('SELECT count(*) FROM "references";')).scalar()
print(res)

db.close()
