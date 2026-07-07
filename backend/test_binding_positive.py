import os
import sys
sys.path.insert(0, os.path.abspath(os.path.dirname(__file__)))
from app.services.bindingdb_service import fetch_ligands_by_uniprot

print("Testing BindingDB for P02708...")
ligands = fetch_ligands_by_uniprot("P02708", cutoff=10000)

print(f"Total ligands found: {len(ligands)}")
if ligands:
    print("Sample of first 3 ligands:")
    for l in ligands[:3]:
        print(l)
