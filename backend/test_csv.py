import sys
from fastapi.testclient import TestClient
from app.main import app

client = TestClient(app)

def test_csv():
    print("Testing /api/v1/downloads/csv endpoint...")
    response = client.post("/api/v1/downloads/csv", json={"query": ""})
    
    if response.status_code != 200:
        print(f"FAILED! Status code: {response.status_code}")
        print(response.text)
        sys.exit(1)
        
    lines = response.text.splitlines()
    if not lines:
        print("FAILED! CSV is empty.")
        sys.exit(1)
        
    headers = lines[0]
    print("Headers:", headers)
    
    if "Molecular Weight" not in headers or "Sequence" not in headers:
        print("FAILED! Headers missing new columns.")
        sys.exit(1)
        
    print(f"SUCCESS! Retrieved {len(lines) - 1} rows.")
    
if __name__ == "__main__":
    test_csv()
