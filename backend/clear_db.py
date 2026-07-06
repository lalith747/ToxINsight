from app.core.database import SessionLocal, engine
from sqlalchemy import text

db = SessionLocal()
print("Dropping public schema...")
db.execute(text("DROP SCHEMA public CASCADE; CREATE SCHEMA public;"))
db.commit()
print("Schema recreated.")
