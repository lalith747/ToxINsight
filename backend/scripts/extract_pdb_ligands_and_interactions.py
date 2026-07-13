"""
Extract ligands from PDB co-crystal structures and mine UniProt function text
for binding affinity data. These are the richest sources for venom proteins.

Run: python scripts/extract_pdb_ligands_and_interactions.py --all
"""
from __future__ import annotations

import sys
import os
import re
import time
import logging
import requests

sys.path.insert(0, os.path.dirname(os.path.dirname(os.path.abspath(__file__))))

from app.core.database import SessionLocal
from app.models.protein import Protein
from app.models.structure import Structure
from app.models.binding import ProteinLigand
from app.models.interaction import ProteinInteraction

logging.basicConfig(level=logging.INFO, format="%(asctime)s %(levelname)s %(message)s")
logger = logging.getLogger(__name__)

# Crystallization artifacts to skip
EXCLUDE_RESIDUES = frozenset({
    "HOH", "WAT", "DOD", "SO4", "GOL", "EDO", "PEG", "ACT", "CL", "NA", "MG",
    "ZN", "CA", "K", "PO4", "MPD", "DMS", "BME", "MES", "EPE", "TRS", "FMT",
    "IMD", "IPA", "PGE", "1PE", "P6G", "PE4", "MLI", "SIN", "ACE", "NH2",
    "PCA", "PG4", "PGO", "BOG", "CD", "CIT", "CS", "F", "H", "NAG", "FUC",
    "MAN", "GAL", "BMA", "ANS", "NI", "FE", "CU", "MN", "CO", "SE", "BR",
    "IOD", "YB", "PT", "AU", "HG", "PB", "BA", "SR", "RB", "CS", "LI",
    "DIO", "DMF", "ACN", "MO3", "AZI", "NO3", "SCN", "TFA", "TBR", "EOH",
    "CME", "CSX", "OCS", "MSE", "TPO", "SEP", "PTR", "HIC", "MHO",
})

RCSB_CHEMCOMP = "https://data.rcsb.org/rest/v1/core/chemcomp"

_chemcomp_cache: dict[str, dict | None] = {}


def lookup_chemcomp(code: str) -> dict | None:
    """Fetch compound info from RCSB. Returns name, formula, SMILES."""
    if code in _chemcomp_cache:
        return _chemcomp_cache[code]
    try:
        resp = requests.get(f"{RCSB_CHEMCOMP}/{code}", timeout=10)
        if resp.status_code == 404:
            _chemcomp_cache[code] = None
            return None
        resp.raise_for_status()
        d = resp.json()
        cc = d.get("chem_comp", {})
        desc = d.get("rcsb_chem_comp_descriptor", {})
        result = {
            "name": cc.get("name", code),
            "formula": cc.get("formula", ""),
            "type": cc.get("type", ""),
            "smiles": desc.get("SMILES", "") or desc.get("SMILES_stereo", "") or "",
        }
        _chemcomp_cache[code] = result
        time.sleep(0.1)  # gentle rate limit
        return result
    except Exception as e:
        logger.warning(f"  RCSB lookup failed for {code}: {e}")
        _chemcomp_cache[code] = None
        return None


def extract_hetatm_codes(pdb_path: str) -> set[str]:
    """Extract unique HETATM residue codes from a PDB file."""
    codes = set()
    try:
        with open(pdb_path, "r", errors="replace") as f:
            for line in f:
                if line.startswith("HETATM"):
                    code = line[17:20].strip()
                    if code and code not in EXCLUDE_RESIDUES and len(code) <= 3:
                        codes.add(code)
    except Exception as e:
        logger.warning(f"  Could not parse {pdb_path}: {e}")
    return codes


def extract_all_pdb_ligands():
    """Scan all experimental PDB files and extract co-crystallized ligands."""
    db = SessionLocal()
    try:
        from app.models.structure import StructureSource
        structs = db.query(Structure).filter(
            Structure.source == StructureSource.EXPERIMENTAL,
            Structure.file_path.isnot(None),
        ).all()

        logger.info(f"Scanning {len(structs)} experimental structures...")

        # Group by protein_id
        protein_structs: dict[int, list[str]] = {}
        for s in structs:
            if s.file_path and s.file_path.endswith(".pdb") and os.path.exists(s.file_path):
                protein_structs.setdefault(s.protein_id, []).append(s.file_path)

        # Collect all unique ligand codes across all files for a protein
        total_added = 0
        proteins_with_data = 0

        for pid, file_paths in protein_structs.items():
            protein = db.query(Protein).filter(Protein.id == pid).first()
            label = protein.uniprot_id if protein else f"protein_{pid}"

            # Gather all unique ligand codes for this protein
            all_codes: set[str] = set()
            for fp in file_paths:
                codes = extract_hetatm_codes(fp)
                all_codes.update(codes)

            if not all_codes:
                continue

            added = 0
            for code in sorted(all_codes):
                # Check already exists
                existing = db.query(ProteinLigand).filter(
                    ProteinLigand.protein_id == pid,
                    ProteinLigand.monomer_id == f"PDB:{code}",
                ).first()
                if existing:
                    continue

                info = lookup_chemcomp(code)
                if not info:
                    continue

                # Skip true polymer types (not small molecules)
                typ = info.get("type", "").lower()
                if any(x in typ for x in ("peptide", "nucleotide", "saccharide", "rna linking", "dna linking")):
                    continue
                # Also skip if it literally IS "polymer" (but NOT "non-polymer" which is a small molecule)
                if typ == "polymer":
                    continue

                lig = ProteinLigand(
                    protein_id=pid,
                    monomer_id=f"PDB:{code}",
                    smiles=info.get("smiles", "")[:2000],
                    affinity_type="co-crystal",
                    affinity_value=0.0,  # No numeric affinity from crystal
                    affinity_unit="observed",
                    status="cached",
                )
                db.add(lig)
                added += 1

            if added > 0:
                db.commit()
                total_added += added
                proteins_with_data += 1
                logger.info(f"  {label}: +{added} PDB ligands ({', '.join(sorted(all_codes))})")

        logger.info(f"\n=== PDB LIGANDS DONE === {total_added} ligands added across {proteins_with_data} proteins")
    finally:
        db.close()


# ─── UniProt Function Text → Interactions ─────────────────────────────────────

# Patterns that indicate a target interaction with IC50/Kd/Ki values
INTERACTION_PATTERNS = [
    # "blocks X (IC50 = Y nM)" → extract target name + affinity
    r"(?:blocks?|inhibits?|binds?\s+to|targets?|antagonizes?)\s+([\w\s\-/\(\)]+?)\s*(?:receptor|channel|enzyme|protease)?\s*(?:\((?:IC[₅50]+|Kd|Ki|K[Dd])[\s=≈<>~]+[\d.]+\s*nM\))?",
    r"([\w\-]+/[\w\d]+(?:,\s*[\w\-]+/[\w\d]+)+)\s*\(",  # "Kv1.1/KCNA1, Kv1.2/KCNA2" pattern
]

# Known receptor/channel/enzyme mappings: text → UniProt-style partner
KNOWN_TARGETS = {
    "nicotinic acetylcholine receptor": {"name": "nAChR", "uniprot": "P02708"},
    "muscular nicotinic acetylcholine receptor": {"name": "nAChR (muscular)", "uniprot": "P02708"},
    "neuronal nicotinic acetylcholine receptor": {"name": "nAChR (neuronal)", "uniprot": "P32297"},
    "acetylcholine receptor": {"name": "nAChR", "uniprot": "P02708"},
    "kcna1": {"name": "Kv1.1", "uniprot": "Q09470"},
    "kcna2": {"name": "Kv1.2", "uniprot": "P16389"},
    "kcna6": {"name": "Kv1.6", "uniprot": "P17658"},
    "kv1.1": {"name": "Kv1.1", "uniprot": "Q09470"},
    "kv1.2": {"name": "Kv1.2", "uniprot": "P16389"},
    "kv1.3": {"name": "Kv1.3", "uniprot": "P22001"},
    "kv1.6": {"name": "Kv1.6", "uniprot": "P17658"},
    "kv4.2": {"name": "Kv4.2", "uniprot": "Q9NZV8"},
    "kv4.3": {"name": "Kv4.3", "uniprot": "Q9UK17"},
    "phospholipase": {"name": "PLA2", "uniprot": "P00498"},
    "serine protease": {"name": "Serine protease", "uniprot": "P00740"},
    "thrombin": {"name": "Thrombin", "uniprot": "P00734"},
    "factor x": {"name": "Factor X", "uniprot": "P00742"},
    "sodium channel": {"name": "Nav channel", "uniprot": "P35498"},
    "nav1": {"name": "Nav channel", "uniprot": "P35498"},
    "l-type calcium channel": {"name": "L-type Ca2+ channel", "uniprot": "Q13936"},
    "matrix metalloproteinase": {"name": "MMP", "uniprot": "P03956"},
    "adrenergic receptor": {"name": "Adrenergic receptor", "uniprot": "P08588"},
    "muscarinic receptor": {"name": "Muscarinic receptor", "uniprot": "P11229"},
    "integrin": {"name": "Integrin", "uniprot": "P05106"},
}


def mine_uniprot_interactions(uniprot_id: str) -> list[dict]:
    """
    Fetch UniProt JSON and mine FUNCTION/SUBUNIT text for interaction targets.
    Returns list of interaction dicts.
    """
    url = f"https://rest.uniprot.org/uniprotkb/{uniprot_id}.json"
    try:
        resp = requests.get(url, timeout=20)
        if resp.status_code == 404:
            return []
        resp.raise_for_status()
        d = resp.json()
    except Exception as e:
        logger.warning(f"UniProt fetch failed for {uniprot_id}: {e}")
        return []

    interactions = []
    seen_targets = set()

    # 1. Structured INTERACTION section (IntAct)
    for c in d.get("comments", []):
        if c.get("commentType") == "INTERACTION":
            for ix in c.get("interactions", []):
                partner = ix.get("interactantTwo", {})
                acc = partner.get("uniProtKBAccession", "")
                gene = partner.get("geneName", "")
                n_exp = ix.get("numberOfExperiments", 1)
                if acc and acc != uniprot_id and acc not in seen_targets:
                    seen_targets.add(acc)
                    interactions.append({
                        "partner_string_id": acc,
                        "partner_name": gene or acc,
                        "combined_score": min(n_exp * 100, 1000),
                        "experimental_score": min(n_exp * 100, 1000),
                        "database_score": 1000,
                        "textmining_score": 0,
                        "source": "IntAct",
                    })

    # 2. Mine FUNCTION/SUBUNIT text for known targets
    for c in d.get("comments", []):
        ct = c.get("commentType", "")
        if ct not in ("FUNCTION", "SUBUNIT", "ACTIVITY REGULATION"):
            continue
        for t in c.get("texts", []):
            text = t.get("value", "").lower()
            for keyword, target_info in KNOWN_TARGETS.items():
                if keyword in text and target_info["uniprot"] not in seen_targets:
                    seen_targets.add(target_info["uniprot"])
                    # Try to extract IC50/Ki value
                    score = 500  # Default medium confidence for text-mined
                    interactions.append({
                        "partner_string_id": target_info["uniprot"],
                        "partner_name": target_info["name"],
                        "combined_score": score,
                        "experimental_score": 0,
                        "database_score": 0,
                        "textmining_score": score,
                        "source": "UniProt-text",
                    })

    return interactions


def mine_all_interactions():
    """Mine UniProt function text for all proteins and upsert interactions."""
    db = SessionLocal()
    try:
        proteins = db.query(Protein).order_by(Protein.id).all()
        total = len(proteins)
        updated = 0
        with_data = 0

        for i, p in enumerate(proteins):
            try:
                partners = mine_uniprot_interactions(p.uniprot_id)

                if not partners:
                    # Only insert NO_DATA if nothing at all exists
                    existing = db.query(ProteinInteraction).filter(
                        ProteinInteraction.protein_id == p.id
                    ).first()
                    if not existing:
                        dummy = ProteinInteraction(
                            protein_id=p.id,
                            partner_string_id="NO_DATA",
                            partner_name="No curated interactions found",
                            combined_score=0,
                            experimental_score=0,
                            database_score=0,
                            textmining_score=0,
                            status="completed",
                        )
                        db.add(dummy)
                        db.commit()
                    continue

                # Clear existing NO_DATA stubs, keep real data
                db.query(ProteinInteraction).filter(
                    ProteinInteraction.protein_id == p.id,
                    ProteinInteraction.partner_string_id == "NO_DATA",
                ).delete()

                # Add new interactions (skip dupes)
                added = 0
                for partner in partners:
                    existing = db.query(ProteinInteraction).filter(
                        ProteinInteraction.protein_id == p.id,
                        ProteinInteraction.partner_string_id == partner["partner_string_id"],
                    ).first()
                    if not existing:
                        ix = ProteinInteraction(
                            protein_id=p.id,
                            partner_string_id=partner["partner_string_id"],
                            partner_name=partner["partner_name"],
                            combined_score=partner["combined_score"],
                            experimental_score=partner["experimental_score"],
                            database_score=partner["database_score"],
                            textmining_score=partner["textmining_score"],
                            status="cached",
                        )
                        db.add(ix)
                        added += 1

                if added > 0:
                    db.commit()
                    with_data += 1
                    updated += added
                    names = [p["partner_name"] for p in partners]
                    logger.info(f"[{i+1}/{total}] {p.uniprot_id}: {added} interactions → {', '.join(names[:3])}")
                else:
                    logger.info(f"[{i+1}/{total}] {p.uniprot_id}: no new interactions")

            except Exception as e:
                logger.error(f"[{i+1}/{total}] {p.uniprot_id} ERROR: {e}")
                db.rollback()

            time.sleep(0.3)  # gentle UniProt rate limit

        logger.info(
            f"\n=== INTERACTIONS DONE === "
            f"Proteins with data: {with_data} | Total interactions added: {updated}"
        )
    finally:
        db.close()


if __name__ == "__main__":
    import argparse
    parser = argparse.ArgumentParser()
    parser.add_argument("--pdb-ligands", action="store_true", help="Extract ligands from PDB structures")
    parser.add_argument("--interactions", action="store_true", help="Mine UniProt text for interactions")
    parser.add_argument("--all", action="store_true", help="Run everything")
    args = parser.parse_args()

    if args.all or args.pdb_ligands:
        logger.info("Extracting PDB co-crystal ligands...")
        extract_all_pdb_ligands()

    if args.all or args.interactions:
        logger.info("Mining UniProt function text for interactions...")
        mine_all_interactions()

    if not (args.all or args.pdb_ligands or args.interactions):
        print("Usage: python extract_pdb_ligands_and_interactions.py --pdb-ligands | --interactions | --all")
