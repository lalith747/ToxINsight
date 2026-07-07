from __future__ import annotations

import logging
import requests
from datetime import datetime, timedelta, timezone
from sqlalchemy.orm import Session
from app.models.protein import Protein
from app.models.interaction import ProteinInteraction

logger = logging.getLogger(__name__)

STRING_API_BASE = "https://string-db.org/api/json"

def map_uniprot_to_string(uniprot_id: str, taxon_id: int) -> str | None:
    """Maps a UniProt ID to a STRING ID."""
    url = f"{STRING_API_BASE}/get_string_ids?identifiers={uniprot_id}&species={taxon_id}"
    try:
        resp = requests.get(url, timeout=30)
        if resp.status_code == 400:
            return None # Expected if species taxonomy is unsupported or ID not found
        resp.raise_for_status()
        data = resp.json()
        if data and len(data) > 0:
            return data[0].get("stringId")
    except requests.exceptions.RequestException as e:
        logger.error(f"Failed to map UniProt to STRING for {uniprot_id}: {e}")
        raise
    return None

def fetch_interaction_partners(string_id: str, taxon_id: int, limit: int = 20) -> list[dict]:
    """Fetches interaction partners from STRING DB. Sorts by score descending."""
    # We omit required_score to ensure we get results even if scores are low,
    # relying on limit and score sorting instead of a hard cutoff.
    url = f"{STRING_API_BASE}/interaction_partners?identifiers={string_id}&species={taxon_id}&limit={limit}"
    try:
        resp = requests.get(url, timeout=30)
        if resp.status_code == 400:
            return []
        resp.raise_for_status()
        data = resp.json()
        
        # Sort by score descending (API usually does this, but being explicit)
        data.sort(key=lambda x: x.get("score", 0), reverse=True)
        return data[:limit]
    except requests.exceptions.RequestException as e:
        logger.error(f"Failed to fetch interaction partners for {string_id}: {e}")
        raise

def get_or_fetch_interactions(protein_id: int, db: Session) -> list[ProteinInteraction]:
    """
    Checks cache first (90 days). If missing or stale, fetches from STRING DB,
    caches the results, and returns them.
    """
    protein = db.query(Protein).filter(Protein.id == protein_id).first()
    if not protein:
        return []
        
    # Check cache
    existing_interactions = db.query(ProteinInteraction).filter(
        ProteinInteraction.protein_id == protein_id
    ).all()
    
    if existing_interactions:
        # Check if the cache is still valid (90 days)
        first_entry = existing_interactions[0]
        if first_entry.fetched_at:
            # SQLAlchemy datetime might be naive or aware depending on DB dialect.
            # Make sure we compare correctly.
            fetched_at = first_entry.fetched_at
            if fetched_at.tzinfo is None:
                fetched_at = fetched_at.replace(tzinfo=timezone.utc)
                
            if (datetime.now(timezone.utc) - fetched_at) < timedelta(days=90):
                # Cache is valid
                return existing_interactions
                
        # Cache is stale, delete old entries
        db.query(ProteinInteraction).filter(ProteinInteraction.protein_id == protein_id).delete()
        db.commit()

    # Fetch from STRING
    taxon_id = protein.species.taxonomy_id if protein.species else 9606 # fallback to human if unknown
    
    string_id = map_uniprot_to_string(protein.uniprot_id, taxon_id)
    if not string_id:
        return []
        
    partners = fetch_interaction_partners(string_id, taxon_id, limit=20)
    
    new_interactions = []
    for p in partners:
        # For STRING API: score is between 0 and 1 (so multiply by 1000 for standard format, 
        # or just use as returned. STRING usually returns score, escore, dscore, tscore as floats [0-1]).
        # The schema uses int, so we multiply by 1000.
        
        # NOTE: string-db.org/api/json actually returns scores multiplied by 1000 in interaction_partners,
        # e.g., score = 0.981 -> 981 or score = 0.981 depending on format. Let's handle both.
        def _parse_score(val):
            if val is None:
                return None
            val_float = float(val)
            if val_float <= 1.0:
                return int(val_float * 1000)
            return int(val_float)
            
        interaction = ProteinInteraction(
            protein_id=protein.id,
            partner_string_id=p.get("stringId_B") or p.get("preferredName_B", "unknown"),
            partner_name=p.get("preferredName_B", "unknown"),
            combined_score=_parse_score(p.get("score", 0)),
            experimental_score=_parse_score(p.get("escore")),
            database_score=_parse_score(p.get("dscore")),
            textmining_score=_parse_score(p.get("tscore")),
            status="cached"
        )
        new_interactions.append(interaction)
        db.add(interaction)
        
    if new_interactions:
        try:
            db.commit()
            for ix in new_interactions:
                db.refresh(ix)
        except Exception as e:
            logger.error(f"Failed to cache interactions for {protein.uniprot_id}: {e}")
            db.rollback()
            raise
            
    # Sort descending by score just in case before returning
    new_interactions.sort(key=lambda x: x.combined_score or 0, reverse=True)
    return new_interactions
