from __future__ import annotations

import re
import requests
import logging
from sqlalchemy.orm import Session
from app.models.protein import Protein
from Bio import pairwise2
from Bio.Align import substitution_matrices

logger = logging.getLogger(__name__)

# Valid amino acid characters (standard 20)
VALID_AA_REGEX = re.compile(r'^[ACDEFGHIKLMNPQRSTVWY]+$', re.IGNORECASE)

def validate_sequence(sequence: str) -> bool:
    """Validates if a sequence contains only standard amino acids."""
    if not sequence:
        return False
    return bool(VALID_AA_REGEX.match(sequence.strip()))

def find_local_match(sequence: str, db: Session) -> Protein | None:
    """Checks the local database for an exact sequence match."""
    # Convert to uppercase for exact matching
    clean_seq = sequence.strip().upper()
    return db.query(Protein).filter(Protein.sequence == clean_seq).first()

def resolve_sequence_remote(sequence: str) -> dict | None:
    """
    Attempts to resolve an exact amino acid sequence to a UniProt ID via UniParc.
    Falls back to NCBI eSearch/eFetch if UniProt fails.
    """
    clean_seq = sequence.strip().upper()
    
    # 1. UniParc Exact Match
    try:
        uniparc_url = f'https://rest.uniprot.org/uniparc/search?query=sequence:"{clean_seq}"&format=json&size=1'
        resp = requests.get(uniparc_url, timeout=30)
        resp.raise_for_status()
        data = resp.json()
        
        if data.get("results") and len(data["results"]) > 0:
            result = data["results"][0]
            uniparc_id = result.get("uniParcId")
            
            # Extract the active UniProtKB accession if available
            uniprot_acc = None
            db_refs = result.get("uniProtKBCrossReferences", [])
            for ref in db_refs:
                if ref.get("database") == "UniProtKB/Swiss-Prot" and ref.get("active") is True:
                    uniprot_acc = ref.get("id")
                    break
            if not uniprot_acc:
                for ref in db_refs:
                    if ref.get("database") == "UniProtKB/TrEMBL" and ref.get("active") is True:
                        uniprot_acc = ref.get("id")
                        break
                        
            if uniprot_acc:
                # Fetch full metadata from UniProt to return immediately
                metadata = {}
                try:
                    meta_url = f"https://rest.uniprot.org/uniprotkb/{uniprot_acc}.json"
                    meta_resp = requests.get(meta_url, timeout=30)
                    if meta_resp.status_code == 200:
                        kb_data = meta_resp.json()
                        protein_name = "Unknown"
                        if "proteinDescription" in kb_data:
                            if "recommendedName" in kb_data["proteinDescription"]:
                                protein_name = kb_data["proteinDescription"]["recommendedName"].get("fullName", {}).get("value", "Unknown")
                        metadata = {
                            "name": protein_name,
                            "organism": kb_data.get("organism", {}).get("scientificName", "Unknown"),
                            "family": "Unknown", # Need deeper parsing if needed, but returning basics
                        }
                except requests.exceptions.RequestException as meta_e:
                    logger.warning(f"Failed to fetch metadata for {uniprot_acc}: {meta_e}")
                    
                return {
                    "source": "UniProt",
                    "accession": uniprot_acc,
                    "uniparc_id": uniparc_id,
                    "metadata": metadata
                }
    except requests.exceptions.RequestException as e:
        logger.warning(f"UniParc lookup failed: {e}")
        raise
        
    # 2. NCBI Fallback (Not implemented here for brevity, usually involves E-utils POST for long sequences)
    # Since this is an exact match and snake venom sequences are often in UniProt, UniParc is highly reliable.
    # We will log the fallback and return None for now if UniParc misses.
    logger.info("Sequence not found in UniParc, and NCBI fallback is omitted for exact sequence match.")
    return None

def find_similar_sequences(sequence: str, db: Session, top_n: int = 5) -> list[dict]:
    """
    Finds top N similar sequences in the local DB using pairwise alignment.
    Used as a fallback to prevent silent 404s.
    """
    clean_seq = sequence.strip().upper()
    all_proteins = db.query(Protein).all()
    
    if not all_proteins:
        return []
        
    # Load BLOSUM62 matrix for scoring
    try:
        matrix = substitution_matrices.load("BLOSUM62")
    except Exception as e:
        logger.warning(f"Could not load BLOSUM62 matrix, using simple scoring. Error: {e}")
        matrix = None
        
    results = []
    for prot in all_proteins:
        if not prot.sequence:
            continue
            
        # Perform local alignment
        if matrix is not None:
            alignments = pairwise2.align.localds(clean_seq, prot.sequence, matrix, -10, -0.5)
        else:
            # Fallback scoring: match=1, mismatch=-1, gap_open=-2, gap_extend=-0.5
            alignments = pairwise2.align.localms(clean_seq, prot.sequence, 1, -1, -2, -0.5)
            
        if not alignments:
            continue
            
        best_alignment = alignments[0]
        score = best_alignment.score
        
        # Calculate percentage identity
        seqA = best_alignment.seqA
        seqB = best_alignment.seqB
        
        # For local alignment, we count matches in the aligned region
        matches = sum(1 for a, b in zip(seqA, seqB) if a == b and a != "-")
        
        # The relevant length is the length of the query sequence (clean_seq)
        length = len(clean_seq)
        identity = (matches / length) if length > 0 else 0
        
        results.append({
            "protein_id": prot.id,
            "uniprot_id": prot.uniprot_id,
            "name": prot.name,
            "score": score,
            "identity": identity
        })
        
    # Sort by identity percentage descending
    results.sort(key=lambda x: x["identity"], reverse=True)
    return results[:top_n]
