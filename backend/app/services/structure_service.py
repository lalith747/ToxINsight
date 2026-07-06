from sqlalchemy.orm import Session
from app.models.structure import Structure
from fastapi import HTTPException
from pathlib import Path
from fastapi.responses import FileResponse

from sqlalchemy import func

BASE_DIR = Path(__file__).resolve().parents[2]

def get_structure_by_pdb_id(db: Session, pdb_id: str) -> Structure:
    structure = db.query(Structure).filter(func.upper(Structure.pdb_id) == pdb_id.upper()).first()
    if not structure:
        raise HTTPException(status_code=404, detail="Structure not found")
    return structure

def get_structure_by_id(db: Session, structure_id: int) -> Structure:
    structure = db.query(Structure).filter(Structure.id == structure_id).first()
    if not structure:
        raise HTTPException(status_code=404, detail="Structure not found")
    return structure

def serve_structure_file(db: Session, pdb_id: str) -> FileResponse:
    structure = get_structure_by_pdb_id(db, pdb_id)
    file_path = BASE_DIR / structure.file_path
    
    if not file_path.exists():
        raise HTTPException(status_code=404, detail="Structure file not found on disk")
        
    return FileResponse(
        path=file_path,
        filename=file_path.name,
        media_type="chemical/x-mmcif" if file_path.suffix == ".cif" else "chemical/x-pdb"
    )

def serve_structure_file_by_id(db: Session, structure_id: int) -> FileResponse:
    structure = get_structure_by_id(db, structure_id)
    file_path = BASE_DIR / structure.file_path
    
    if not file_path.exists():
        raise HTTPException(status_code=404, detail="Structure file not found on disk")
        
    return FileResponse(
        path=file_path,
        filename=file_path.name,
        media_type="chemical/x-mmcif" if file_path.suffix == ".cif" else "chemical/x-pdb"
    )
