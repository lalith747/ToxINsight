import os
import sys
from fastapi.testclient import TestClient

sys.path.insert(0, os.path.abspath(os.path.dirname(__file__)))
from app.main import app

client = TestClient(app)

endpoints_to_test = [
    ("GET", "/health"),
    ("GET", "/api/v1/stats/"),
    ("GET", "/api/v1/proteins/"),
    ("GET", "/api/v1/proteins/P01021"),
    ("GET", "/api/v1/families/"),
    ("GET", "/api/v1/species/"),
    ("GET", "/api/v1/proteins/1/interactions"),
]

print("--- Testing All GET Endpoints ---")
all_passed = True
for method, url in endpoints_to_test:
    try:
        r = client.get(url)
        print(f"{method} {url} -> {r.status_code}")
        if r.status_code >= 400 and r.status_code != 404:
            print(f"  Error Response: {r.text}")
            all_passed = False
    except Exception as e:
        print(f"  Exception on {url}: {e}")
        all_passed = False

print("\n--- Testing POST Endpoints ---")
try:
    r = client.post("/api/v1/search/", json={"toxin_family": "PLA2"})
    print(f"POST /api/v1/search/ -> {r.status_code}")
    if r.status_code >= 400:
        print(f"  Error: {r.text}")
        all_passed = False
except Exception as e:
    print(f"  Exception on search: {e}")
    all_passed = False

try:
    r = client.post("/api/v1/query/sequence", json={"sequence": "MKALVLALLAL"})
    print(f"POST /api/v1/query/sequence -> {r.status_code}")
    if r.status_code >= 400:
        print(f"  Error: {r.text}")
        all_passed = False
except Exception as e:
    print(f"  Exception on query sequence: {e}")
    all_passed = False

try:
    r = client.post("/api/v1/analysis/1")
    print(f"POST /api/v1/analysis/1 -> {r.status_code}")
    if r.status_code >= 400:
        print(f"  Error: {r.text}")
        all_passed = False
except Exception as e:
    print(f"  Exception on analysis: {e}")
    all_passed = False

if all_passed:
    print("\n✅ All endpoints tested successfully!")
else:
    print("\n❌ Some endpoints failed.")
