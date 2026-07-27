"""
Ingest protein metadata from the UniProt REST API into the VenomScope database.

This is the FIRST script in the pipeline — it must run before structure ingestion
because structures have a foreign key to proteins.

What it does:
  1. Takes a list of UniProt accession IDs (auto-scanned from filenames or from a file)
  2. Fetches full protein metadata from https://rest.uniprot.org/uniprotkb/{id}.json
  3. For each protein, creates or reuses:
       - Species record (matched by scientific_name)
       - Family record (matched by code, classified from UniProt SIMILARITY comments)
       - Protein record (all fields populated from UniProt JSON)
       - GoTerm records (from UniProt cross-references)
       - Reference records (from UniProt citations, linked via many-to-many)

Key design decisions:
  - Idempotent: skips proteins that already exist (matched by uniprot_id).
  - Batch commits: commits every N proteins, not per-row, for performance.
  - Rate-limited: respects UniProt's API limits (default 10 req/sec).
  - Graceful interruption: Ctrl+C commits work done so far.
  - No external dependencies beyond requests (already in requirements.txt).

Run from the backend/ directory:
    python -m scripts.ingest_proteins_from_uniprot --source-dir data/structures/experimental/
    python -m scripts.ingest_proteins_from_uniprot --ids-file my_uniprot_ids.txt
    python -m scripts.ingest_proteins_from_uniprot --ids P0C1Z0 Q9W6M5 --dry-run
"""

from __future__ import annotations

import argparse
import sys
import time
from pathlib import Path
from typing import Any

import requests

sys.path.append(str(Path(__file__).resolve().parents[1]))

from app.core.database import SessionLocal  # noqa: E402
from app.models.family import Family, FamilySubgroup  # noqa: E402
from app.models.go_term import GoTerm  # noqa: E402
from app.models.protein import Protein, ProteinAlias  # noqa: E402
from app.models.reference import Reference  # noqa: E402
from app.models.species import Species  # noqa: E402
from scripts.utils import (  # noqa: E402
    RateLimiter,
    classify_venom_family,
    extract_unique_uniprot_ids,
    print_progress,
)

BASE_DIR = Path(__file__).resolve().parents[1]
UNIPROT_API = "https://rest.uniprot.org/uniprotkb"


# ╔══════════════════════════════════════════════════════════════════════════╗
# ║  UniProt JSON Extraction Helpers                                       ║
# ║                                                                        ║
# ║  Each function takes the raw UniProt JSON dict and extracts one piece  ║
# ║  of information. They never raise — they return None or defaults on    ║
# ║  missing data.                                                         ║
# ╚══════════════════════════════════════════════════════════════════════════╝


def _extract_protein_name(data: dict[str, Any]) -> str:
    """
    Extract the recommended or submitted protein name.

    UniProt JSON structure:
      proteinDescription.recommendedName.fullName.value
      proteinDescription.submissionNames[0].fullName.value
      proteinDescription.alternativeNames[0].fullName.value
    """
    desc = data.get("proteinDescription", {})

    # Try recommended name first (Swiss-Prot reviewed entries)
    rec = desc.get("recommendedName", {})
    if rec:
        full = rec.get("fullName", {})
        if isinstance(full, dict) and full.get("value"):
            return full["value"]

    # Try submission names (TrEMBL unreviewed entries)
    subs = desc.get("submissionNames", [])
    if subs:
        full = subs[0].get("fullName", {})
        if isinstance(full, dict) and full.get("value"):
            return full["value"]

    # Try alternative names
    alts = desc.get("alternativeNames", [])
    if alts:
        full = alts[0].get("fullName", {})
        if isinstance(full, dict) and full.get("value"):
            return full["value"]

    return "Unknown protein"


def _extract_alternative_names(data: dict[str, Any]) -> list[str]:
    """
    Extract all alternative/submission names.
    """
    names = set()
    desc = data.get("proteinDescription", {})

    # Try alternative names
    for alt in desc.get("alternativeNames", []):
        full = alt.get("fullName", {})
        if isinstance(full, dict) and full.get("value"):
            names.add(full["value"])

    # Try submission names
    for sub in desc.get("submissionNames", []):
        full = sub.get("fullName", {})
        if isinstance(full, dict) and full.get("value"):
            names.add(full["value"])

    return sorted(names)


def _extract_organism(data: dict[str, Any]) -> dict[str, Any]:
    """
    Extract organism information.

    Returns dict with keys: scientific_name, common_name, taxonomy_id, genus,
    taxonomic_family. All values may be None except scientific_name.
    """
    org = data.get("organism", {})

    scientific_name = org.get("scientificName", "Unknown organism")
    common_name = org.get("commonName")
    taxonomy_id = str(org.get("taxonId", "")) or None

    # Extract genus and taxonomic family from the lineage array
    # Lineage is ordered from broadest to narrowest, e.g.:
    # ["Eukaryota", "Metazoa", ..., "Viperidae", "Crotalinae", "Bothrops"]
    lineage = org.get("lineage", [])

    genus = None
    taxonomic_family = None

    # Known snake families — we scan lineage for these
    snake_families = {
        "Viperidae", "Elapidae", "Colubridae", "Atractaspididae",
        "Lamprophiidae", "Homalopsidae", "Natricidae",
    }

    for taxon in lineage:
        if taxon in snake_families:
            taxonomic_family = taxon

    # Genus is typically the first word of the scientific name
    if scientific_name and " " in scientific_name:
        genus = scientific_name.split()[0]

    return {
        "scientific_name": scientific_name,
        "common_name": common_name,
        "taxonomy_id": taxonomy_id,
        "genus": genus,
        "taxonomic_family": taxonomic_family,
    }


def _extract_sequence(data: dict[str, Any]) -> tuple[str, int]:
    """Extract amino acid sequence and its length."""
    seq_data = data.get("sequence", {})
    sequence = seq_data.get("value", "")
    length = seq_data.get("length", len(sequence))
    return sequence, length


def _extract_reviewed(data: dict[str, Any]) -> bool:
    """Check if this is a Swiss-Prot (reviewed) or TrEMBL (unreviewed) entry."""
    entry_type = data.get("entryType", "")
    return "Swiss-Prot" in entry_type


def _extract_similarity_text(data: dict[str, Any]) -> str:
    """
    Extract the SIMILARITY comment text used for family classification.

    UniProt JSON structure:
      comments: [{commentType: "SIMILARITY", texts: [{value: "Belongs to..."}]}]
    """
    for comment in data.get("comments", []):
        if comment.get("commentType") == "SIMILARITY":
            texts = comment.get("texts", [])
            if texts:
                return texts[0].get("value", "")
    return ""


def _extract_function(data: dict[str, Any]) -> str | None:
    """Extract the FUNCTION comment."""
    for comment in data.get("comments", []):
        if comment.get("commentType") == "FUNCTION":
            texts = comment.get("texts", [])
            if texts:
                return texts[0].get("value")
    return None


def _extract_subcellular_location(data: dict[str, Any]) -> str | None:
    """Extract SUBCELLULAR LOCATION as a target hint."""
    for comment in data.get("comments", []):
        if comment.get("commentType") == "SUBCELLULAR LOCATION":
            locations = comment.get("subcellularLocations", [])
            parts = []
            for loc in locations:
                location_val = loc.get("location", {})
                if isinstance(location_val, dict):
                    val = location_val.get("value")
                    if val:
                        parts.append(val)
            return "; ".join(parts) if parts else None
    return None


def _extract_signal_peptide(data: dict[str, Any]) -> str | None:
    """
    Extract signal peptide range from features.

    Returns a string like "1-22" or None.
    """
    for feature in data.get("features", []):
        if feature.get("type") == "Signal":
            loc = feature.get("location", {})
            start = loc.get("start", {}).get("value")
            end = loc.get("end", {}).get("value")
            if start and end:
                return f"{start}-{end}"
    return None


def _extract_domains(data: dict[str, Any]) -> str | None:
    """
    Extract domain annotations as a semicolon-separated string.

    Format: "DomainName (start-end); DomainName (start-end)"
    """
    domains = []
    for feature in data.get("features", []):
        if feature.get("type") == "Domain":
            desc = feature.get("description", "Unknown domain")
            loc = feature.get("location", {})
            start = loc.get("start", {}).get("value", "?")
            end = loc.get("end", {}).get("value", "?")
            domains.append(f"{desc} ({start}-{end})")
    return "; ".join(domains) if domains else None


def _extract_keywords(data: dict[str, Any]) -> str | None:
    """Extract keywords as a comma-separated string."""
    keywords = data.get("keywords", [])
    if keywords:
        return ", ".join(kw.get("name", "") for kw in keywords if kw.get("name"))
    return None


def _extract_disease(data: dict[str, Any]) -> str | None:
    """Extract disease/pharmacological involvement from relevant comments."""
    parts = []
    for comment in data.get("comments", []):
        ctype = comment.get("commentType", "")
        if ctype in ("TOXIC DOSE", "PHARMACEUTICAL", "DISRUPTION PHENOTYPE"):
            texts = comment.get("texts", [])
            if texts:
                parts.append(texts[0].get("value", ""))
    return "; ".join(parts) if parts else None


def _extract_go_terms(data: dict[str, Any]) -> list[dict[str, str]]:
    """
    Extract Gene Ontology terms from cross-references.

    UniProt JSON structure:
      uniProtKBCrossReferences: [
        {database: "GO", id: "GO:0004866", properties: [
          {key: "GoTerm", value: "F:serine-type endopeptidase inhibitor activity"},
          {key: "GoEvidenceType", value: "IEA:UniProtKB-KW"}
        ]}
      ]

    The prefix before ':' in GoTerm value indicates category:
      F = molecular_function, P = biological_process, C = cellular_component
    """
    category_map = {
        "F": "molecular_function",
        "P": "biological_process",
        "C": "cellular_component",
    }

    terms: list[dict[str, str]] = []
    for xref in data.get("uniProtKBCrossReferences", []):
        if xref.get("database") != "GO":
            continue

        go_id = xref.get("id", "")
        if not go_id:
            continue

        term_text = ""
        category = ""
        for prop in xref.get("properties", []):
            if prop.get("key") == "GoTerm":
                raw = prop.get("value", "")
                if ":" in raw:
                    prefix, term_text = raw.split(":", 1)
                    category = category_map.get(prefix.strip(), prefix.strip())
                else:
                    term_text = raw

        if go_id and term_text:
            terms.append({
                "go_id": go_id,
                "term": term_text.strip(),
                "category": category,
            })

    return terms


def _extract_references(data: dict[str, Any]) -> list[dict[str, Any]]:
    """
    Extract publication references (journal articles only).

    UniProt JSON structure:
      references: [{citation: {
        type: "journal article", title: "...", authors: [...],
        journal: "...", publicationDate: "2005",
        citationCrossReferences: [{database: "PubMed", id: "12345678"}, ...]
      }}]
    """
    refs: list[dict[str, Any]] = []

    for ref_entry in data.get("references", []):
        citation = ref_entry.get("citation", {})

        # Only journal articles — skip submissions, patents, theses
        ctype = citation.get("citationType", "").lower()
        if "journal" not in ctype:
            continue

        title = citation.get("title")
        if not title:
            continue

        authors_list = citation.get("authors", [])
        authors = "; ".join(authors_list) if authors_list else None

        journal = citation.get("journal")
        year = None
        pub_date = citation.get("publicationDate", "")
        if pub_date and len(pub_date) >= 4:
            try:
                year = int(pub_date[:4])
            except ValueError:
                pass

        doi = None
        pubmed_id = None
        for xref in citation.get("citationCrossReferences", []):
            if xref.get("database") == "PubMed":
                pubmed_id = xref.get("id")
            elif xref.get("database") == "DOI":
                doi = xref.get("id")

        refs.append({
            "title": title,
            "authors": authors,
            "journal": journal,
            "year": year,
            "doi": doi,
            "pubmed_id": pubmed_id,
        })

    return refs


# ╔══════════════════════════════════════════════════════════════════════════╗
# ║  Database Operations                                                    ║
# ╚══════════════════════════════════════════════════════════════════════════╝


def _get_or_create_species(db, org_info: dict[str, Any]) -> Species:
    """Find an existing Species by scientific_name, or create a new one."""
    species = db.query(Species).filter(
        Species.scientific_name == org_info["scientific_name"]
    ).first()

    if species is None:
        species = Species(
            scientific_name=org_info["scientific_name"],
            common_name=org_info["common_name"],
            taxonomy_id=org_info["taxonomy_id"],
            genus=org_info["genus"],
            taxonomic_family=org_info["taxonomic_family"],
        )
        db.add(species)
        db.flush()  # get the ID without committing

    return species


def _get_or_create_family(db, family_name: str, family_code: str) -> Family:
    """Find an existing Family by code, or create a new one."""
    family = db.query(Family).filter(Family.code == family_code).first()

    if family is None:
        family = Family(
            name=family_name,
            code=family_code,
        )
        db.add(family)
        db.flush()

    return family


def _get_or_create_subgroup(db, family_id: int, subgroup_name: str) -> FamilySubgroup:
    """Find an existing FamilySubgroup by name and family, or create a new one."""
    subgroup = db.query(FamilySubgroup).filter(
        FamilySubgroup.family_id == family_id,
        FamilySubgroup.name == subgroup_name
    ).first()

    if subgroup is None:
        subgroup = FamilySubgroup(
            family_id=family_id,
            name=subgroup_name
        )
        db.add(subgroup)
        db.flush()

    return subgroup


def _get_or_create_reference(db, ref_data: dict[str, Any]) -> Reference:
    """
    Find an existing Reference by PubMed ID or DOI, or create a new one.

    Deduplication priority: PubMed ID > DOI > create new.
    """
    ref = None

    if ref_data.get("pubmed_id"):
        ref = db.query(Reference).filter(
            Reference.pubmed_id == ref_data["pubmed_id"]
        ).first()

    if ref is None and ref_data.get("doi"):
        ref = db.query(Reference).filter(
            Reference.doi == ref_data["doi"]
        ).first()

    if ref is None:
        ref = Reference(
            title=ref_data["title"],
            authors=ref_data["authors"],
            journal=ref_data["journal"],
            year=ref_data["year"],
            doi=ref_data["doi"],
            pubmed_id=ref_data["pubmed_id"],
        )
        db.add(ref)
        db.flush()

    return ref


# ╔══════════════════════════════════════════════════════════════════════════╗
# ║  UniProt API Fetcher                                                    ║
# ╚══════════════════════════════════════════════════════════════════════════╝


def fetch_uniprot_entry(
    uniprot_id: str,
    session: requests.Session,
    rate_limiter: RateLimiter,
) -> dict[str, Any] | None:
    """
    Fetch a single UniProt entry as JSON.

    Returns:
        Parsed JSON dict, or None if the entry doesn't exist (404).

    Raises:
        requests.HTTPError: On server errors (5xx) after the request.
    """
    rate_limiter.wait()

    url = f"{UNIPROT_API}/{uniprot_id}.json"
    try:
        resp = session.get(url, timeout=30)
    except requests.RequestException as e:
        print(f"\n  [error] Network error fetching {uniprot_id}: {e}")
        return None

    if resp.status_code == 404:
        return None
    if resp.status_code == 429:
        # Rate limited — back off and retry once
        retry_after = int(resp.headers.get("Retry-After", 5))
        print(f"\n  [rate-limit] Waiting {retry_after}s...")
        time.sleep(retry_after)
        rate_limiter.wait()
        resp = session.get(url, timeout=30)

    resp.raise_for_status()
    return resp.json()


# ╔══════════════════════════════════════════════════════════════════════════╗
# ║  Main Ingestion Logic                                                   ║
# ╚══════════════════════════════════════════════════════════════════════════╝


def ingest_proteins(
    uniprot_ids: list[str],
    dry_run: bool = False,
    batch_size: int = 50,
) -> dict[str, int]:
    """
    Fetch protein metadata from UniProt and insert into the database.

    Args:
        uniprot_ids: List of UniProt accession IDs to ingest.
        dry_run: If True, fetch data and print results but don't write to DB.
        batch_size: How many proteins to commit in each batch.

    Returns:
        Dict with counts: {"ingested", "skipped", "not_found", "errors"}
    """
    if not uniprot_ids:
        print("[warn] No UniProt IDs provided.")
        return {"ingested": 0, "skipped": 0, "not_found": 0, "errors": 0}

    total = len(uniprot_ids)
    print(f"\n{'='*60}")
    print(f"  UniProt Protein Ingestion")
    print(f"  IDs to process: {total}")
    print(f"  Mode: {'DRY RUN' if dry_run else 'LIVE'}")
    print(f"{'='*60}\n")

    http_session = requests.Session()
    http_session.headers.update({
        "Accept": "application/json",
        "User-Agent": "VenomScope/1.0 (bioinformatics research)",
    })

    rate_limiter = RateLimiter(requests_per_second=10.0)
    db = SessionLocal()

    ingested, skipped, not_found, errors = 0, 0, 0, 0
    batch_count = 0

    try:
        for i, uniprot_id in enumerate(uniprot_ids):
            print_progress(i + 1, total, prefix="Proteins")

            # ── Check if already exists ──
            existing = db.query(Protein).filter(
                Protein.uniprot_id == uniprot_id
            ).first()
            if existing:
                skipped += 1
                continue

            # ── Fetch from UniProt ──
            try:
                data = fetch_uniprot_entry(uniprot_id, http_session, rate_limiter)
            except Exception as e:
                print(f"\n  [error] {uniprot_id}: API error ({e})")
                errors += 1
                continue

            if data is None:
                print(f"\n  [404] {uniprot_id}: not found in UniProt")
                not_found += 1
                continue

            if dry_run:
                name = _extract_protein_name(data)
                org = _extract_organism(data)
                sim = _extract_similarity_text(data)
                kws = _extract_keywords(data) or ""
                fam_name, fam_code, subgroup = classify_venom_family(f"{name} {sim} {kws}")
                _, length = _extract_sequence(data)
                go_count = len(_extract_go_terms(data))
                ref_count = len(_extract_references(data))
                alt_names = _extract_alternative_names(data)
                print(f"\n  [dry] {uniprot_id} -> {name}")
                if alt_names:
                    print(f"         Aliases: {', '.join(alt_names)}")
                print(f"         Species: {org['scientific_name']}")
                subgroup_str = f" / {subgroup}" if subgroup else ""
                print(f"         Family:  {fam_name} ({fam_code}){subgroup_str}")
                print(f"         Length:  {length} aa | GO: {go_count} | Refs: {ref_count}")
                ingested += 1
                continue

            # ── Extract all fields ──
            try:
                name = _extract_protein_name(data)
                org_info = _extract_organism(data)
                sequence, length = _extract_sequence(data)
                reviewed = _extract_reviewed(data)
                similarity = _extract_similarity_text(data)
                function_text = _extract_function(data)
                signal_peptide = _extract_signal_peptide(data)
                domains = _extract_domains(data)
                keywords = _extract_keywords(data)
                disease = _extract_disease(data)
                alt_names = _extract_alternative_names(data)
                
                kws_str = keywords or ""
                family_name, family_code, subgroup_name = classify_venom_family(f"{name} {similarity} {kws_str}")
                target = _extract_subcellular_location(data)
                go_terms_data = _extract_go_terms(data)
                refs_data = _extract_references(data)

                # ── Create/find related records ──
                species = _get_or_create_species(db, org_info)
                family = _get_or_create_family(db, family_name, family_code)
                
                subgroup_id = None
                if subgroup_name:
                    subgroup = _get_or_create_subgroup(db, family.id, subgroup_name)
                    subgroup_id = subgroup.id

                # ── Create protein ──
                protein = Protein(
                    uniprot_id=uniprot_id,
                    name=name,
                    reviewed=reviewed,
                    species_id=species.id,
                    family_id=family.id,
                    subgroup_id=subgroup_id,
                    sequence=sequence,
                    length=length,
                    signal_peptide=signal_peptide,
                    domains=domains,
                    function=function_text,
                    mechanism=similarity if similarity else None,
                    target=target,
                    disease_association=disease,
                    keywords=keywords,
                )
                db.add(protein)
                db.flush()  # get protein.id for FK relationships

                # ── Create aliases ──
                for alt_name in alt_names:
                    alias = ProteinAlias(protein_id=protein.id, name=alt_name)
                    db.add(alias)

                # ── Create GO terms ──
                for gt in go_terms_data:
                    go_term = GoTerm(
                        protein_id=protein.id,
                        go_id=gt["go_id"],
                        term=gt["term"],
                        category=gt["category"],
                    )
                    db.add(go_term)

                # ── Create/link references ──
                for ref_data in refs_data:
                    ref = _get_or_create_reference(db, ref_data)
                    if ref not in protein.references:
                        protein.references.append(ref)

                ingested += 1
                batch_count += 1

                # ── Batch commit ──
                if batch_count >= batch_size:
                    db.commit()
                    batch_count = 0

            except Exception as e:
                print(f"\n  [error] {uniprot_id}: processing failed ({e})")
                db.rollback()
                errors += 1
                batch_count = 0
                continue

        # ── Commit remaining ──
        if batch_count > 0:
            db.commit()

    except KeyboardInterrupt:
        print("\n\n[interrupted] Committing work done so far...")
        try:
            db.commit()
        except Exception:
            db.rollback()
    finally:
        db.close()
        http_session.close()

    results = {
        "ingested": ingested,
        "skipped": skipped,
        "not_found": not_found,
        "errors": errors,
    }
    print(f"\n{'='*60}")
    print(f"  Results: ingested={ingested}, skipped={skipped}, "
          f"not_found={not_found}, errors={errors}")
    print(f"{'='*60}\n")
    return results


# ╔══════════════════════════════════════════════════════════════════════════╗
# ║  CLI Entry Point                                                        ║
# ╚══════════════════════════════════════════════════════════════════════════╝


def main() -> None:
    parser = argparse.ArgumentParser(
        description="Fetch protein metadata from UniProt and populate the VenomScope database.",
        formatter_class=argparse.RawDescriptionHelpFormatter,
        epilog="""
Examples:
  # Auto-scan filenames from your structure directory:
  python -m scripts.ingest_proteins_from_uniprot --source-dir data/structures/experimental/

  # Read IDs from a text file (one per line):
  python -m scripts.ingest_proteins_from_uniprot --ids-file my_ids.txt

  # Specify IDs directly:
  python -m scripts.ingest_proteins_from_uniprot --ids P0C1Z0 Q9W6M5

  # Dry run (fetch from UniProt but don't write to DB):
  python -m scripts.ingest_proteins_from_uniprot --source-dir data/structures/experimental/ --dry-run
        """,
    )

    source_group = parser.add_mutually_exclusive_group(required=True)
    source_group.add_argument(
        "--source-dir",
        type=Path,
        help="Directory with structure files (UniProtID_PDBID.cif). "
             "UniProt IDs are extracted from filenames.",
    )
    source_group.add_argument(
        "--ids-file",
        type=Path,
        help="Text file with one UniProt ID per line.",
    )
    source_group.add_argument(
        "--ids",
        nargs="+",
        help="UniProt IDs specified directly on the command line.",
    )

    parser.add_argument(
        "--dry-run",
        action="store_true",
        help="Fetch data and print results, but don't write to the database.",
    )
    parser.add_argument(
        "--batch-size",
        type=int,
        default=50,
        help="Number of proteins to commit in each batch (default: 50).",
    )

    args = parser.parse_args()

    # ── Collect UniProt IDs ──
    if args.source_dir:
        if not args.source_dir.is_dir():
            print(f"[error] Directory does not exist: {args.source_dir}")
            sys.exit(1)
        print(f"Scanning filenames in: {args.source_dir}")
        uniprot_ids = extract_unique_uniprot_ids(args.source_dir)
        print(f"Found {len(uniprot_ids)} unique UniProt ID(s).\n")

    elif args.ids_file:
        if not args.ids_file.is_file():
            print(f"[error] File does not exist: {args.ids_file}")
            sys.exit(1)
        with open(args.ids_file) as f:
            uniprot_ids = sorted({
                line.strip()
                for line in f
                if line.strip() and not line.strip().startswith("#")
            })
        print(f"Read {len(uniprot_ids)} unique UniProt ID(s) from {args.ids_file}.\n")

    else:
        uniprot_ids = sorted(set(args.ids))

    if not uniprot_ids:
        print("[warn] No UniProt IDs found. Nothing to do.")
        sys.exit(0)

    ingest_proteins(
        uniprot_ids=uniprot_ids,
        dry_run=args.dry_run,
        batch_size=args.batch_size,
    )


if __name__ == "__main__":
    main()
