from pathlib import Path
import sys
import requests
import time

BASE_DIR = Path(__file__).resolve().parents[1]
sys.path.insert(0, str(BASE_DIR))

from app.core.database import SessionLocal
from app.models.protein import Protein

SOURCE_DIR = BASE_DIR / "data" / "structures" / "structures copy" / "alphafold"
UNIPROT_URL = "https://rest.uniprot.org/uniprotkb/{}.json"


def main():
    files = sorted(SOURCE_DIR.glob("*.cif"))
    ids = sorted({f.stem.upper() for f in files})

    db = SessionLocal()

    existing = {
        p.uniprot_id.upper()
        for p in db.query(Protein).all()
    }

    missing = [uid for uid in ids if uid not in existing]

    print("=" * 60)
    print("AlphaFold → UniProt Protein Import")
    print(f"AlphaFold files:       {len(files)}")
    print(f"Unique UniProt IDs:    {len(ids)}")
    print(f"Already in DB:         {len(ids) - len(missing)}")
    print(f"Missing from DB:       {len(missing)}")
    print("=" * 60)

    session = requests.Session()
    session.headers.update({
        "Accept": "application/json",
        "User-Agent": "ToxINsight/1.0"
    })

    inserted = 0
    not_found = 0
    errors = 0

    try:
        for i, uid in enumerate(missing, 1):

            try:
                r = session.get(UNIPROT_URL.format(uid), timeout=30)

                if r.status_code == 404:
                    print(f"[{i}/{len(missing)}] NOT FOUND: {uid}")
                    not_found += 1
                    continue

                r.raise_for_status()
                data = r.json()

                # Basic UniProt fields
                accession = data.get("primaryAccession", uid)
                protein_desc = data.get("proteinDescription", {})

                recommended = protein_desc.get(
                    "recommendedName", {}
                )

                full_name = recommended.get(
                    "fullName", {}
                ).get("value")

                organism = data.get("organism", {})
                scientific_name = organism.get("scientificName")

                # Create protein
                protein = Protein(
                    uniprot_id=accession,
                    name=full_name or accession,
                    species=scientific_name,
                )

                db.add(protein)
                inserted += 1

                if inserted % 25 == 0:
                    db.commit()

                print(
                    f"[{i}/{len(missing)}] "
                    f"OK {uid} | {scientific_name or 'unknown'}"
                )

                time.sleep(0.1)

            except Exception as e:
                db.rollback()
                print(f"[{i}/{len(missing)}] ERROR {uid}: {e}")
                errors += 1

        db.commit()

    finally:
        db.close()

    print("\n" + "=" * 60)
    print("COMPLETE")
    print(f"Inserted:    {inserted}")
    print(f"Not found:   {not_found}")
    print(f"Errors:      {errors}")
    print("=" * 60)


if __name__ == "__main__":
    main()
