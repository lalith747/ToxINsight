from __future__ import annotations

import logging
import requests
from datetime import datetime, timedelta, timezone
from sqlalchemy.orm import Session
from app.models.protein import Protein
from app.models.binding import ProteinLigand

logger = logging.getLogger(__name__)

BINDINGDB_API_BASE = "https://bindingdb.org/rest"
DEFAULT_CUTOFF = 10000

def fetch_ligands_by_uniprot(uniprot_id: str, cutoff: int = DEFAULT_CUTOFF) -> list[dict]:
    """Fetches ligands from BindingDB for a given UniProt ID."""
    url = f"{BINDINGDB_API_BASE}/getLigandsByUniprot?uniprot={uniprot_id};{cutoff}"
    try:
        # Request explicitly asks for JSON, although BindingDB currently defaults to JSON
        headers = {"Accept": "application/json"}
        resp = requests.get(url, headers=headers, timeout=60)
        resp.raise_for_status()
        
        # BindingDB sometimes returns an empty string or just whitespace when there is no data
        if not resp.text or not resp.text.strip():
            return []
            
        data = resp.json()
        
        # Structure is usually: {"getLindsByUniprotResponse": {"bdb.affinities": [ ... ]}}
        root = data.get("getLindsByUniprotResponse", {})
        affinities = root.get("bdb.affinities", [])
        
        if not affinities:
            return []
            
        ligands = []
        for aff in affinities:
            monomer_id = str(aff.get("bdb.monomerid", ""))
            smiles = aff.get("bdb.smile", "")
            affinity_type = aff.get("bdb.affinity_type", "")
            affinity_value = str(aff.get("bdb.affinity", ""))
            
            if monomer_id and affinity_type and affinity_value:
                # Basic parsing to extract float from affinity value (e.g. ">10000" or "10.5")
                try:
                    # Strip non-numeric prefixes like >, <, ~, = and whitespace
                    clean_val = ''.join(c for c in affinity_value if c.isdigit() or c == '.')
                    if clean_val:
                        val_float = float(clean_val)
                        ligands.append({
                            "monomer_id": monomer_id,
                            "smiles": smiles,
                            "affinity_type": affinity_type,
                            "affinity_value": val_float,
                            "affinity_unit": "nM"
                        })
                except ValueError:
                    pass
                    
        return ligands
    except requests.exceptions.HTTPError as e:
        # Some APIs return 404 for "not found", but BindingDB typically returns 200 with empty body.
        # If they do return 400 or 404, we could treat it as no data, but let's be safe.
        if e.response.status_code in (400, 404):
            return []
        logger.error(f"HTTP error fetching ligands for {uniprot_id}: {e}")
        raise
    except Exception as e:
        logger.error(f"Failed to fetch ligands for {uniprot_id}: {e}")
        raise

def get_or_fetch_ligands(protein_id: int, db: Session) -> list[ProteinLigand]:
    """
    Checks cache first (90 days). If missing or stale, fetches from BindingDB,
    caches the results, and returns them.
    """
    protein = db.query(Protein).filter(Protein.id == protein_id).first()
    if not protein:
        return []
        
    # Check cache
    existing_ligands = db.query(ProteinLigand).filter(
        ProteinLigand.protein_id == protein_id
    ).all()
    
    if existing_ligands:
        # Check if the cache is still valid (90 days)
        first_entry = existing_ligands[0]
        if first_entry.fetched_at:
            fetched_at = first_entry.fetched_at
            if fetched_at.tzinfo is None:
                fetched_at = fetched_at.replace(tzinfo=timezone.utc)
                
            if (datetime.now(timezone.utc) - fetched_at) < timedelta(days=90):
                # Cache is valid
                return existing_ligands
                
        # Cache is stale, delete old entries
        db.query(ProteinLigand).filter(ProteinLigand.protein_id == protein_id).delete()
        db.commit()

    # Fetch from BindingDB
    ligands_data = fetch_ligands_by_uniprot(protein.uniprot_id)
    
    new_ligands = []
    for l in ligands_data:
        ligand = ProteinLigand(
            protein_id=protein.id,
            monomer_id=l["monomer_id"],
            smiles=l.get("smiles"),
            affinity_type=l["affinity_type"],
            affinity_value=l["affinity_value"],
            affinity_unit=l["affinity_unit"],
            status="cached"
        )
        new_ligands.append(ligand)
        db.add(ligand)
        
    if new_ligands:
        try:
            db.commit()
            for lig in new_ligands:
                db.refresh(lig)
        except Exception as e:
            logger.error(f"Failed to cache ligands for {protein.uniprot_id}: {e}")
            db.rollback()
            
    return new_ligands
