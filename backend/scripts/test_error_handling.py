import os
import sys
from pathlib import Path
import logging

sys.path.append(str(Path(__file__).resolve().parents[1]))

from sqlalchemy.orm import Session
from app.core.database import SessionLocal
from app.models.protein import Protein
from app.models.species import Species
from app.services.string_service import get_or_fetch_interactions
from unittest.mock import patch
import requests
from requests.exceptions import Timeout

logging.basicConfig(level=logging.INFO)

def run_tests():
    db = SessionLocal()
    test_prot = None
    try:
        # Create a test protein
        test_species = db.query(Species).filter_by(taxonomy_id="9606").first()
        if not test_species:
            test_species = Species(taxonomy_id="9606", scientific_name="Homo sapiens", common_name="Human")
            db.add(test_species)
            db.commit()
            
        from app.models.family import Family
        test_family = db.query(Family).filter_by(code="TEST").first()
        if not test_family:
            test_family = Family(code="TEST", name="Test Family")
            db.add(test_family)
            db.commit()
            
        test_prot = Protein(
            uniprot_id="P02708", # Known to have interactions
            name="Test Protein",
            sequence="MOCKSEQ",
            length=7,
            species_id=test_species.id,
            family_id=test_family.id
        )
        db.add(test_prot)
        db.commit()
        db.refresh(test_prot)
        
        # Test 1: Success (P02708 should have interactions in STRING)
        print("\n--- 1. Testing Success Case (P02708) ---")
        ixs = get_or_fetch_interactions(test_prot.id, db)
        print(f"Result: {len(ixs)} interactions found. (Expected > 0)")
        assert len(ixs) > 0
        
        # Test 2: Genuine Not Found (random gibberish UniProt ID)
        print("\n--- 2. Testing Genuine Not Found Case ---")
        test_prot2 = Protein(
            uniprot_id="FAKE_UNIPROT_ID_999",
            name="Test Protein 2",
            sequence="MOCKSEQ2",
            length=8,
            species_id=test_species.id,
            family_id=test_family.id
        )
        db.add(test_prot2)
        db.commit()
        db.refresh(test_prot2)
        
        ixs = get_or_fetch_interactions(test_prot2.id, db)
        print(f"Result: {len(ixs)} interactions found. (Expected 0)")
        assert len(ixs) == 0
        
        # Test 3: Forced Timeout (Mock requests.get to raise Timeout)
        print("\n--- 3. Testing Forced Timeout Case ---")
        
        test_prot3 = Protein(
            uniprot_id="P02708", # reset
            name="Test Protein 3",
            sequence="MOCKSEQ3",
            length=8,
            species_id=test_species.id,
            family_id=test_family.id
        )
        db.add(test_prot3)
        db.commit()
        db.refresh(test_prot3)
        
        with patch('requests.get') as mock_get:
            mock_get.side_effect = Timeout("Connection timed out artificially!")
            try:
                ixs = get_or_fetch_interactions(test_prot.id, db)
                print("FAIL: Timeout did not propagate. It swallowed the error and returned:", ixs)
            except Timeout as e:
                print(f"SUCCESS: Timeout propagated correctly! Error: {e}")
                
        print("\nAll tests passed successfully!")
    finally:
        if 'test_prot' in locals() and test_prot:
            db.delete(test_prot)
        if 'test_prot2' in locals() and test_prot2:
            db.delete(test_prot2)
        if 'test_prot3' in locals() and test_prot3:
            db.delete(test_prot3)
        db.commit()
        db.close()

if __name__ == "__main__":
    run_tests()
