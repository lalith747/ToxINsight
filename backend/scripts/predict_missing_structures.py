"""
Predict structures for proteins missing experimental or AlphaFold models using the ESMFold API.
"""

import sys
import time
from pathlib import Path
import requests

BASE_DIR = Path(__file__).resolve().parents[1]
sys.path.insert(0, str(BASE_DIR))

from app.core.database import SessionLocal
from app.models.protein import Protein
from app.models.structure import Structure, StructureSource

ESMFOLD_API = "https://api.esmatlas.com/foldSequence/v1/pdb/"
ESMFOLD_DIR = BASE_DIR / "data" / "structures" / "esmfold"

def extract_mean_plddt(pdb_string: str) -> float | None:
    """Extract mean pLDDT from the B-factor column of ATOM records."""
    plddts = []
    for line in pdb_string.splitlines():
        if line.startswith("ATOM  "):
            try:
                # B-factor is in columns 61-66 in PDB format
                b_factor = float(line[60:66].strip())
                plddts.append(b_factor)
            except ValueError:
                pass
    if plddts:
        return sum(plddts) / len(plddts)
    return None

def main():
    ESMFOLD_DIR.mkdir(parents=True, exist_ok=True)
    db = SessionLocal()
    
    # Proteins that have NO structure entries
    existing_structs = {s.protein_id for s in db.query(Structure.protein_id).all()}
    missing_proteins = db.query(Protein).filter(~Protein.id.in_(existing_structs)).all()
    
    total = len(missing_proteins)
    print(f"Found {total} proteins without any structure.")
    
    success = 0
    errors = 0
    
    for i, protein in enumerate(missing_proteins):
        print(f"[{i+1}/{total}] Predicting ESMFold for {protein.uniprot_id} (len={len(protein.sequence)})...", end=" ", flush=True)
        
        # ESMFold API is generally limited to 400 amino acids for fast folding.
        if len(protein.sequence) > 400:
            print("SKIPPED (Sequence > 400 aa)")
            continue
            
        try:
            res = requests.post(ESMFOLD_API, data=protein.sequence, timeout=60)
            if res.status_code == 200:
                pdb_str = res.text
                
                # Save PDB
                pdb_path = ESMFOLD_DIR / f"{protein.uniprot_id}.pdb"
                with open(pdb_path, "w") as f:
                    f.write(pdb_str)
                    
                # Calculate pLDDT
                plddt = extract_mean_plddt(pdb_str)
                
                # Add DB record
                struct = Structure(
                    protein_id=protein.id,
                    source=StructureSource.ESMFOLD,
                    method="ESMFold prediction",
                    plddt=plddt,
                    file_path=str(pdb_path.relative_to(BASE_DIR))
                )
                db.add(struct)
                db.commit()
                print(f"SUCCESS (pLDDT: {plddt:.1f})")
                success += 1
            elif res.status_code == 429:
                print("RATE LIMITED, sleeping 10s...")
                time.sleep(10)
                db.rollback()
                continue
            elif res.status_code == 500:
                print("API ERROR (500)")
                db.rollback()
            else:
                print(f"FAILED (HTTP {res.status_code})")
                db.rollback()
                
        except Exception as e:
            print(f"ERROR: {e}")
            db.rollback()
            errors += 1
            
        # polite sleep
        time.sleep(1.5)
        
    db.close()
    print(f"\\nDone! Predicted: {success}, Errors: {errors}")

if __name__ == "__main__":
    main()
