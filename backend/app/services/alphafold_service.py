from __future__ import annotations

import os
import requests
import logging
from pathlib import Path
from sqlalchemy.orm import Session
from app.models.structure import Structure, StructureSource
from app.core.config import settings

logger = logging.getLogger(__name__)

ALPHAFOLD_API = "https://alphafold.ebi.ac.uk/api/prediction"
# Need to use the same path convention as the scripts
BASE_DIR = Path(__file__).resolve().parents[2]
ALPHAFOLD_DIR = BASE_DIR / "data" / "structures" / "alphafold"

def get_alphafold_prediction_metadata(uniprot_id: str) -> dict | None:
    """Fetch AlphaFold prediction metadata for a UniProt ID."""
    url = f"{ALPHAFOLD_API}/{uniprot_id}"
    try:
        resp = requests.get(url, timeout=30)
    except requests.RequestException as e:
        logger.error(f"Network error for {uniprot_id}: {e}")
        return None

    if resp.status_code != 200:
        return None

    data = resp.json()
    if isinstance(data, list) and len(data) > 0:
        return data[0]
    return None

def download_alphafold_cif(url: str, dest_path: Path) -> bool:
    """Download a CIF file from AlphaFold."""
    try:
        resp = requests.get(url, timeout=60, stream=True)
        resp.raise_for_status()
    except requests.RequestException as e:
        logger.error(f"Download failed for {dest_path.name}: {e}")
        return False

    dest_path.parent.mkdir(parents=True, exist_ok=True)
    with open(dest_path, "wb") as f:
        for chunk in resp.iter_content(chunk_size=8192):
            f.write(chunk)

    return True

def fetch_and_store_alphafold_model(protein_id: int, uniprot_id: str, db: Session) -> Structure | None:
    """
    Checks AlphaFold for a structure, downloads it, saves to DB, and returns it.
    If it already exists in DB, returns it.
    """
    # 1. Check if we already have it
    existing = db.query(Structure).filter(
        Structure.protein_id == protein_id,
        Structure.source == StructureSource.ALPHAFOLD
    ).first()
    
    if existing:
        return existing
        
    # 2. Check metadata
    prediction = get_alphafold_prediction_metadata(uniprot_id)
    if not prediction:
        return None
        
    cif_url = prediction.get("cifUrl") or prediction.get("pdbUrl")
    if not cif_url:
        return None
        
    plddt = prediction.get("globalMetrics", {}).get("plddt") or prediction.get("plddt")
    ptm = prediction.get("globalMetrics", {}).get("ptm") or prediction.get("ptm")
    iptm = prediction.get("globalMetrics", {}).get("iptm") or prediction.get("iptm")
    
    # 3. Download
    dest_path = ALPHAFOLD_DIR / f"{uniprot_id}.cif"
    if not dest_path.exists():
        if not download_alphafold_cif(cif_url, dest_path):
            return None
            
    # 4. Save to DB
    try:
        structure_row = Structure(
            protein_id=protein_id,
            source=StructureSource.ALPHAFOLD,
            pdb_id=None,
            method="AlphaFold prediction",
            resolution=None,
            chains=None,
            ligands=None,
            plddt=plddt,
            ptm=ptm,
            iptm=iptm,
            file_path=str(dest_path.relative_to(BASE_DIR)),
        )
        db.add(structure_row)
        db.commit()
        db.refresh(structure_row)
        return structure_row
    except Exception as e:
        logger.error(f"Failed to save AlphaFold structure for {uniprot_id} to DB: {e}")
        db.rollback()
        return None
