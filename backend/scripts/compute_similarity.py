import argparse
import sys
from pathlib import Path
from sqlalchemy.orm import Session
from typing import List

# Add backend dir to sys.path
sys.path.append(str(Path(__file__).resolve().parents[1]))

from app.core.database import SessionLocal
from app.models.protein import Protein
from app.models.similarity import ProteinSimilarity
from scripts.utils import print_progress

# We use pairwise2 or Align depending on Biopython version
try:
    from Bio.Align import PairwiseAligner
    HAS_ALIGNER = True
except ImportError:
    HAS_ALIGNER = False
    from Bio import pairwise2

def calculate_identity(seq1: str, seq2: str) -> float:
    if not seq1 or not seq2:
        return 0.0
    
    if HAS_ALIGNER:
        aligner = PairwiseAligner()
        aligner.mode = 'global'
        # Basic matching scores
        aligner.match_score = 1
        aligner.mismatch_score = 0
        aligner.open_gap_score = -0.5
        aligner.extend_gap_score = -0.1
        
        score = aligner.score(seq1, seq2)
        # Sequence identity % relative to the shorter sequence
        identity = (score / min(len(seq1), len(seq2))) * 100.0
    else:
        # Fallback to pairwise2 if using older Biopython
        alignments = pairwise2.align.globalxx(seq1, seq2, one_alignment_only=True)
        if not alignments:
            return 0.0
        best_aln = alignments[0]
        matches = sum(1 for a, b in zip(best_aln.seqA, best_aln.seqB) if a == b and a != '-')
        identity = (matches / min(len(seq1), len(seq2))) * 100.0
        
    return min(identity, 100.0)

def compute_all_vs_all(threshold: float = 30.0):
    print(f"=== Starting Protein Similarity Computation (Threshold: {threshold}%) ===")
    
    db: Session = SessionLocal()
    try:
        # Clear existing similarities
        db.query(ProteinSimilarity).delete()
        db.commit()
        
        proteins = db.query(Protein).all()
        n = len(proteins)
        
        print(f"Found {n} proteins. Computing pairs...")
        
        similarities_to_insert = []
        total_pairs = (n * (n - 1)) // 2
        processed = 0
        
        for i in range(n):
            p1 = proteins[i]
            for j in range(i + 1, n):
                p2 = proteins[j]
                
                ident = calculate_identity(p1.sequence, p2.sequence)
                if ident >= threshold:
                    similarities_to_insert.append(
                        ProteinSimilarity(
                            protein_a_id=p1.id,
                            protein_b_id=p2.id,
                            sequence_identity=round(ident, 2)
                        )
                    )
                
                processed += 1
                if processed % 100 == 0:
                    print_progress(processed, total_pairs, prefix='Progress:')
                    
        print_progress(total_pairs, total_pairs, prefix='Progress:')
        print(f"\nFound {len(similarities_to_insert)} pairs meeting the {threshold}% threshold.")
        
        print("Saving to database...")
        # Batch insert
        batch_size = 5000
        for i in range(0, len(similarities_to_insert), batch_size):
            db.bulk_save_objects(similarities_to_insert[i:i + batch_size])
            db.commit()
            
        print("Success!")
        
    except Exception as e:
        db.rollback()
        print(f"Error: {e}")
        sys.exit(1)
    finally:
        db.close()

if __name__ == "__main__":
    parser = argparse.ArgumentParser(description="Compute all-vs-all protein similarity")
    parser.add_argument("--threshold", type=float, default=30.0, help="Minimum % identity to store")
    args = parser.parse_args()
    
    compute_all_vs_all(threshold=args.threshold)
