"""
Ingest locally downloaded AlphaFold CIF files.

Expected filenames:
    UniProtID.cif

Example:
    P0DM38.cif
    Q805F7.cif

For each CIF:
    1. Extract UniProt accession from filename.
    2. Find the Protein in DB.
    3. If missing, fetch full UniProt metadata and create it.
    4. Create an AlphaFold Structure record.
    5. Reuse existing structure records when present.
"""

from pathlib import Path
import sys
import time
import requests

# Make project root importable
BASE_DIR = Path(__file__).resolve().parent.parent
sys.path.insert(0, str(BASE_DIR))

from app.core.database import SessionLocal
from app.models.protein import Protein
from app.models.structure import Structure, StructureSource
from app.models.species import Species
from app.models.family import Family

# Reuse the existing UniProt extraction helpers
from scripts.ingest_proteins_from_uniprot import (
    fetch_uniprot_entry,
    _extract_protein_name,
    _extract_organism,
    _extract_sequence,
    _extract_reviewed,
    _extract_similarity_text,
    _extract_function,
    _extract_signal_peptide,
    _extract_domains,
    _extract_keywords,
    _extract_disease,
    _get_or_create_species,
    _get_or_create_family,
    _get_or_create_subgroup,
    _get_or_create_reference,
    fetch_uniprot_entry,
    _extract_go_terms,
    _extract_references,
)
from scripts.utils import classify_venom_family


SOURCE_DIR = (
    BASE_DIR
    / "data"
    / "structures"
    / "alphafold"
)


def create_protein_from_uniprot(db, accession, data):
    """Create a complete Protein from a UniProt JSON response."""

    name = _extract_protein_name(data)
    if isinstance(name, list):
        name = name[0] if name else accession
    organism = _extract_organism(data)
    sequence, length = _extract_sequence(data)
    reviewed = _extract_reviewed(data)
    similarity = _extract_similarity_text(data)
    keywords = _extract_keywords(data)

    kws_str = keywords or ""
    family_name, family_code, subgroup_name = classify_venom_family(
        f"{name} {similarity} {kws_str}"
    )

    species = _get_or_create_species(db, organism)
    family = _get_or_create_family(db, family_name, family_code)

    subgroup_id = None
    if subgroup_name:
        subgroup = _get_or_create_subgroup(db, family.id, subgroup_name)
        subgroup_id = subgroup.id

    protein = Protein(
        uniprot_id=accession,
        name=name,
        reviewed=reviewed,
        species_id=species.id,
        family_id=family.id,
        subgroup_id=subgroup_id,
        sequence=sequence,
        length=length,
        signal_peptide=_extract_signal_peptide(data),
        domains=_extract_domains(data),
        function=_extract_function(data),
        disease_association=_extract_disease(data),
        keywords=keywords,
    )

    db.add(protein)
    db.flush()

    return protein


def fetch_uniprot(accession):
    """Fetch UniProt JSON directly."""

    url = f"https://rest.uniprot.org/uniprotkb/{accession}.json"

    response = requests.get(
        url,
        timeout=30,
        headers={
            "Accept": "application/json",
            "User-Agent": "ToxINsight/1.0",
        },
    )

    if response.status_code == 404:
        return None

    response.raise_for_status()
    return response.json()


def main():
    if not SOURCE_DIR.exists():
        print(f"[error] Directory does not exist: {SOURCE_DIR}")
        return 1

    files = sorted(SOURCE_DIR.glob("*.cif"))

    print("=" * 70)
    print("  ToxINsight — Local AlphaFold Ingestion")
    print("=" * 70)
    print(f"Source directory : {SOURCE_DIR}")
    print(f"CIF files        : {len(files)}")

    db = SessionLocal()

    try:
        existing_proteins = {
            accession: protein
            for accession, protein in (
                db.query(Protein.uniprot_id, Protein).all()
            )
        }

        existing_structures = {
            protein_id
            for (protein_id,) in (
                db.query(Structure.protein_id)
                .filter(Structure.source == StructureSource.ALPHAFOLD)
                .all()
            )
        }

        print(f"Proteins in DB    : {len(existing_proteins)}")
        print(f"AlphaFold entries: {len(existing_structures)}")
        print("=" * 70)
        print()

        created_proteins = 0
        existing_proteins_count = 0
        created_structures = 0
        skipped_structures = 0
        not_found = 0
        errors = 0

        for i, cif_path in enumerate(files, 1):

            accession = cif_path.stem.strip().upper()

            try:
                protein = existing_proteins.get(accession)

                # ---------------------------------------------------------
                # Protein
                # ---------------------------------------------------------
                if protein is None:

                    print(
                        f"[{i}/{len(files)}] {accession} "
                        f"→ fetching UniProt..."
                    )

                    data = fetch_uniprot(accession)

                    if data is None:
                        print(
                            f"    [skip] UniProt entry not found"
                        )
                        not_found += 1
                        continue

                    protein = create_protein_from_uniprot(
                        db,
                        accession,
                        data,
                    )

                    existing_proteins[accession] = protein
                    created_proteins += 1

                    # Small delay to avoid hammering UniProt
                    time.sleep(0.1)

                else:
                    existing_proteins_count += 1

                # ---------------------------------------------------------
                # Structure
                # ---------------------------------------------------------
                structure_exists = (
                    db.query(Structure)
                    .filter(
                        Structure.protein_id == protein.id,
                        Structure.source == StructureSource.ALPHAFOLD,
                    )
                    .first()
                )

                if structure_exists:
                    skipped_structures += 1

                    if i % 100 == 0:
                        db.commit()

                    continue

                structure = Structure(
                    protein_id=protein.id,
                    source=StructureSource.ALPHAFOLD,
                    pdb_id=None,
                    method="AlphaFold prediction",
                    resolution=None,
                    chains=None,
                    ligands=None,
                    plddt=None,
                    ptm=None,
                    iptm=None,
                    file_path=str(
                        cif_path.relative_to(BASE_DIR)
                    ),
                )

                db.add(structure)
                created_structures += 1

                # Commit every 25 structures
                if i % 25 == 0:
                    db.commit()

                if i % 50 == 0:
                    print(
                        f"    Progress: {i}/{len(files)} | "
                        f"proteins created={created_proteins} | "
                        f"structures created={created_structures}"
                    )

            except Exception as exc:
                db.rollback()

                # Re-fetch existing objects after rollback
                existing_proteins = {
                    accession: protein
                    for accession, protein in (
                        db.query(
                            Protein.uniprot_id,
                            Protein
                        ).all()
                    )
                }

                print(
                    f"    [ERROR] {accession}: {exc}"
                )

                errors += 1

        db.commit()

        print()
        print("=" * 70)
        print("  INGESTION COMPLETE")
        print("=" * 70)
        print(f"Input CIF files        : {len(files)}")
        print(f"Existing proteins      : {existing_proteins_count}")
        print(f"New proteins created   : {created_proteins}")
        print(f"New structures created : {created_structures}")
        print(f"Existing structures    : {skipped_structures}")
        print(f"UniProt not found      : {not_found}")
        print(f"Errors                 : {errors}")
        print("=" * 70)

    finally:
        db.close()

    return 0


if __name__ == "__main__":
    raise SystemExit(main())
