import sys
from pathlib import Path
import re

BASE_DIR = Path(__file__).resolve().parents[1]
sys.path.insert(0, str(BASE_DIR))

from app.core.database import SessionLocal
from app.models.structure import Structure, StructureSource

def backfill_plddt():
    db = SessionLocal()
    
    alphafold_structures = db.query(Structure).filter(
        Structure.source == StructureSource.ALPHAFOLD,
        Structure.plddt == None
    ).all()
    
    print(f"Found {len(alphafold_structures)} AlphaFold structures needing pLDDT backfill.")
    
    updated_count = 0
    for structure in alphafold_structures:
        cif_path = BASE_DIR / structure.file_path
        if not cif_path.exists():
            continue
            
        plddt_val = None
        with open(cif_path, "r") as f:
            for line in f:
                if line.startswith("_ma_qa_metric_global.metric_value"):
                    parts = line.strip().split()
                    if len(parts) == 2:
                        try:
                            plddt_val = float(parts[1])
                        except ValueError:
                            pass
                    break
                    
        if plddt_val is not None:
            structure.plddt = plddt_val
            updated_count += 1
            
        if updated_count % 100 == 0:
            db.commit()
            print(f"Processed {updated_count} structures...")
            
    db.commit()
    print(f"Successfully updated pLDDT for {updated_count} structures.")
    db.close()

if __name__ == "__main__":
    backfill_plddt()
