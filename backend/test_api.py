from app.core.database import SessionLocal
from app.services.protein_service import get_protein_by_uniprot_id
from app.schemas.protein import ProteinDetail

db = SessionLocal()
protein_db = get_protein_by_uniprot_id(db, "P0C1Z0")
print("DB query successful")
try:
    schema = ProteinDetail.model_validate(protein_db)
    print("Pydantic validation successful")
except Exception as e:
    print("Error during validation:")
    print(e)
