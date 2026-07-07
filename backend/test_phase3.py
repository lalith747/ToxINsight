import os
import sys
import time
from fastapi.testclient import TestClient

# Ensure app can be imported
sys.path.insert(0, os.path.abspath(os.path.dirname(__file__)))
from app.main import app

client = TestClient(app)

print("--- Testing Phase 3 Endpoints ---")

# 1. Interactions
print("\n1. GET /api/v1/proteins/1/interactions")
try:
    r = client.get("/api/v1/proteins/1/interactions")
    print("Status:", r.status_code)
    print("Response:", r.json())
except Exception as e:
    print("Failed:", e)

# 2. Sequence (Exact Match - local or remote depending on what sequence we send)
print("\n2. POST /api/v1/query/sequence")
try:
    # A generic short sequence, likely not in DB, should trigger similarity fallback
    payload = {"sequence": "MKALVLALLAL"}
    r = client.post("/api/v1/query/sequence", json=payload)
    print("Status:", r.status_code)
    print("Response:", r.json())
except Exception as e:
    print("Failed:", e)

# 3. Analysis Orchestration
print("\n3. POST /api/v1/analysis/1")
try:
    r = client.post("/api/v1/analysis/1")
    print("Status:", r.status_code)
    print("Response:", r.json())
except Exception as e:
    print("Failed:", e)

