from fastapi.testclient import TestClient
from app.main import app
from app.core.database import SessionLocal
from app.models.species import Species

client = TestClient(app)

def test_q_cobras_returns_elapidae():
    # Searching for 'cobras' should map to Elapidae and boost those results
    response = client.post("/api/v1/search/", json={"q": "cobras", "limit": 50})
    assert response.status_code == 200
    data = response.json()
    items = data["items"]
    assert len(items) > 0
    # Check that at least some returned proteins belong to Elapidae species
    elapidae_found = False
    for item in items:
        # item['species'] has taxonomy info
        species = item.get("species", {})
        if species.get("taxonomic_family") == "Elapidae":
            elapidae_found = True
            break
    assert elapidae_found, "Fuzzy search for 'cobras' did not return Elapidae proteins"

def test_taxonomy_families_counts():
    response = client.get("/api/v1/taxonomy/families")
    assert response.status_code == 200
    data = response.json()
    assert len(data) > 0
    
    # Let's verify Viperidae exists and has a non-zero count
    viperidae = next((f for f in data if f["name"] == "Viperidae"), None)
    assert viperidae is not None, "Viperidae not found in taxonomy families"
    assert viperidae["species_count"] > 0
    assert viperidae["protein_count"] > 0

def test_renamed_protein_family_filter():
    # Use the new 'protein_family' filter param, e.g. "PLA2"
    response = client.post("/api/v1/search/", json={"protein_family": "PLA2", "limit": 10})
    assert response.status_code == 200
    data = response.json()
    items = data["items"]
    assert len(items) > 0
    for item in items:
        # Ensure they are PLA2
        family = item.get("family", {})
        assert family.get("code") == "PLA2"
