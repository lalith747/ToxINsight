# VenomScope

A comprehensive bioinformatics web server for snake venom proteins.

## What is VenomScope?

VenomScope is a structured database and web interface for exploring snake venom proteins — their sequences, 3D structures (experimental + AlphaFold predicted), physicochemical properties, Gene Ontology annotations, and linked publications. It integrates data from UniProt, RCSB PDB, AlphaFold DB, and PubMed into a single, queryable platform.

## Repository Structure

```
venomscope/
├── backend/              # FastAPI + PostgreSQL API (see backend/README.md)
│   ├── app/              #   Application source (models, routes, services)
│   ├── scripts/          #   Data ingestion pipeline (5 scripts)
│   ├── data/             #   Structure files + mapping (git-ignored)
│   └── alembic/          #   Database migrations
├── frontend/             # Next.js frontend (Phase 3, not started yet)
├── .gitignore
└── README.md             # This file
```

## Current Status

| Component | Status | Details |
|-----------|--------|---------|
| Database schema | ✅ Complete | 13 tables: species, families, proteins, structures, properties, go_terms, references, downloads, protein_references, protein_pockets, protein_motifs, protein_interactions, protein_ligands |
| Ingestion pipeline | ✅ Complete | 5 scripts: UniProt fetch → structure parsing → property computation → AlphaFold fetch |
| Backend API | ✅ Complete | Complete suite of endpoints including Knowledge Graph, Similarity Network, BindingDB ligands, STRING interactions, Sequence Similarity query, and async Structural Analysis (DoGSite3/Folddisco) |
| Frontend | 🔲 Phase 3 | Planned: Next.js, Mol* 3D viewer, search, compare, dashboard |

## Tech Stack

| Layer | Technology |
|-------|------------|
| Backend | FastAPI, SQLAlchemy 2.0, PostgreSQL, Alembic |
| Ingestion | Biopython, requests, UniProt REST API, AlphaFold DB API |
| Frontend | Next.js, TypeScript, Tailwind CSS, Mol* Viewer (planned) |
| Infrastructure | Docker Compose, PostgreSQL 16 |

## Quick Start

### For Reviewers (Pre-Packaged Database)
If you are reviewing this project, please **do not** clone this repository directly. Instead, download the fully-loaded ZIP package which contains all 500+ experimental 3D structures and the pre-computed database.

👉 **[Download venomscope_for_professor.zip from the Releases Page](https://github.com/lalith747/venomscope-backend/releases/tag/v1.0.0)**

1. Unzip the file and navigate to the backend folder:
   ```bash
   cd venomscope-repo-2/backend
   ```
2. Start the database using Docker:
   ```bash
   docker-compose up -d
   ```
3. Load the pre-computed database dump:
   ```bash
   cat venomscope_db_dump.sql | docker-compose exec -T db psql -U venomscope -d venomscope
   ```
4. Set up the Python environment and run the server:
   ```bash
   python3 -m venv .venv
   source .venv/bin/activate
   pip install -r requirements.txt
   uvicorn app.main:app --reload
   ```
5. View the interactive API documentation at: **http://localhost:8000/docs**

---

### For Developers (From Scratch)
See [`backend/README.md`](backend/README.md) for detailed setup instructions.

```bash
cd backend
cp .env.example .env
docker compose up -d
python3 -m venv .venv && source .venv/bin/activate
pip install -r requirements.txt
alembic revision --autogenerate -m "initial schema"
alembic upgrade head

# Populate the database from your structure files:
python -m scripts.pipeline --source-dir /path/to/your/pdb/files
```

## External APIs Used

| API | Purpose | Auth Required? |
|-----|---------|---------------|
| [UniProt REST](https://rest.uniprot.org) | Protein metadata, sequences, GO terms, references | No |
| [RCSB PDB](https://data.rcsb.org) | Structure metadata (used via local file parsing) | No |
| [AlphaFold DB](https://alphafold.ebi.ac.uk/api) | Predicted structure downloads + quality metrics | No |
| [Proteins.plus DoGSite3](https://proteins.plus/help/dogsite3_rest) | Binding pocket and subpocket prediction | No |
| [Foldseek Search](https://search.foldseek.com/folddisco) | Structural motif search across PDB and AFDB50 | No |
| [STRING DB](https://string-db.org/cgi/help) | Protein-protein interaction partners and confidence scores | No |
| [BindingDB](https://www.bindingdb.org/) | Small molecule ligands and binding affinities | No |
