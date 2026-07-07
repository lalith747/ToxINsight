import os
import sys
from fastapi.testclient import TestClient

sys.path.insert(0, os.path.abspath(os.path.dirname(__file__)))
from app.main import app

client = TestClient(app)

print("--- Testing BindingDB Endpoints ---")
try:
    r = client.get("/api/v1/proteins/1/ligands")
    print("Status:", r.status_code)
    print("Response:", r.json())
except Exception as e:
    print("Failed GET ligands:", e)

try:
    r = client.post("/api/v1/analysis/1")
    print("Status:", r.status_code)
    print("Response:", r.json())
except Exception as e:
    print("Failed POST analysis:", e)
