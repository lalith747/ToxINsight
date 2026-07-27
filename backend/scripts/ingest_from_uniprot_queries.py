"""
Ingest protein metadata from the UniProt REST API based on predefined queries.
"""

from __future__ import annotations

import sys
import time
from pathlib import Path
from typing import Any
import requests
from urllib.parse import urlparse, parse_qs

sys.path.append(str(Path(__file__).resolve().parents[1]))

from app.core.database import SessionLocal
from app.models.protein import Protein, ProteinAlias
from app.models.go_term import GoTerm
from scripts.utils import RateLimiter, classify_venom_family, print_progress
from scripts.ingest_proteins_from_uniprot import (
    _extract_protein_name,
    _extract_alternative_names,
    _extract_organism,
    _extract_sequence,
    _extract_reviewed,
    _extract_similarity_text,
    _extract_function,
    _extract_subcellular_location,
    _extract_signal_peptide,
    _extract_domains,
    _extract_keywords,
    _extract_disease,
    _extract_go_terms,
    _extract_references,
    _get_or_create_species,
    _get_or_create_family,
    _get_or_create_subgroup,
    _get_or_create_reference
)

UNIPROT_SEARCH_API = "https://rest.uniprot.org/uniprotkb/search"

# Ordered exactly as Bipin provided
QUERIES = [
    ("Kunitz-type", 'taxonomy_name:serpentes AND family:"Kunitz-type" AND (cc_tissue_specificity:venom OR cc_scl_term:nematocyst) AND reviewed:true'),
    ("Venom Lectin", 'taxonomy_name:serpentes AND family:"true venom lectin" AND (cc_tissue_specificity:venom OR cc_scl_term:nematocyst) AND reviewed:true'),
    ("Snaclec", 'taxonomy_name:serpentes AND family:"snaclec family" AND (cc_tissue_specificity:venom OR cc_scl_term:nematocyst) AND reviewed:true'),
    ("Three Finger Toxin", 'taxonomy_name:serpentes AND "three finger toxin" AND reviewed:true'),
    ("PLA2", 'taxonomy_name:serpentes AND family:"phospholipase A2 family" AND (cc_tissue_specificity:venom OR cc_scl_term:nematocyst) AND reviewed:true'),
    ("Peptidase S1", 'taxonomy_name:serpentes AND family:"peptidase S1 family" AND (cc_tissue_specificity:venom OR cc_scl_term:nematocyst)'),
    ("Peptidase M1", 'taxonomy_name:serpentes AND family:"peptidase M1 family"'),
    ("Venom Metalloproteinase (M12B)", 'taxonomy_name:serpentes AND family:"venom metalloproteinase (M12B) family" AND (cc_tissue_specificity:venom OR cc_scl_term:nematocyst)'),
]

def search_uniprot(query: str, session: requests.Session, rate_limiter: RateLimiter) -> list[dict[str, Any]]:
    """Yield all results for a query using cursor-based pagination."""
    params = {
        "query": query,
        "format": "json",
        "size": 500,
    }
    url = UNIPROT_SEARCH_API
    results = []

    while url:
        rate_limiter.wait()
        try:
            resp = session.get(url, params=params if url == UNIPROT_SEARCH_API else None, timeout=30)
        except requests.RequestException as e:
            print(f"\\n  [error] Network error searching: {e}")
            break

        if resp.status_code == 429:
            retry_after = int(resp.headers.get("Retry-After", 5))
            print(f"\\n  [rate-limit] Waiting {retry_after}s...")
            time.sleep(retry_after)
            continue
        
        resp.raise_for_status()
        data = resp.json()
        results.extend(data.get("results", []))

        # Check for next page
        link_header = resp.headers.get("Link")
        url = None
        if link_header:
            # Link: <https://rest.uniprot.org/uniprotkb/search?cursor=...>; rel="next"
            for link in link_header.split(","):
                if 'rel="next"' in link:
                    url = link[link.find("<")+1:link.find(">")]
                    break
                    
    return results

def main():
    http_session = requests.Session()
    http_session.headers.update({
        "Accept": "application/json",
        "User-Agent": "VenomScope/1.1 (bioinformatics research)",
    })
    rate_limiter = RateLimiter(requests_per_second=10.0)
    db = SessionLocal()

    total_skipped = 0
    total_ingested = 0
    total_duplicates = 0
    total_fragments = 0
    total_errors = 0
    
    seen_in_this_run = {}  # uniprot_id -> first_family_name
    
    try:
        for family_name, query_str in QUERIES:
            print(f"\\n{'='*60}")
            print(f"  Running query for: {family_name}")
            print(f"  Query: {query_str}")
            print(f"{'='*60}\\n")
            
            results = search_uniprot(query_str, http_session, rate_limiter)
            print(f"  Found {len(results)} results in UniProt.")
            
            for i, data in enumerate(results):
                uniprot_id = data.get("primaryAccession")
                if not uniprot_id:
                    continue
                
                # Check for cross-query duplicates
                if uniprot_id in seen_in_this_run:
                    print(f"  [duplicate] {uniprot_id} already ingested in '{seen_in_this_run[uniprot_id]}'. Skipping for '{family_name}'.")
                    total_duplicates += 1
                    continue
                    
                # Exclude explicitly marked fragments
                is_fragment = data.get("sequence", {}).get("fragment", False)
                if is_fragment:
                    #print(f"  [fragment] {uniprot_id} is a fragment. Skipping.")
                    total_fragments += 1
                    continue
                    
                # Check if it already exists in DB
                existing = db.query(Protein).filter(Protein.uniprot_id == uniprot_id).first()
                if existing:
                    #print(f"  [skipped] {uniprot_id} already exists in DB. Preserving existing data.")
                    total_skipped += 1
                    seen_in_this_run[uniprot_id] = family_name
                    continue
                
                # Ingest new protein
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
                    class_family_name, family_code, subgroup_name = classify_venom_family(f"{name} {similarity} {kws_str}")
                    
                    target = _extract_subcellular_location(data)
                    go_terms_data = _extract_go_terms(data)
                    refs_data = _extract_references(data)

                    species = _get_or_create_species(db, org_info)
                    family = _get_or_create_family(db, class_family_name, family_code)
                    
                    subgroup_id = None
                    if subgroup_name:
                        subgroup = _get_or_create_subgroup(db, family.id, subgroup_name)
                        subgroup_id = subgroup.id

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
                    db.flush()

                    for alt_name in alt_names:
                        alias = ProteinAlias(protein_id=protein.id, name=alt_name)
                        db.add(alias)

                    for gt in go_terms_data:
                        go_term = GoTerm(
                            protein_id=protein.id,
                            go_id=gt["go_id"],
                            term=gt["term"],
                            category=gt["category"],
                        )
                        db.add(go_term)

                    for ref_data in refs_data:
                        ref = _get_or_create_reference(db, ref_data)
                        if ref not in protein.references:
                            protein.references.append(ref)

                    total_ingested += 1
                    seen_in_this_run[uniprot_id] = family_name
                    
                    if total_ingested % 50 == 0:
                        db.commit()

                except Exception as e:
                    print(f"\\n  [error] {uniprot_id}: processing failed ({e})")
                    db.rollback()
                    total_errors += 1
                    continue
        
        db.commit()

    except KeyboardInterrupt:
        print("\\n\\n[interrupted] Committing work done so far...")
        db.commit()
    finally:
        db.close()
        http_session.close()

    print(f"\\n{'='*60}")
    print(f"  FINAL RESULTS:")
    print(f"  Ingested newly: {total_ingested}")
    print(f"  Skipped (already in DB): {total_skipped}")
    print(f"  Excluded as fragment: {total_fragments}")
    print(f"  Cross-query duplicates caught: {total_duplicates}")
    print(f"  Errors: {total_errors}")
    print(f"{'='*60}\\n")

if __name__ == "__main__":
    main()
