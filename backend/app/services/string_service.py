"""
Protein interaction service using UniProt IntAct data.

Replaced STRING DB (which doesn't cover snake/venom species) with
UniProt's curated interaction data via their REST API. This source:
- Covers venom proteins directly (IntAct experimental data)
- Returns human targets that venom proteins interact with
- No species taxonomy restriction
"""
from __future__ import annotations

import logging
import requests
from datetime import datetime, timedelta, timezone
from sqlalchemy.orm import Session
from app.models.protein import Protein
from app.models.interaction import ProteinInteraction

logger = logging.getLogger(__name__)

UNIPROT_API = "https://rest.uniprot.org/uniprotkb"


def fetch_uniprot_interactions(uniprot_id: str) -> list[dict]:
    """
    Fetches protein-protein interactions from UniProt's IntAct data.
    Returns list of interaction dicts with partner info.
    """
    url = f"{UNIPROT_API}/{uniprot_id}.json"
    try:
        resp = requests.get(url, timeout=30)
        if resp.status_code == 404:
            return []
        resp.raise_for_status()
        data = resp.json()
    except requests.exceptions.RequestException as e:
        logger.error(f"Failed to fetch UniProt data for {uniprot_id}: {e}")
        raise

    interactions = []

    # Extract from comments section
    for comment in data.get("comments", []):
        if comment.get("commentType") != "INTERACTION":
            continue
        for ix in comment.get("interactions", []):
            partner = ix.get("interactantTwo", {})
            partner_acc = partner.get("uniProtKBAccession", "")
            gene_name = partner.get("geneName", "")
            n_exp = ix.get("numberOfExperiments", 0)
            cross_org = ix.get("organismDiffer", False)

            if partner_acc and partner_acc != uniprot_id:
                interactions.append({
                    "partner_string_id": partner_acc,  # Using IntAct accession in this field
                    "partner_name": gene_name or partner_acc,
                    "combined_score": min(n_exp * 100, 1000),  # Scale experiments → score
                    "experimental_score": min(n_exp * 100, 1000),
                    "database_score": 1000,  # IntAct is a curated database
                    "textmining_score": 0,
                    "cross_organism": cross_org,
                    "n_experiments": n_exp,
                })

    # Also mine SUBUNIT and FUNCTION comments for additional interaction info
    # These don't give structured partners but confirm interaction context
    return interactions


def fetch_intact_interactions(uniprot_id: str) -> list[dict]:
    """
    Fetch interactions from IntAct REST API directly for richer data.
    """
    url = f"https://www.ebi.ac.uk/intact/ws/interaction/findInteractions/{uniprot_id}"
    params = {
        "format": "json",
        "page": 0,
        "pageSize": 25,
    }
    try:
        resp = requests.get(url, params=params, timeout=30)
        if resp.status_code in (404, 400):
            return []
        resp.raise_for_status()
        data = resp.json()
    except Exception as e:
        logger.warning(f"IntAct REST API failed for {uniprot_id}: {e}")
        return []

    interactions = []
    content = data if isinstance(data, list) else data.get("content", [])

    seen = set()
    for entry in content:
        # Find the partner (the interactant that is NOT our query protein)
        interactants = entry.get("interactants", [])
        partner = None
        for ia in interactants:
            acc = ia.get("uniprotAc", "") or ia.get("identifier", "")
            if acc and acc != uniprot_id and acc not in seen:
                partner = ia
                break

        if not partner:
            continue

        acc = partner.get("uniprotAc", "") or partner.get("identifier", "")
        name = partner.get("geneName", "") or partner.get("shortLabel", acc)
        mi_score = entry.get("intactMiscore", 0)
        seen.add(acc)

        interactions.append({
            "partner_string_id": acc,
            "partner_name": name,
            "combined_score": int(float(mi_score) * 1000),
            "experimental_score": int(float(mi_score) * 1000),
            "database_score": 0,
            "textmining_score": 0,
        })

    return interactions


def get_or_fetch_interactions(protein_id: int, db: Session) -> list[ProteinInteraction]:
    """
    Checks cache (90 days). If missing/stale, fetches from UniProt/IntAct,
    caches results, and returns them.
    """
    protein = db.query(Protein).filter(Protein.id == protein_id).first()
    if not protein:
        return []

    # Check cache
    existing = db.query(ProteinInteraction).filter(
        ProteinInteraction.protein_id == protein_id
    ).all()

    if existing:
        first = existing[0]
        if first.fetched_at:
            fetched_at = first.fetched_at
            if fetched_at.tzinfo is None:
                fetched_at = fetched_at.replace(tzinfo=timezone.utc)
            if (datetime.now(timezone.utc) - fetched_at) < timedelta(days=90):
                return existing
        # Stale — clear cache
        db.query(ProteinInteraction).filter(
            ProteinInteraction.protein_id == protein_id
        ).delete()
        db.commit()

    # Fetch from UniProt IntAct first
    partners = []
    try:
        partners = fetch_uniprot_interactions(protein.uniprot_id)
    except Exception as e:
        logger.warning(f"UniProt interaction fetch failed for {protein.uniprot_id}: {e}")

    # If UniProt has no structured interactions, try IntAct directly
    if not partners:
        try:
            partners = fetch_intact_interactions(protein.uniprot_id)
        except Exception as e:
            logger.warning(f"IntAct fetch failed for {protein.uniprot_id}: {e}")

    new_interactions = []

    if not partners:
        dummy = ProteinInteraction(
            protein_id=protein.id,
            partner_string_id="NO_DATA",
            partner_name="No curated interactions found",
            combined_score=0,
            experimental_score=0,
            database_score=0,
            textmining_score=0,
            status="completed",
        )
        new_interactions.append(dummy)
        db.add(dummy)
    else:
        for p in partners:
            ix = ProteinInteraction(
                protein_id=protein.id,
                partner_string_id=p["partner_string_id"],
                partner_name=p["partner_name"],
                combined_score=p.get("combined_score", 0),
                experimental_score=p.get("experimental_score", 0),
                database_score=p.get("database_score", 0),
                textmining_score=p.get("textmining_score", 0),
                status="cached",
            )
            new_interactions.append(ix)
            db.add(ix)

    if new_interactions:
        try:
            db.commit()
            for ix in new_interactions:
                db.refresh(ix)
        except Exception as e:
            logger.error(f"Failed to cache interactions for {protein.uniprot_id}: {e}")
            db.rollback()
            raise

    new_interactions.sort(key=lambda x: x.combined_score or 0, reverse=True)
    return new_interactions
