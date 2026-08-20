"""
Fast parallel ligand + interaction prediction for all 2078 proteins.
Uses ThreadPoolExecutor for concurrent API calls.
Sources:
  Ligands: RCSB PDB (co-crystal) + ChEMBL bioactivity
  Interactions: UniProt IntAct + function text mining
"""
from __future__ import annotations
import sys, os, time, logging, requests
from concurrent.futures import ThreadPoolExecutor, as_completed
sys.path.insert(0, os.path.dirname(os.path.dirname(os.path.abspath(__file__))))

from app.core.database import SessionLocal
from app.models.protein import Protein
from app.models.structure import Structure, StructureSource
from app.models.binding import ProteinLigand
from app.models.interaction import ProteinInteraction

LOG = "/home/mu/Desktop/ToxINsight/backend/predict_all.log"
logging.basicConfig(
    level=logging.INFO,
    format="%(asctime)s %(levelname)s %(message)s",
    handlers=[logging.StreamHandler(), logging.FileHandler(LOG)],
)
logger = logging.getLogger(__name__)

EXCLUDE = frozenset({
    "HOH","WAT","DOD","SO4","GOL","EDO","PEG","ACT","CL","NA","MG","ZN","CA","K",
    "PO4","MPD","DMS","BME","MES","EPE","TRS","FMT","IMD","IPA","PGE","1PE","P6G",
    "PE4","MLI","SIN","ACE","NH2","PCA","PG4","PGO","BOG","CD","CIT","NI","FE","CU",
    "MN","CO","SE","BR","IOD","YB","PT","AU","HG","PB","BA","SR","RB","LI","DIO",
    "DMF","ACN","AZI","NO3","SCN","TFA","TBR","EOH","CME","CSX","OCS","MSE","TPO",
    "SEP","PTR","HIC","MHO","TLA","NAG","FUC","MAN","GAL","BMA","ANS","ACY","MOH",
})

KNOWN_TARGETS = {
    "nicotinic acetylcholine receptor": ("nAChR", "P02708"),
    "acetylcholine receptor": ("nAChR", "P02708"),
    "neuronal nicotinic": ("nAChR (neuronal)", "P32297"),
    "kv1.1": ("Kv1.1", "Q09470"), "kcna1": ("Kv1.1", "Q09470"),
    "kv1.2": ("Kv1.2", "P16389"), "kcna2": ("Kv1.2", "P16389"),
    "kv1.3": ("Kv1.3", "P22001"),
    "kv4.2": ("Kv4.2", "Q9NZV8"), "kv4.3": ("Kv4.3", "Q9UK17"),
    "thrombin": ("Thrombin", "P00734"),
    "factor x": ("Factor X", "P00742"),
    "fibrinogen": ("Fibrinogen", "P02671"),
    "sodium channel": ("Nav channel", "P35498"), "nav1": ("Nav channel", "P35498"),
    "l-type calcium channel": ("L-type Ca2+ channel", "Q13936"),
    "matrix metalloproteinase": ("MMP", "P03956"),
    "integrin": ("Integrin", "P05106"),
    "serine protease": ("Serine protease", "P00740"),
    "bradykinin": ("Bradykinin receptor", "P46663"),
    "platelet glycoprotein": ("GPIb", "P07359"),
    "voltage-gated potassium": ("Kv channel", "Q09470"),
    "voltage-gated sodium": ("Nav channel", "P35498"),
    "phospholipase": ("PLA2", "P00498"),
    "adrenergic receptor": ("Adrenergic receptor", "P08588"),
    "muscarinic receptor": ("Muscarinic receptor", "P11229"),
}

SESSION = requests.Session()
SESSION.headers.update({"User-Agent": "ToxINsight/1.0 (venom-db-research)"})
_chem_cache = {}


def lookup_chemcomp(code):
    if code in _chem_cache:
        return _chem_cache[code]
    try:
        r = SESSION.get(f"https://data.rcsb.org/rest/v1/core/chemcomp/{code}", timeout=6)
        if r.status_code == 404:
            _chem_cache[code] = None
            return None
        d = r.json()
        cc = d.get("chem_comp", {})
        typ = cc.get("type", "").lower()
        if any(x in typ for x in ("peptide","nucleotide","rna","dna","saccharide")):
            _chem_cache[code] = None
            return None
        if typ == "polymer":
            _chem_cache[code] = None
            return None
        desc = d.get("rcsb_chem_comp_descriptor", {})
        res = {
            "name": cc.get("name", code),
            "smiles": desc.get("SMILES","") or desc.get("SMILES_stereo","") or "",
        }
        _chem_cache[code] = res
        return res
    except Exception:
        _chem_cache[code] = None
        return None


def fetch_pdb_chem_ids(pdb_id: str) -> set[str]:
    codes = set()
    try:
        r = SESSION.get(f"https://data.rcsb.org/rest/v1/core/entry/{pdb_id.lower()}", timeout=8)
        if r.status_code != 200:
            return codes
        d = r.json()
        ids = d.get("rcsb_entry_container_identifiers", {}).get("chem_comp_ids", []) or []
        for cid in ids:
            if cid and cid not in EXCLUDE and len(cid) <= 3:
                codes.add(cid)
    except Exception:
        pass
    return codes


def fetch_chembl(uniprot_id: str) -> list[dict]:
    out = []
    try:
        tr = SESSION.get(
            f"https://www.ebi.ac.uk/chembl/api/data/target.json"
            f"?target_components__accession={uniprot_id}&format=json",
            timeout=12
        )
        if tr.status_code != 200:
            return []
        targets = tr.json().get("targets", [])
        if not targets:
            return []
        tid = targets[0].get("target_chembl_id")
        if not tid:
            return []
        ar = SESSION.get(
            f"https://www.ebi.ac.uk/chembl/api/data/activity.json"
            f"?target_chembl_id={tid}&standard_type__in=IC50,Kd,Ki"
            f"&standard_value__isnull=false&limit=30&format=json",
            timeout=15
        )
        if ar.status_code != 200:
            return []
        seen = set()
        for act in ar.json().get("activities", []):
            mol_id = act.get("molecule_chembl_id")
            std_val = act.get("standard_value")
            if mol_id and std_val and mol_id not in seen:
                seen.add(mol_id)
                out.append({
                    "monomer_id": f"CHEMBL:{mol_id}",
                    "smiles": (act.get("canonical_smiles") or "")[:2000],
                    "affinity_type": act.get("standard_type","IC50"),
                    "affinity_value": float(std_val),
                    "affinity_unit": act.get("standard_units","nM") or "nM",
                })
    except Exception:
        pass
    return out


def fetch_uniprot_interactions(uniprot_id: str) -> list[dict]:
    out = []
    seen = set()
    try:
        r = SESSION.get(f"https://rest.uniprot.org/uniprotkb/{uniprot_id}.json", timeout=15)
        if r.status_code != 200:
            return []
        d = r.json()
    except Exception:
        return []

    for c in d.get("comments", []):
        if c.get("commentType") == "INTERACTION":
            for ix in c.get("interactions", []):
                partner = ix.get("interactantTwo", {})
                acc = partner.get("uniProtKBAccession", "")
                gene = partner.get("geneName", "") or acc
                n = ix.get("numberOfExperiments", 1)
                if acc and acc != uniprot_id and acc not in seen:
                    seen.add(acc)
                    out.append({"partner_string_id": acc, "partner_name": gene,
                                "combined_score": min(n*100,1000),
                                "experimental_score": min(n*100,1000),
                                "database_score": 1000, "textmining_score": 0})

    for c in d.get("comments", []):
        if c.get("commentType") not in ("FUNCTION","SUBUNIT","ACTIVITY REGULATION"):
            continue
        for t in c.get("texts", []):
            txt = t.get("value","").lower()
            for kw, (name, acc) in KNOWN_TARGETS.items():
                if kw in txt and acc not in seen:
                    seen.add(acc)
                    out.append({"partner_string_id": acc, "partner_name": name,
                                "combined_score": 500, "experimental_score": 0,
                                "database_score": 0, "textmining_score": 500})
    return out


def process_protein(args):
    """Process one protein — returns (uniprot_id, ligands_added, interactions_added)"""
    protein_id, uniprot_id, pdb_ids = args
    ligands = []
    interactions = []

    # ── Ligands ──────────────────────────────────────────────────────────────
    # 1. PDB co-crystal
    all_codes = set()
    for pdb_id in pdb_ids:
        all_codes.update(fetch_pdb_chem_ids(pdb_id))
        time.sleep(0.05)

    for code in sorted(all_codes):
        info = lookup_chemcomp(code)
        if info:
            ligands.append({"monomer_id": f"PDB:{code}",
                            "smiles": info.get("smiles","")[:2000],
                            "affinity_type": "co-crystal",
                            "affinity_value": 0.0, "affinity_unit": "observed"})

    # 2. ChEMBL
    chembl = fetch_chembl(uniprot_id)
    ligands.extend(chembl)

    # ── Interactions ─────────────────────────────────────────────────────────
    interactions = fetch_uniprot_interactions(uniprot_id)

    return protein_id, uniprot_id, ligands, interactions


def run():
    db = SessionLocal()
    try:
        # ── Wipe all existing data ────────────────────────────────────────────
        lig_del = db.query(ProteinLigand).delete()
        ix_del  = db.query(ProteinInteraction).delete()
        db.commit()
        logger.info(f"Cleared {lig_del} ligand rows and {ix_del} interaction rows — starting fresh")

        # ── Build work list ───────────────────────────────────────────────────
        proteins = db.query(Protein).order_by(Protein.id).all()
        # Get PDB IDs per protein
        structs = db.query(Structure).filter(
            Structure.source == StructureSource.EXPERIMENTAL,
            Structure.pdb_id.isnot(None),
        ).all()
        pdb_map: dict[int, list[str]] = {}
        for s in structs:
            pdb_map.setdefault(s.protein_id, []).append(s.pdb_id)

        work = [(p.id, p.uniprot_id, pdb_map.get(p.id, [])) for p in proteins]
        total = len(work)
        lig_with = 0
        ix_with  = 0
        done     = 0
        db.close()  # close before threading

        logger.info(f"Starting parallel prediction for {total} proteins (20 workers)...")

        with ThreadPoolExecutor(max_workers=20) as ex:
            futs = {ex.submit(process_protein, w): w for w in work}
            for fut in as_completed(futs):
                try:
                    protein_id, uniprot_id, ligands, interactions = fut.result()
                except Exception as e:
                    logger.error(f"Worker error: {e}")
                    continue

                # Write to DB (one connection per write batch)
                db2 = SessionLocal()
                try:
                    if ligands:
                        for ld in ligands:
                            db2.add(ProteinLigand(
                                protein_id=protein_id,
                                monomer_id=ld["monomer_id"],
                                smiles=ld["smiles"],
                                affinity_type=ld["affinity_type"],
                                affinity_value=ld["affinity_value"],
                                affinity_unit=ld["affinity_unit"],
                                status="cached",
                            ))
                        lig_with += 1
                    else:
                        db2.add(ProteinLigand(
                            protein_id=protein_id, monomer_id="NO_DATA",
                            smiles="", affinity_type="N/A",
                            affinity_value=0.0, affinity_unit="N/A",
                            status="completed",
                        ))

                    if interactions:
                        for ix in interactions:
                            db2.add(ProteinInteraction(
                                protein_id=protein_id,
                                partner_string_id=ix["partner_string_id"],
                                partner_name=ix["partner_name"],
                                combined_score=ix["combined_score"],
                                experimental_score=ix["experimental_score"],
                                database_score=ix["database_score"],
                                textmining_score=ix["textmining_score"],
                                status="cached",
                            ))
                        ix_with += 1
                    else:
                        db2.add(ProteinInteraction(
                            protein_id=protein_id,
                            partner_string_id="NO_DATA",
                            partner_name="No curated interactions found",
                            combined_score=0, experimental_score=0,
                            database_score=0, textmining_score=0,
                            status="completed",
                        ))

                    db2.commit()
                    done += 1
                    if done % 50 == 0 or ligands or interactions:
                        logger.info(
                            f"[{done}/{total}] {uniprot_id}: "
                            f"{len(ligands)} ligands, {len(interactions)} interactions"
                        )
                except Exception as e:
                    db2.rollback()
                    logger.error(f"DB write error for {uniprot_id}: {e}")
                finally:
                    db2.close()

        logger.info(
            f"\n=== PREDICTION COMPLETE ===\n"
            f"  Proteins: {total}\n"
            f"  With ligands: {lig_with}\n"
            f"  With interactions: {ix_with}\n"
            f"  No ligand data: {total - lig_with}\n"
            f"  No interaction data: {total - ix_with}"
        )
    except Exception as e:
        logger.error(f"Fatal error: {e}")
        raise
    finally:
        try:
            db.close()
        except:
            pass


if __name__ == "__main__":
    run()
