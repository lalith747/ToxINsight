"""
Final ligand prediction — thread-safe, synchronous per-protein, correct RCSB API.
"""
from __future__ import annotations
import sys, os, time, logging, requests
from concurrent.futures import ThreadPoolExecutor, as_completed
import threading
sys.path.insert(0, os.path.dirname(os.path.dirname(os.path.abspath(__file__))))

from app.core.database import SessionLocal
from app.models.protein import Protein
from app.models.structure import Structure, StructureSource
from app.models.binding import ProteinLigand

LOG = "/home/mu/Desktop/ToxINsight/backend/ligands_final.log"
logging.basicConfig(
    level=logging.INFO,
    format="%(asctime)s %(levelname)s %(message)s",
    handlers=[logging.StreamHandler(), logging.FileHandler(LOG)],
)
logger = logging.getLogger(__name__)

# Thread-local sessions (thread-safe)
_local = threading.local()

def get_session():
    if not hasattr(_local, 'session'):
        s = requests.Session()
        s.headers.update({"User-Agent": "ToxINsight/1.0"})
        _local.session = s
    return _local.session

EXCLUDE = frozenset({
    "HOH","WAT","DOD","SO4","GOL","EDO","PEG","ACT","CL","NA","MG","ZN","CA","K",
    "PO4","MPD","DMS","BME","MES","EPE","TRS","FMT","IMD","IPA","PGE","1PE","P6G",
    "PE4","MLI","SIN","ACE","NH2","PCA","PG4","PGO","BOG","CD","CIT","NI","FE","CU",
    "MN","CO","SE","BR","IOD","YB","PT","AU","HG","PB","BA","SR","RB","LI","DIO",
    "DMF","ACN","AZI","NO3","SCN","TFA","TBR","EOH","CME","CSX","OCS","MSE","TPO",
    "SEP","PTR","HIC","MHO","TLA","NAG","FUC","MAN","GAL","BMA","ANS","ACY","MOH",
    "PG5","P33","P4G","1PG","2PG","3PG","NHE","LMT","HED","DTT","TCE","TBU","SDS",
    "LDA","C8E","DDQ","LSP","BME","CPS","SB3","OLC","OLA","FLC","LPP","LMU","DPG",
    "PE5","PE8","7PE","P22","2OS","XPE",
})

_chem_cache = {}
_chem_lock = threading.Lock()

def lookup_chemcomp(code: str) -> dict | None:
    with _chem_lock:
        if code in _chem_cache:
            return _chem_cache[code]
    try:
        s = get_session()
        r = s.get(f"https://data.rcsb.org/rest/v1/core/chemcomp/{code}", timeout=8)
        if r.status_code == 404:
            with _chem_lock:
                _chem_cache[code] = None
            return None
        if r.status_code != 200:
            return None
        d = r.json()
        cc = d.get("chem_comp", {})
        typ = cc.get("type", "").lower()
        if any(x in typ for x in ("peptide","nucleotide","rna","dna","saccharide","polymer")):
            with _chem_lock:
                _chem_cache[code] = None
            return None
        desc = d.get("rcsb_chem_comp_descriptor", {})
        result = {
            "name": cc.get("name", code),
            "smiles": desc.get("SMILES","") or desc.get("SMILES_stereo","") or "",
        }
        with _chem_lock:
            _chem_cache[code] = result
        return result
    except Exception:
        return None


def fetch_ligands_for_pdb_ids(pdb_ids: list[str]) -> list[dict]:
    s = get_session()
    ligands = []
    seen = set()
    for pdb_id in pdb_ids:
        try:
            r = s.get(f"https://data.rcsb.org/rest/v1/core/entry/{pdb_id.lower()}", timeout=8)
            if r.status_code != 200:
                continue
            np_ids = r.json().get("rcsb_entry_container_identifiers", {}).get("non_polymer_entity_ids") or []
            for np_id in np_ids:
                try:
                    r2 = s.get(f"https://data.rcsb.org/rest/v1/core/nonpolymer_entity/{pdb_id.lower()}/{np_id}", timeout=8)
                    if r2.status_code != 200:
                        continue
                    comp_id = r2.json().get("pdbx_entity_nonpoly", {}).get("comp_id", "")
                    if not comp_id or comp_id in EXCLUDE or comp_id in seen:
                        continue
                    info = lookup_chemcomp(comp_id)
                    if info:
                        seen.add(comp_id)
                        ligands.append({
                            "monomer_id": f"PDB:{comp_id}",
                            "smiles": info["smiles"][:2000],
                            "affinity_type": "co-crystal",
                            "affinity_value": 0.0,
                            "affinity_unit": "observed",
                        })
                except Exception:
                    continue
        except Exception:
            continue
        time.sleep(0.1)
    return ligands


def process_protein(args):
    protein_id, uniprot_id, pdb_ids = args
    ligands = fetch_ligands_for_pdb_ids(pdb_ids) if pdb_ids else []
    return protein_id, uniprot_id, ligands


def run():
    db = SessionLocal()
    try:
        deleted = db.query(ProteinLigand).delete()
        db.commit()
        logger.info(f"Cleared {deleted} existing ligand rows")

        proteins = db.query(Protein).order_by(Protein.id).all()
        structs = db.query(Structure).filter(
            Structure.source == StructureSource.EXPERIMENTAL,
            Structure.pdb_id.isnot(None),
        ).all()
        pdb_map: dict[int, list[str]] = {}
        for s in structs:
            pdb_map.setdefault(s.protein_id, []).append(s.pdb_id)

        work = [(p.id, p.uniprot_id, pdb_map.get(p.id, [])) for p in proteins]
        total = len(work)
        db.close()

        logger.info(f"Processing {total} proteins ({len(pdb_map)} with PDB structures) using 10 workers...")

        with_lig = 0
        no_data_count = 0
        done = 0

        with ThreadPoolExecutor(max_workers=10) as ex:
            futs = {ex.submit(process_protein, w): w for w in work}
            for fut in as_completed(futs):
                try:
                    protein_id, uniprot_id, ligands = fut.result()
                except Exception as e:
                    logger.error(f"Worker error: {e}")
                    continue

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
                        db2.commit()
                        with_lig += 1
                        names = ", ".join(l["monomer_id"] for l in ligands)
                        logger.info(f"{uniprot_id}: +{len(ligands)} ligands [{names}]")
                    else:
                        db2.add(ProteinLigand(
                            protein_id=protein_id, monomer_id="NO_DATA",
                            smiles="", affinity_type="N/A",
                            affinity_value=0.0, affinity_unit="N/A",
                            status="completed",
                        ))
                        db2.commit()
                        no_data_count += 1

                    done += 1
                    if done % 100 == 0:
                        logger.info(f"Progress: {done}/{total} done, {with_lig} with ligands so far")
                except Exception as e:
                    db2.rollback()
                    logger.error(f"DB error for {uniprot_id}: {e}")
                finally:
                    db2.close()

        logger.info(
            f"\n=== LIGANDS COMPLETE ===\n"
            f"  Total proteins: {total}\n"
            f"  With ligands: {with_lig}\n"
            f"  No data: {no_data_count}"
        )
    except Exception as e:
        logger.error(f"Fatal: {e}")
        raise
    finally:
        try:
            db.close()
        except:
            pass

if __name__ == "__main__":
    run()
