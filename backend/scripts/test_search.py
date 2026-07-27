import sys
import os
sys.path.insert(0, os.path.dirname(os.path.dirname(os.path.abspath(__file__))))
from app.core.database import SessionLocal
from app.schemas.search import SearchFilters
from app.services.search_service import search_proteins
db = SessionLocal()
try:
    total, pages, items = search_proteins(db, SearchFilters(q="SVMP", protein_family="SVMP"))
    print(f"Success! Found {total} proteins.")
except Exception as e:
    print(f"Error: {e}")
db.close()
