from app.core.database import SessionLocal
from app.models.analysis import ProteinPocket

db = SessionLocal()
total = db.query(ProteinPocket).count()
with_data = db.query(ProteinPocket).filter(ProteinPocket.pockets_data != '{}').count()
print(f"Total pockets: {total}, With data: {with_data}")
db.close()
