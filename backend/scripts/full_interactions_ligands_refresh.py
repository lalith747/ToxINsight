"""
Comprehensive script to:
1. Re-fetch ALL interactions from UniProt IntAct API directly (clear NO_DATA first)
2. Extract ligands from all experimental PDB structures (HETATM parsing)
3. Fetch ligands from ChEMBL for proteins with known bioactivity data

Run: python scripts/full_interactions_ligands_refresh.py --all
"""
from __future__ import annotations

import sys
import os
import time
import logging
import requests

sys.path.insert(0, os.path.dirname(os.path.dirname(os.path.abspath(__file__))))

from app.core.database import SessionLocal
from app.models.protein import Protein
from app.models.structure import Structure, StructureSource
from app.models.binding import ProteinLigand
from app.models.interaction import ProteinInteraction

logging.basicConfig(
    level=logging.INFO,
    format="%(asctime)s %(levelname)s %(message)s",
    handlers=[
        logging.StreamHandler(),
        logging.FileHandler("/tmp/toxinsight_refresh.log"),
    ]
)
logger = logging.getLogger(__name__)

EXCLUDE_RESIDUES = frozenset({
    "HOH", "WAT", "DOD", "SO4", "GOL", "EDO", "PEG", "ACT", "CL", "NA", "MG",
    "ZN", "CA", "K", "PO4", "MPD", "DMS", "BME", "MES", "EPE", "TRS", "FMT",
    "IMD", "IPA", "PGE", "1PE", "P6G", "PE4", "MLI", "SIN", "ACE", "NH2",
    "PCA", "PG4", "PGO", "BOG", "CD", "CIT", "CS", "F", "H", "NAG", "FUC",
    "MAN", "GAL", "BMA", "ANS", "NI", "FE", "CU", "MN", "CO", "SE", "BR",
    "IOD", "YB", "PT", "AU", "HG", "PB", "BA", "SR", "RB", "LI",
    "DIO", "DMF", "ACN", "MO3", "AZI", "NO3", "SCN", "TFA", "TBR", "EOH",
    "CME", "CSX", "OCS", "MSE", "TPO", "SEP", "PTR", "HIC", "MHO", "TLA",
})

KNOWN_TARGETS = {
    "nicotinic acetylcholine receptor": {"name": "nAChR", "uniprot": "P02708"},
    "muscular nicotinic acetylcholine receptor": {"name": "nAChR (muscular)", "uniprot": "P02708"},
    "neuronal nicotinic acetylcholine receptor": {"name": "nAChR (neuronal)", "uniprot": "P32297"},
    "acetylcholine receptor": {"name": "nAChR", "uniprot": "P02708"},
    "kcna1": {"name": "Kv1.1", "uniprot": "Q09470"},
    "kcna2": {"name": "Kv1.2", "uniprot": "P16389"},
    "kv1.1": {"name": "Kv1.1", "uniprot": "Q09470"},
    "kv1.2": {"name": "Kv1.2", "uniprot": "P16389"},
    "kv1.3": {"name": "Kv1.3", "uniprot": "P22001"},
    "kv4.2": {"name": "Kv4.2", "uniprot": "Q9NZV8"},
    "kv4.3": {"name": "Kv4.3", "uniprot": "Q9UK17"},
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
    "bradykinin": {"name": "Bradykinin receptor", "uniprot": "P46663"},
    "fibrinogen": {"name": "Fibrinogen", "uniprot": "P02671"},
    "platelet glycoprotein": {"name": "GPIb", "uniprot": "P07359"},
    "voltage-gated potassium": {"name": "Kv channel", "uniprot": "Q09470"},
    "voltage-gated sodium": {"name": "Nav channel", "uniprot": "P35498"},
    "phospholipase": {"name": "PLA2", "uniprot": "P00498"},
}

_chemcomp_cache: dict = {}


def lookup_chemcomp(code: str):
    if code in _chemcomp_cache:
        return _chemcomp_cache[code]
    try:
        resp = requests.get(f"https://data.rcsb.org/rest/v1/core/chemcomp/{code}", timeout=10)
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
        time.sleep(0.05)
        return result
    except Exception as e:
        _chemcomp_cache[code] = None
        return None


def extract_hetatm_codes(pdb_path: str) -> set:
    codes = set()
    try:
        with open(pdb_path, "r", errors="replace") as f:
            for line in f:
                if line.startswith("HETATM"):
                    code = line[17:20].strip()
                    if code and code not in EXCLUDE_RESIDUES and len(code) <= 3:
                        codes.add(code)
    except Exception:
        pass
    return codes


def fetch_chembl_ligands(uniprot_id: str) -> list:
    ligands = []
    try:
        target_url = f"https://www.ebi.ac.uk/chembl/api/data/target.json?target_components__accession={uniprot_id}"
        resp = requests.get(target_url, timeout=15)
        if resp.status_code != 200:
            return []
        targets = resp.json().get("targets", [])
        if not targets:
            return []
        target_id = targets[0].get("target_chembl_id")
        if not target_id:
            return []

        act_url = f"https://www.ebi.ac.uk/chembl/api/data/activity.json?target_chembl_id={target_id}&standard_type__in=IC50,Kd,Ki&standard_value__isnull=false&limit=25"
        resp2 = requests.get(act_url, timeout=15)
        if resp2.status_code != 200:
            return []
        activities = resp2.json().get("activities", [])

        for act in activities:
            mol_id = act.get("molecule_chembl_id")
            std_type = act.get("standard_type", "IC50")
            std_val = act.get("standard_value")
            std_unit = act.get("standard_units", "nM")
            smiles = act.get("canonical_smiles", "")
            if mol_id and std_val:
                ligands.append({
                    "monomer_id": f"CHEMBL:{mol_id}",
                    "smiles": smiles,
                    "affinity_type": std_type,
                    "affinity_value": float(std_val),
                    "affinity_unit": std_unit or "nM",
                })
        time.sleep(0.5)
    except Exception as e:
        logger.debug(f"ChEMBL failed for {uniprot_id}: {e}")
    return ligands


def fetch_uniprot_interactions(uniprot_id: str) -> list:
    url = f"https://rest.uniprot.org/uniprotkb/{uniprot_id}.json"
    try:
        resp = requests.get(url, timeout=20)
        if resp.status_code != 200:
            return []
        d = resp.json()
    except Exception as e:
        logger.warning(f"UniProt fetch failed for {uniprot_id}: {e}")
        return []

    interactions = []
    seen = set()

    for c in d.get("comments", []):
        if c.get("commentType") == "INTERACTION":
            for ix in c.get("interactions", []):
                partner = ix.get("interactantTwo", {})
                acc = partner.get("uniProtKBAccession", "")
                gene = partner.get("geneName", "")
                n_exp = ix.get("numberOfExperiments", 1)
                if acc and acc != uniprot_id and acc not in seen:
                    seen.add(acc)
                    interactions.append({
                        "partner_string_id": acc,
                        "partner_name": gene or acc,
                        "combined_score": min(n_exp * 100, 1000),
                        "experimental_score": min(n_exp * 100, 1000),
                        "database_score": 1000,
                        "textmining_score": 0,
                    })

    for c in d.get("comments", []):
        ct = c.get("commentType", "")
        if ct not in ("FUNCTION", "SUBUNIT", "ACTIVITY REGULATION"):
            continue
        for t in c.get("texts", []):
            text = t.get("value", "").lower()
            for keyword, target_info in KNOWN_TARGETS.items():
                if keyword in text and target_info["uniprot"] not in seen:
                    seen.add(target_info["uniprot"])
                    interactions.append({
                        "partner_string_id": target_info["uniprot"],
                        "partner_name": target_info["name"],
                        "combined_score": 500,
                        "experimental_score": 0,
                        "database_score": 0,
                        "textmining_score": 500,
                    })

    return interactions


def refresh_all_ligands():
    db = SessionLocal()
    try:
        deleted = db.query(ProteinLigand).filter(
            ProteinLigand.monomer_id == "NO_DATA"
        ).delete()
        db.commit()
        logger.info(f"Cleared {deleted} NO_DATA ligand stubs")

        proteins = db.query(Protein).order_by(Protein.id).all()
        total = len(proteins)
        with_data = 0
        no_data_count = 0

        for i, p in enumerate(proteins):
            added = 0

            structs = db.query(Structure).filter(
                Structure.protein_id == p.id,
                Structure.source == StructureSource.EXPERIMENTAL,
            ).all()

            if structs:
                all_codes = set()
                for s in structs:
                    if s.file_path and os.path.exists(s.file_path):
                        codes = extract_hetatm_codes(s.file_path)
                        all_codes.update(codes)

                for code in sorted(all_codes):
                    existing = db.query(ProteinLigand).filter(
                        ProteinLigand.protein_id == p.id,
                        ProteinLigand.monomer_id == f"PDB:{code}",
                    ).first()
                    if existing:
                        continue
                    info = lookup_chemcomp(code)
                    if not info:
                        continue
                    typ = info.get("type", "").lower()
                    if any(x in typ for x in ("peptide", "nucleotide", "rna linking", "dna linking")):
                        continue
                    if typ == "polymer":
                        continue
                    lig = ProteinLigand(
                        protein_id=p.id,
                        monomer_id=f"PDB:{code}",
                        smiles=info.get("smiles", "")[:2000],
                        affinity_type="co-crystal",
                        affinity_value=0.0,
                        affinity_unit="observed",
                        status="cached",
                    )
                    db.add(lig)
                    added += 1

            # ChEMBL — only if still no ligands
            current_count = db.query(ProteinLigand).filter(
                ProteinLigand.protein_id == p.id,
            ).count()

            if current_count + added == 0:
                chembl_ligs = fetch_chembl_ligands(p.uniprot_id)
                for lig_data in chembl_ligs:
                    existing = db.query(ProteinLigand).filter(
                        ProteinLigand.protein_id == p.id,
                        ProteinLigand.monomer_id == lig_data["monomer_id"],
                    ).first()
                    if not existing:
                        lig = ProteinLigand(
                            protein_id=p.id,
                            monomer_id=lig_data["monomer_id"],
                            smiles=lig_data.get("smiles", "")[:2000],
                            affinity_type=lig_data["affinity_type"],
                            affinity_value=lig_data["affinity_value"],
                            affinity_unit=lig_data["affinity_unit"],
                            status="cached",
                        )
                        db.add(lig)
                        added += 1

            if added > 0:
                db.commit()
                with_data += 1
                logger.info(f"[{i+1}/{total}] {p.uniprot_id}: +{added} ligands")
            else:
                final_count = db.query(ProteinLigand).filter(
                    ProteinLigand.protein_id == p.id,
                ).count()
                if final_count == 0:
                    no_data_count += 1
                    stub = ProteinLigand(
                        protein_id=p.id,
                        monomer_id="NO_DATA",
                        smiles="", affinity_type="N/A",
                        affinity_value=0.0, affinity_unit="N/A",
                        status="completed",
                    )
                    db.add(stub)
                    db.commit()

        logger.info(f"\n=== LIGANDS DONE === With data: {with_data} | No data: {no_data_count}")
    finally:
        db.close()


def refresh_all_interactions():
    db = SessionLocal()
    try:
        deleted = db.query(ProteinInteraction).filter(
            ProteinInteraction.partner_string_id == "NO_DATA"
        ).delete()
        db.commit()
        logger.info(f"Cleared {deleted} NO_DATA interaction stubs")

        proteins = db.query(Protein).order_by(Protein.id).all()
        total = len(proteins)
        with_data = 0
        no_data_count = 0

        for i, p in enumerate(proteins):
            existing = db.query(ProteinInteraction).filter(
                ProteinInteraction.protein_id == p.id,
                ProteinInteraction.partner_string_id != "NO_DATA",
            ).first()
            if existing:
                with_data += 1
                continue

            try:
                partners = fetch_uniprot_interactions(p.uniprot_id)

                if not partners:
                    no_data_count += 1
                    stub = ProteinInteraction(
                        protein_id=p.id,
                        partner_string_id="NO_DATA",
                        partner_name="No curated interactions found",
                        combined_score=0, experimental_score=0,
                        database_score=0, textmining_score=0,
                        status="completed",
                    )
                    db.add(stub)
                    db.commit()
                    continue

                added = 0
                for partner in partners:
                    existing_ix = db.query(ProteinInteraction).filter(
                        ProteinInteraction.protein_id == p.id,
                        ProteinInteraction.partner_string_id == partner["partner_string_id"],
                    ).first()
                    if not existing_ix:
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
                    names = [q["partner_name"] for q in partners[:3]]
                    logger.info(f"[{i+1}/{total}] {p.uniprot_id}: {added} ix -> {', '.join(names)}")

            except Exception as e:
                logger.error(f"[{i+1}/{total}] {p.uniprot_id} ERROR: {e}")
                db.rollback()

            time.sleep(0.3)

        logger.info(f"\n=== INTERACTIONS DONE === With data: {with_data} | No data: {no_data_count}")
    finally:
        db.close()


if __name__ == "__main__":
    import argparse
    parser = argparse.ArgumentParser()
    parser.add_argument("--interactions", action="store_true")
    parser.add_argument("--ligands", action="store_true")
    parser.add_argument("--all", action="store_true")
    args = parser.parse_args()

    if args.all or args.ligands:
        logger.info("=== Starting full ligand refresh (PDB co-crystal + ChEMBL) ===")
        refresh_all_ligands()

    if args.all or args.interactions:
        logger.info("=== Starting full interaction refresh (UniProt IntAct + text mining) ===")
        refresh_all_interactions()

    if not (args.all or args.interactions or args.ligands):
        print("Usage: python full_interactions_ligands_refresh.py --interactions | --ligands | --all")
