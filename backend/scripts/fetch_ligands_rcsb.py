"""
Fetch real ligands for all proteins that have experimental PDB structures.
Uses the correct RCSB nonpolymer_entity API endpoint.
For proteins without PDB structures, inserts NO_DATA.
"""
from __future__ import annotations
import sys, os, time, logging, requests
from concurrent.futures import ThreadPoolExecutor, as_completed
sys.path.insert(0, os.path.dirname(os.path.dirname(os.path.abspath(__file__))))

from app.core.database import SessionLocal
from app.models.protein import Protein
from app.models.structure import Structure, StructureSource
from app.models.binding import ProteinLigand

LOG = "/home/mu/Desktop/ToxINsight/backend/ligands_rcsb.log"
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
    "PG4","PG6","PG5","P33","P4G","1PG","2PG","3PG","DGT","NHE","LMT","OLC","OLA",
    "CPS","SB3","LDA","C8E","BOG","DDQ","SDS","LSP","HED","DTT","TCE","TBU","AMP",
})

_chem_cache = {}

def rcsb_get(url):
    try:
        r = requests.get(url, timeout=8)
        if r.status_code == 200:
            return r.json()
    except Exception:
        pass
    return None


def lookup_chemcomp(code):
    if code in _chem_cache:
        return _chem_cache[code]
    d = rcsb_get(f"https://data.rcsb.org/rest/v1/core/chemcomp/{code}")
    if not d:
        _chem_cache[code] = None
        return None
    cc = d.get("chem_comp", {})
    typ = cc.get("type", "").lower()
    if any(x in typ for x in ("peptide","nucleotide","rna","dna","saccharide","polymer")):
        _chem_cache[code] = None
        return None
    desc = d.get("rcsb_chem_comp_descriptor", {})
    result = {
        "name": cc.get("name", code),
        "smiles": desc.get("SMILES","") or desc.get("SMILES_stereo","") or "",
        "type": typ,
    }
    _chem_cache[code] = result
    time.sleep(0.03)
    return result


def fetch_pdb_ligands(pdb_ids: list[str]) -> list[dict]:
    """Fetch real non-polymer ligands from RCSB for a list of PDB IDs."""
    ligands = []
    seen_codes = set()
    for pdb_id in pdb_ids:
        entry = rcsb_get(f"https://data.rcsb.org/rest/v1/core/entry/{pdb_id.lower()}")
        if not entry:
            continue
        np_ids = entry.get("rcsb_entry_container_identifiers", {}).get("non_polymer_entity_ids") or []
        for np_id in np_ids:
            ent = rcsb_get(f"https://data.rcsb.org/rest/v1/core/nonpolymer_entity/{pdb_id.lower()}/{np_id}")
            if not ent:
                continue
            comp_id = ent.get("pdbx_entity_nonpoly", {}).get("comp_id", "")
            if not comp_id or comp_id in EXCLUDE or comp_id in seen_codes:
                continue
            info = lookup_chemcomp(comp_id)
            if not info:
                continue
            seen_codes.add(comp_id)
            ligands.append({
                "monomer_id": f"PDB:{comp_id}",
                "smiles": info["smiles"][:2000],
                "affinity_type": "co-crystal",
                "affinity_value": 0.0,
                "affinity_unit": "observed",
            })
        time.sleep(0.05)
    return ligands


def process_protein(args):
    protein_id, uniprot_id, pdb_ids = args
    if pdb_ids:
        ligands = fetch_pdb_ligands(pdb_ids)
    else:
        ligands = []
    return protein_id, uniprot_id, ligands


def run():
    db = SessionLocal()
    try:
        # Wipe existing ligand data
        deleted = db.query(ProteinLigand).delete()
        db.commit()
        logger.info(f"Cleared {deleted} existing ligand rows")

        proteins = db.query(Protein).order_by(Protein.id).all()

        # Build PDB ID map
        structs = db.query(Structure).filter(
            Structure.source == StructureSource.EXPERIMENTAL,
            Structure.pdb_id.isnot(None),
        ).all()
        pdb_map: dict[int, list[str]] = {}
        for s in structs:
            pdb_map.setdefault(s.protein_id, []).append(s.pdb_id)

        work = [(p.id, p.uniprot_id, pdb_map.get(p.id, [])) for p in proteins]
        total = len(work)
        with_lig = 0
        no_data = 0
        db.close()

        logger.info(f"Processing {total} proteins ({len(pdb_map)} have PDB structures)...")

        with ThreadPoolExecutor(max_workers=15) as ex:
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
                        logger.info(f"{uniprot_id}: +{len(ligands)} ligands ({', '.join(l['monomer_id'] for l in ligands)})")
                    else:
                        db2.add(ProteinLigand(
                            protein_id=protein_id,
                            monomer_id="NO_DATA",
                            smiles="", affinity_type="N/A",
                            affinity_value=0.0, affinity_unit="N/A",
                            status="completed",
                        ))
                        db2.commit()
                        no_data += 1
                except Exception as e:
                    db2.rollback()
                    logger.error(f"DB error for {uniprot_id}: {e}")
                finally:
                    db2.close()

        logger.info(
            f"\n=== LIGANDS COMPLETE ===\n"
            f"  With ligands: {with_lig}\n"
            f"  No data: {no_data}"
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
