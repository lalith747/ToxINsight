from fastapi import APIRouter, Depends
from fastapi.responses import FileResponse
from sqlalchemy.orm import Session

from app.core.database import get_db
from app.schemas.structure import StructureResponse
from app.services import structure_service

router = APIRouter(prefix="/structures", tags=["structures"])


@router.get("/pdb/{pdb_id}", response_model=StructureResponse)
def get_structure_by_pdb(pdb_id: str, db: Session = Depends(get_db)):
    return structure_service.get_structure_by_pdb_id(db, pdb_id)

@router.get("/pdb/{pdb_id}/download", response_class=FileResponse)
def download_structure_by_pdb(pdb_id: str, db: Session = Depends(get_db)):
    return structure_service.serve_structure_file(db, pdb_id)

@router.get("/{structure_id}", response_model=StructureResponse)
def get_structure(structure_id: int, db: Session = Depends(get_db)):
    return structure_service.get_structure_by_id(db, structure_id)

@router.get("/{structure_id}/download", response_class=FileResponse)
def download_structure(structure_id: int, db: Session = Depends(get_db)):
    return structure_service.serve_structure_file_by_id(db, structure_id)
