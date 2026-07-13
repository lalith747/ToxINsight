"""
Batch re-fetch interactions (IntAct/UniProt) and ligands (BindingDB) for all proteins.
Run this after clearing stale NO_DATA rows.
"""
from __future__ import annotations

import sys
import os
import time
import logging

sys.path.insert(0, os.path.dirname(os.path.dirname(os.path.abspath(__file__))))

from app.core.database import SessionLocal
from app.models.protein import Protein
from app.models.interaction import ProteinInteraction
from app.models.binding import ProteinLigand
from app.services.string_service import get_or_fetch_interactions
from app.services.bindingdb_service import get_or_fetch_ligands

logging.basicConfig(level=logging.INFO, format="%(asctime)s %(levelname)s %(message)s")
logger = logging.getLogger(__name__)


def fetch_all_interactions():
    db = SessionLocal()
    try:
        proteins = db.query(Protein).order_by(Protein.id).all()
        total = len(proteins)
        has_data = 0
        no_data = 0
        errors = 0

        for i, p in enumerate(proteins):
            # Skip if already cached (real data or NO_DATA)
            existing = db.query(ProteinInteraction).filter(
                ProteinInteraction.protein_id == p.id
            ).first()
            if existing:
                if existing.partner_string_id == "NO_DATA":
                    no_data += 1
                else:
                    has_data += 1
                continue

            try:
                ixs = get_or_fetch_interactions(p.id, db)
                real = [x for x in ixs if x.partner_string_id != "NO_DATA"]
                if real:
                    has_data += 1
                    logger.info(f"[{i+1}/{total}] {p.uniprot_id}: {len(real)} interactions found")
                else:
                    no_data += 1
                    logger.info(f"[{i+1}/{total}] {p.uniprot_id}: no curated interactions")

            except Exception as e:
                logger.error(f"[{i+1}/{total}] {p.uniprot_id} ERROR: {e}")
                errors += 1

            # Rate limit: UniProt allows ~10 req/s, be conservative
            time.sleep(0.5)

        logger.info(
            f"\n=== INTERACTIONS DONE === "
            f"With data: {has_data} | No data: {no_data} | Errors: {errors}"
        )
    finally:
        db.close()


def fetch_all_ligands():
    db = SessionLocal()
    try:
        proteins = db.query(Protein).order_by(Protein.id).all()
        total = len(proteins)
        has_data = 0
        no_data = 0
        errors = 0

        for i, p in enumerate(proteins):
            # Skip if already cached
            existing = db.query(ProteinLigand).filter(
                ProteinLigand.protein_id == p.id
            ).first()
            if existing:
                if existing.monomer_id == "NO_DATA":
                    no_data += 1
                else:
                    has_data += 1
                continue

            try:
                ligs = get_or_fetch_ligands(p.id, db)
                real = [l for l in ligs if l.monomer_id != "NO_DATA"]
                if real:
                    has_data += 1
                    logger.info(f"[{i+1}/{total}] {p.uniprot_id}: {len(real)} ligands found")
                else:
                    no_data += 1
                    logger.info(f"[{i+1}/{total}] {p.uniprot_id}: no binding data")

            except Exception as e:
                logger.error(f"[{i+1}/{total}] {p.uniprot_id} ERROR: {e}")
                errors += 1

            # BindingDB rate limit: be gentle
            time.sleep(1.0)

        logger.info(
            f"\n=== LIGANDS DONE === "
            f"With data: {has_data} | No data: {no_data} | Errors: {errors}"
        )
    finally:
        db.close()


if __name__ == "__main__":
    import argparse
    parser = argparse.ArgumentParser()
    parser.add_argument("--interactions", action="store_true")
    parser.add_argument("--ligands", action="store_true")
    parser.add_argument("--all", action="store_true")
    args = parser.parse_args()

    if args.all or args.interactions:
        logger.info("Starting interaction fetch (UniProt IntAct)...")
        fetch_all_interactions()

    if args.all or args.ligands:
        logger.info("Starting ligand fetch (BindingDB)...")
        fetch_all_ligands()

    if not (args.all or args.interactions or args.ligands):
        print("Usage: python batch_interactions_ligands.py --interactions | --ligands | --all")
