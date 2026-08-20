"""
Full ligand prediction for all 2078 proteins:
1. PDB co-crystal ligands via RCSB API (for 194 proteins with experimental structures)  
2. ChEMBL bioactivity data (IC50/Ki/Kd) via EBI API (for all proteins)
3. NO_DATA stub for anything that genuinely has no data

Clears ALL existing ligand data first for a clean re-run.
"""
from __future__ import annotations
import sys, os, time, logging, requests, json
sys.path.insert(0, os.path.dirname(os.path.dirname(os.path.abspath(__file__))))

from app.core.database import SessionLocal
from app.models.protein import Protein
from app.models.structure import Structure, StructureSource
from app.models.binding import ProteinLigand

LOG_FILE = "/home/mu/Desktop/ToxINsight/backend/ligand_predict.log"
logging.basicConfig(
    level=logging.INFO,
    format="%(asctime)s %(levelname)s %(message)s",
    handlers=[logging.StreamHandler(), logging.FileHandler(LOG_FILE)],
)
logger = logging.getLogger(__name__)

# Crystallization artifacts - not real ligands
EXCLUDE = frozenset({
    "HOH","WAT","DOD","SO4","GOL","EDO","PEG","ACT","CL","NA","MG","ZN","CA","K",
    "PO4","MPD","DMS","BME","MES","EPE","TRS","FMT","IMD","IPA","PGE","1PE","P6G",
    "PE4","MLI","SIN","ACE","NH2","PCA","PG4","PGO","BOG","CD","CIT","NI","FE","CU",
    "MN","CO","SE","BR","IOD","YB","PT","AU","HG","PB","BA","SR","RB","LI","DIO",
    "DMF","ACN","MO3","AZI","NO3","SCN","TFA","TBR","EOH","CME","CSX","OCS","MSE",
    "TPO","SEP","PTR","HIC","MHO","TLA","NAG","FUC","MAN","GAL","BMA","ANS","2CV",
    "CIT","ACY","MOH","DIO","IOD","FMT","EDO","1PE","PEG","P6G",
})

_chem_cache = {}

def lookup_chemcomp(code):
    if code in _chem_cache:
        return _chem_cache[code]
    try:
        r = requests.get(f"https://data.rcsb.org/rest/v1/core/chemcomp/{code}", timeout=8)
        if r.status_code == 404:
            _chem_cache[code] = None
            return None
        r.raise_for_status()
        d = r.json()
        cc = d.get("chem_comp", {})
        desc = d.get("rcsb_chem_comp_descriptor", {})
        typ = cc.get("type", "").lower()
        # Skip non-small-molecules
        if any(x in typ for x in ("peptide","nucleotide","rna linking","dna linking")):
            _chem_cache[code] = None
            return None
        if typ == "polymer":
            _chem_cache[code] = None
            return None
        result = {
            "name": cc.get("name", code),
            "formula": cc.get("formula", ""),
            "type": typ,
            "smiles": desc.get("SMILES","") or desc.get("SMILES_stereo","") or "",
        }
        _chem_cache[code] = result
        time.sleep(0.05)
        return result
    except Exception:
        _chem_cache[code] = None
        return None


def fetch_pdb_ligands_via_api(pdb_ids: list[str]) -> set[str]:
    """Query RCSB graphql for ligand IDs given a list of PDB IDs."""
    codes = set()
    for pdb_id in pdb_ids:
        try:
            url = f"https://data.rcsb.org/rest/v1/core/entry/{pdb_id.lower()}"
            r = requests.get(url, timeout=10)
            if r.status_code != 200:
                continue
            d = r.json()
            # Check nonpolymer entities
            for ent in d.get("rcsb_entry_container_identifiers", {}).get("non_polymer_entity_ids", []) or []:
                pass
            # Better: get from struct_chem_comp_descriptor
            ent_url = f"https://data.rcsb.org/rest/v1/core/nonpolymer_entity/{pdb_id.lower()}/1"
            # Actually use the ligand_ids from the entry directly
            chem_ids = d.get("rcsb_entry_container_identifiers", {}).get("chem_comp_ids", []) or []
            for cid in chem_ids:
                if cid and cid not in EXCLUDE and len(cid) <= 3:
                    codes.add(cid)
            time.sleep(0.1)
        except Exception as e:
            logger.debug(f"RCSB {pdb_id} failed: {e}")
    return codes


def fetch_chembl_for_uniprot(uniprot_id: str) -> list[dict]:
    """Get bioactive compounds from ChEMBL for a UniProt accession."""
    results = []
    try:
        # Step 1: Get ChEMBL target ID
        tr = requests.get(
            f"https://www.ebi.ac.uk/chembl/api/data/target.json?target_components__accession={uniprot_id}&format=json",
            timeout=15
        )
        if tr.status_code != 200:
            return []
        targets = tr.json().get("targets", [])
        if not targets:
            return []
        target_chembl_id = targets[0].get("target_chembl_id")
        if not target_chembl_id:
            return []

        # Step 2: Get activities
        ar = requests.get(
            f"https://www.ebi.ac.uk/chembl/api/data/activity.json?target_chembl_id={target_chembl_id}"
            f"&standard_type__in=IC50,Kd,Ki&standard_value__isnull=false&limit=30&format=json",
            timeout=20
        )
        if ar.status_code != 200:
            return []
        activities = ar.json().get("activities", [])

        seen_mol = set()
        for act in activities:
            mol_id = act.get("molecule_chembl_id")
            std_val = act.get("standard_value")
            std_type = act.get("standard_type", "IC50")
            std_unit = act.get("standard_units", "nM")
            smiles = act.get("canonical_smiles", "") or ""
            if mol_id and std_val and mol_id not in seen_mol:
                seen_mol.add(mol_id)
                results.append({
                    "monomer_id": f"CHEMBL:{mol_id}",
                    "smiles": smiles[:2000],
                    "affinity_type": std_type,
                    "affinity_value": float(std_val),
                    "affinity_unit": std_unit or "nM",
                })
        time.sleep(0.4)
    except Exception as e:
        logger.debug(f"ChEMBL failed for {uniprot_id}: {e}")
    return results


def run():
    db = SessionLocal()
    try:
        # ── Step 0: Nuke ALL ligand data for clean slate ─────────────────────
        total_deleted = db.query(ProteinLigand).delete()
        db.commit()
        logger.info(f"Deleted all {total_deleted} existing ligand rows — starting clean")

        proteins = db.query(Protein).order_by(Protein.id).all()
        total = len(proteins)
        with_pdb = 0
        with_chembl = 0
        no_data_count = 0

        for i, p in enumerate(proteins):
            added = 0
            sources = []

            # ── Step 1: PDB co-crystal ligands ───────────────────────────────
            structs = db.query(Structure).filter(
                Structure.protein_id == p.id,
                Structure.source == StructureSource.EXPERIMENTAL,
                Structure.pdb_id.isnot(None),
            ).all()
            
            if structs:
                pdb_ids = list({s.pdb_id for s in structs if s.pdb_id})
                codes = fetch_pdb_ligands_via_api(pdb_ids)
                
                for code in sorted(codes):
                    info = lookup_chemcomp(code)
                    if not info:
                        continue
                    lig = ProteinLigand(
                        protein_id=p.id,
                        monomer_id=f"PDB:{code}",
                        smiles=info.get("smiles","")[:2000],
                        affinity_type="co-crystal",
                        affinity_value=0.0,
                        affinity_unit="observed",
                        status="cached",
                    )
                    db.add(lig)
                    added += 1
                
                if codes:
                    with_pdb += 1
                    sources.append(f"PDB:{len(codes)}")

            # ── Step 2: ChEMBL bioactivity ───────────────────────────────────
            chembl_ligs = fetch_chembl_for_uniprot(p.uniprot_id)
            for lig_data in chembl_ligs:
                lig = ProteinLigand(
                    protein_id=p.id,
                    monomer_id=lig_data["monomer_id"],
                    smiles=lig_data["smiles"],
                    affinity_type=lig_data["affinity_type"],
                    affinity_value=lig_data["affinity_value"],
                    affinity_unit=lig_data["affinity_unit"],
                    status="cached",
                )
                db.add(lig)
                added += 1
            
            if chembl_ligs:
                with_chembl += 1
                sources.append(f"ChEMBL:{len(chembl_ligs)}")

            # ── Step 3: Commit or insert NO_DATA ─────────────────────────────
            if added > 0:
                db.commit()
                logger.info(f"[{i+1}/{total}] {p.uniprot_id}: +{added} ligands ({', '.join(sources)})")
            else:
                no_data_count += 1
                db.add(ProteinLigand(
                    protein_id=p.id,
                    monomer_id="NO_DATA",
                    smiles="", affinity_type="N/A",
                    affinity_value=0.0, affinity_unit="N/A",
                    status="completed",
                ))
                db.commit()
                if i % 50 == 0:
                    logger.info(f"[{i+1}/{total}] {p.uniprot_id}: no ligand data found")

        logger.info(
            f"\n=== LIGANDS COMPLETE ===\n"
            f"  Total proteins: {total}\n"
            f"  With PDB ligands: {with_pdb}\n"
            f"  With ChEMBL data: {with_chembl}\n"
            f"  No data: {no_data_count}"
        )
    finally:
        db.close()


if __name__ == "__main__":
    run()
