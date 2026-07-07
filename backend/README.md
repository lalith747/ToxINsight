# VenomScope Backend

FastAPI + PostgreSQL backend for VenomScope — a bioinformatics web server for snake venom proteins.

## Directory Structure

```
backend/
├── app/                              # Application source code
│   ├── __init__.py
│   ├── main.py                       # FastAPI app entrypoint, CORS config, router registration
│   ├── core/
│   │   ├── config.py                 # Pydantic Settings — all config from environment variables
│   │   └── database.py               # SQLAlchemy 2.0 engine, session, Base class, get_db dependency
│   ├── models/                       # One SQLAlchemy model per database table
│   │   ├── __init__.py               # Imports all models (Alembic autodiscovery)
│   │   ├── species.py                # Species — taxonomy, scientific name, NCBI ID
│   │   ├── family.py                 # Family — venom protein families (SVMP, PLA2, 3FTx, etc.)
│   │   ├── protein.py                # Protein — core record, FK to species + family
│   │   ├── structure.py              # Structure — experimental (PDB) + AlphaFold predicted
│   │   ├── property.py               # ProteinProperty — physicochemical properties (1:1 with protein)
│   │   ├── go_term.py                # GoTerm — Gene Ontology annotations (1:N with protein)
│   │   ├── reference.py              # Reference — publications (M:N with protein)
│   │   ├── download.py               # Download — generated downloadable files
│   │   ├── analysis.py               # ProteinPocket & ProteinMotif tables
│   │   └── associations.py           # Many-to-many join tables (protein_references)
│   ├── schemas/                      # Pydantic request/response schemas (Phase 2)
│   ├── api/
│   │   └── routes/                   # One FastAPI router per resource
│   │       ├── health.py             # GET /api/health — confirms API + DB are up
│   │       └── analysis.py           # POST/GET for DoGSite3 and Folddisco
│   └── services/                     # Business logic layer (dogsite_service, foldseek_service)
│
├── scripts/                          # Data ingestion pipeline
│   ├── __init__.py
│   ├── pipeline.py                   # ★ Master orchestrator — runs all steps in order
│   ├── utils.py                      # Shared utilities (filename parser, rate limiter, etc.)
│   ├── ingest_proteins_from_uniprot.py   # Step 2: fetch protein metadata from UniProt API
│   ├── ingest_structures.py          # Step 3: parse PDB/CIF files, populate structures table
│   ├── compute_properties.py         # Step 4: Biopython ProtParam physicochemical calculations
│   └── fetch_alphafold.py            # Step 5: download AlphaFold predicted structures
│
├── data/                             # Data files (mostly git-ignored, see data/README.md)
│   ├── README.md                     # Explains what goes where
│   ├── structures/
│   │   ├── experimental/             # Your downloaded PDB/CIF files from RCSB
│   │   └── alphafold/                # AlphaFold predictions (auto-downloaded)
│   ├── mapping/
│   │   └── pdb_uniprot_map.csv       # Fallback CSV mapping (if filenames don't have UniProt IDs)
│   └── exports/                      # Generated bulk download files (FASTA, CSV, JSON)
│
├── alembic/                          # Database migrations
│   ├── env.py                        # Configured to import all models automatically
│   ├── script.py.mako                # Migration template
│   └── versions/                     # Auto-generated migration files
│
├── alembic.ini                       # Alembic configuration (URL overridden by env.py)
├── docker-compose.yml                # Local PostgreSQL container
├── requirements.txt                  # Python dependencies
├── .env.example                      # Template for environment variables
└── README.md                         # This file
```

## Quick Start

```bash
# 1. Copy environment variables
cp .env.example .env

# 2. Start PostgreSQL
docker compose up -d

# 3. Create virtual environment and install dependencies
python3 -m venv .venv
source .venv/bin/activate
pip install -r requirements.txt

# 4. Run the first migration
alembic revision --autogenerate -m "initial schema"
alembic upgrade head

# 5. Start the API
uvicorn app.main:app --reload
```

Visit `http://localhost:8000/api/health` to confirm everything is running.
Interactive API docs: `http://localhost:8000/docs`

## Data Ingestion Pipeline

The pipeline populates the database from your downloaded PDB/CIF structure files.

### Prerequisites

- Structure files named as `UniProtID_PDBID.cif` (e.g., `P0C1Z0_1JD0.cif`)
- PostgreSQL running and migrations applied
- Virtual environment activated with dependencies installed

### One Command — Full Pipeline

```bash
python -m scripts.pipeline --source-dir /path/to/your/structure/files
```

This runs 5 steps in order:

| Step | Script | What it does |
|------|--------|-------------|
| 1 | `pipeline.py` | Scans filenames → extracts UniProt IDs |
| 2 | `ingest_proteins_from_uniprot.py` | Fetches protein metadata from UniProt API |
| 3 | `ingest_structures.py` | Parses PDB/CIF files → populates structures table |
| 4 | `compute_properties.py` | Computes MW, pI, GRAVY, etc. via Biopython |
| 5 | `fetch_alphafold.py` | Downloads AlphaFold predicted structures |

### Pipeline Options

```bash
# Dry run — see what would happen without touching the database:
python -m scripts.pipeline --source-dir data/structures/experimental/ --dry-run

# Skip specific steps:
python -m scripts.pipeline --source-dir data/structures/experimental/ --skip-alphafold

# Re-run only properties (skip everything else):
python -m scripts.pipeline --source-dir data/structures/experimental/ \
    --skip-uniprot --skip-structures --skip-alphafold
```

### Running Individual Steps

Each script can also be run independently:

```bash
# Ingest proteins from UniProt:
python -m scripts.ingest_proteins_from_uniprot --source-dir data/structures/experimental/

# Ingest structures from files:
python -m scripts.ingest_structures --source-dir data/structures/experimental/

# Compute physicochemical properties:
python -m scripts.compute_properties

# Fetch AlphaFold predictions:
python -m scripts.fetch_alphafold
```

## Database Schema

| Table | Purpose | Key Columns |
|-------|---------|-------------|
| `species` | Snake species and taxonomy | scientific_name, taxonomy_id, genus, taxonomic_family |
| `families` | Venom protein family classification | name, code (SVMP, PLA2, 3FTx, etc.) |
| `proteins` | Core protein records | uniprot_id, name, sequence, length, function |
| `structures` | Experimental + AlphaFold structures | pdb_id, method, resolution, source, plddt |
| `properties` | Physicochemical properties (1:1) | MW, pI, GRAVY, instability_index, etc. |
| `go_terms` | Gene Ontology annotations | go_id, term, category |
| `references` | Linked publications (M:N) | title, authors, doi, pubmed_id |
| `downloads` | Generated downloadable files | file_type, file_path |
| `protein_pockets`| Cached DoGSite3 pocket predictions | status, job_id, pockets_data |
| `protein_motifs` | Cached Folddisco structural motifs | status, job_id, motifs_data |
| `protein_interactions` | STRING DB interaction partners | partner_string_id, combined_score, status |
| `protein_ligands` | BindingDB small molecule ligands | monomer_id, affinity_type, affinity_value, status |

## Notes

- No API keys are required — UniProt, RCSB PDB, PDBe, AlphaFold, STRING DB, and BindingDB are all public REST APIs.
- `.env` is git-ignored. Only `.env.example` is committed.
- All ingestion scripts are idempotent — safe to re-run without duplicating data.
- Structure files (*.pdb, *.cif) are git-ignored — they never get committed to the repo.
