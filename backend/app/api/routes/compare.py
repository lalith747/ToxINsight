from fastapi import APIRouter, Depends, HTTPException
from sqlalchemy.orm import Session, selectinload
from app.core.database import get_db
from app.models.protein import Protein
from Bio import Align
from pydantic import BaseModel
from typing import Optional

router = APIRouter(prefix="/api/v1/compare", tags=["compare"])

class AlignmentResponse(BaseModel):
    seq1_aligned: str
    seq2_aligned: str
    match_string: str  # E.g. "| | . |" to show matches
    score: float
    identity_percent: float

@router.get("/sequence", response_model=AlignmentResponse)
def compare_sequence(id1: int, id2: int, db: Session = Depends(get_db)):
    """
    Perform a pairwise global sequence alignment between two proteins.
    """
    p1 = db.query(Protein).filter(Protein.id == id1).first()
    p2 = db.query(Protein).filter(Protein.id == id2).first()

    if not p1 or not p2:
        raise HTTPException(status_code=404, detail="One or both proteins not found")
    
    if not p1.sequence or not p2.sequence:
        raise HTTPException(status_code=400, detail="One or both proteins lack sequence data")

    aligner = Align.PairwiseAligner()
    aligner.mode = 'global'
    # Typical values for protein alignment
    aligner.match_score = 1.0
    aligner.mismatch_score = -0.5
    aligner.open_gap_score = -2.5
    aligner.extend_gap_score = -0.5

    alignments = aligner.align(p1.sequence, p2.sequence)
    if not alignments:
        raise HTTPException(status_code=500, detail="Alignment failed")
        
    best_alignment = alignments[0]
    
    seq1_aligned = best_alignment[0]
    seq2_aligned = best_alignment[1]
    
    # Build match string
    match_string = ""
    matches = 0
    for a, b in zip(seq1_aligned, seq2_aligned):
        if a == b and a != '-':
            match_string += "|"
            matches += 1
        elif a != '-' and b != '-' and a != b:
            match_string += "."
        else:
            match_string += " "
            
    # Identity % (excluding gaps in the denominator, or just over the aligned length)
    alignment_length = len(seq1_aligned)
    identity_percent = (matches / alignment_length) * 100 if alignment_length > 0 else 0

    return AlignmentResponse(
        seq1_aligned=seq1_aligned,
        seq2_aligned=seq2_aligned,
        match_string=match_string,
        score=best_alignment.score,
        identity_percent=identity_percent
    )

class CompareSummaryResponse(BaseModel):
    p1_data: dict
    p2_data: dict

@router.get("/summary", response_model=CompareSummaryResponse)
def compare_summary(id1: int, id2: int, db: Session = Depends(get_db)):
    """
    Fetch basic summary metadata for both proteins to display side-by-side.
    """
    p1 = db.query(Protein).options(selectinload(Protein.structures)).filter(Protein.id == id1).first()
    p2 = db.query(Protein).options(selectinload(Protein.structures)).filter(Protein.id == id2).first()

    if not p1 or not p2:
        raise HTTPException(status_code=404, detail="One or both proteins not found")
        
    def serialize_protein(p: Protein):
        prop = p.properties
        # Get the first available structure ID (prefer experimental, then alphafold)
        structure_id = None
        structure_format = 'cif'
        if p.structures:
            struct = p.structures[0]
            structure_id = struct.id
            if struct.file_path and struct.file_path.lower().endswith('.pdb'):
                structure_format = 'pdb'
        return {
            "id": p.id,
            "uniprot_id": p.uniprot_id,
            "name": p.name,
            "species": p.species.scientific_name if p.species else "Unknown",
            "family": p.family.name if p.family else "Unknown",
            "sequence_length": p.length,
            "mass": prop.molecular_weight if prop else None,
            "isoelectric_point": prop.isoelectric_point if prop else None,
            "hydrophobicity_gravy": prop.gravy if prop else None,
            "instability_index": prop.instability_index if prop else None,
            "aliphatic_index": prop.aliphatic_index if prop else None,
            "charge_at_ph7": prop.charge if prop else None,
            "structure_id": structure_id,
            "structure_format": structure_format,
        }

    return CompareSummaryResponse(
        p1_data=serialize_protein(p1),
        p2_data=serialize_protein(p2)
    )
