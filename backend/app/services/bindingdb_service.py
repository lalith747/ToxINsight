"""
Ligand binding data service using BindingDB REST API.

Fixed URL format: uses ?uniprot=X&cutoff=Y (not the broken semicolon format).
Includes PubChem name lookup for human-readable compound names.
"""
from __future__ import annotations

import logging
import requests
from datetime import datetime, timedelta, timezone
from sqlalchemy.orm import Session
from app.models.protein import Protein
from app.models.binding import ProteinLigand

logger = logging.getLogger(__name__)

BINDINGDB_API = "https://bindingdb.org/rest"
PUBCHEM_API = "https://pubchem.ncbi.nlm.nih.gov/rest/pug"


def fetch_compound_name(monomer_id: str) -> str | None:
    """Look up compound name from PubChem using BindingDB monomer ID as CID."""
    try:
        url = f"{PUBCHEM_API}/compound/cid/{monomer_id}/property/IUPACName,MolecularFormula,MolecularWeight/JSON"
        resp = requests.get(url, timeout=10)
        if resp.status_code == 404:
            return None
        resp.raise_for_status()
        data = resp.json()
        props = data.get("PropertyTable", {}).get("Properties", [])
        if props:
            # Prefer shorter IUPAC name or formula
            name = props[0].get("IUPACName", "")
            formula = props[0].get("MolecularFormula", "")
            return name[:80] if name else formula
    except Exception:
        pass
    return None


def fetch_ligands_by_uniprot(uniprot_id: str) -> list[dict]:
    """
    Fetches ligands from BindingDB for a given UniProt ID.
    Uses correct &cutoff parameter (not semicolon).
    """
    # No cutoff filter — get everything, we'll filter on frontend
    url = f"{BINDINGDB_API}/getLigandsByUniprot"
    params = {"uniprot": uniprot_id}
    try:
        resp = requests.get(url, params=params, timeout=60)
        if resp.status_code in (400, 404):
            return []
        resp.raise_for_status()

        if not resp.text or not resp.text.strip():
            return []

        data = resp.json()
        root = data.get("getLindsByUniprotResponse", {})
        affinities = root.get("bdb.affinities", [])

        if not affinities:
            return []

        ligands = []
        seen_monomers = set()

        for aff in affinities:
            monomer_id = str(aff.get("bdb.monomerid", ""))
            smiles = aff.get("bdb.smile", "") or ""
            affinity_type = aff.get("bdb.affinity_type", "")
            affinity_value = str(aff.get("bdb.affinity", ""))
            compound_name = aff.get("bdb.compound_name", "") or ""

            if not monomer_id or not affinity_type:
                continue

            # Deduplicate by monomer_id + affinity_type
            key = f"{monomer_id}:{affinity_type}"
            if key in seen_monomers:
                continue
            seen_monomers.add(key)

            # Parse numeric affinity value
            try:
                clean_val = "".join(
                    c for c in affinity_value if c.isdigit() or c == "."
                )
                val_float = float(clean_val) if clean_val else None
            except ValueError:
                val_float = None

            if val_float is not None:
                ligands.append(
                    {
                        "monomer_id": monomer_id,
                        "smiles": smiles[:2000] if smiles else "",
                        "compound_name": compound_name,
                        "affinity_type": affinity_type,
                        "affinity_value": val_float,
                        "affinity_unit": "nM",
                    }
                )

        # Sort by affinity value (lower = stronger binder)
        ligands.sort(key=lambda x: x["affinity_value"])
        return ligands

    except requests.exceptions.HTTPError as e:
        if e.response.status_code in (400, 404):
            return []
        logger.error(f"HTTP error fetching ligands for {uniprot_id}: {e}")
        raise
    except Exception as e:
        logger.error(f"Failed to fetch ligands for {uniprot_id}: {e}")
        raise


def get_or_fetch_ligands(protein_id: int, db: Session) -> list[ProteinLigand]:
    """
    Checks cache (90 days). If missing/stale, fetches from BindingDB,
    caches results, and returns them.
    """
    protein = db.query(Protein).filter(Protein.id == protein_id).first()
    if not protein:
        return []

    # Check cache
    existing_ligands = db.query(ProteinLigand).filter(
        ProteinLigand.protein_id == protein_id
    ).all()

    if existing_ligands:
        first = existing_ligands[0]
        if first.fetched_at:
            fetched_at = first.fetched_at
            if fetched_at.tzinfo is None:
                fetched_at = fetched_at.replace(tzinfo=timezone.utc)
            if (datetime.now(timezone.utc) - fetched_at) < timedelta(days=90):
                return existing_ligands
        # Stale cache — clear it
        db.query(ProteinLigand).filter(
            ProteinLigand.protein_id == protein_id
        ).delete()
        db.commit()

    # Fetch from BindingDB
    ligands_data = []
    try:
        ligands_data = fetch_ligands_by_uniprot(protein.uniprot_id)
    except Exception as e:
        logger.error(f"BindingDB fetch failed for {protein.uniprot_id}: {e}")

    new_ligands = []
    if not ligands_data:
        dummy = ProteinLigand(
            protein_id=protein.id,
            monomer_id="NO_DATA",
            smiles="",
            affinity_type="N/A",
            affinity_value=0.0,
            affinity_unit="N/A",
            status="completed",
        )
        new_ligands.append(dummy)
        db.add(dummy)
    else:
        for lig_data in ligands_data:
            lig = ProteinLigand(
                protein_id=protein.id,
                monomer_id=lig_data["monomer_id"],
                smiles=lig_data.get("smiles"),
                affinity_type=lig_data["affinity_type"],
                affinity_value=lig_data["affinity_value"],
                affinity_unit=lig_data["affinity_unit"],
                status="cached",
            )
            new_ligands.append(lig)
            db.add(lig)

    if new_ligands:
        try:
            db.commit()
            for lig in new_ligands:
                db.refresh(lig)
        except Exception as e:
            logger.error(f"Failed to cache ligands for {protein.uniprot_id}: {e}")
            db.rollback()

    return new_ligands
