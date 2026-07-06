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
| Database schema | ✅ Complete | 9 tables: species, families, proteins, structures, properties, go_terms, references, downloads, protein_references |
| Ingestion pipeline | ✅ Complete | 5 scripts: UniProt fetch → structure parsing → property computation → AlphaFold fetch |
| Backend API | 🔲 Phase 2 | Health endpoint only; CRUD routes, schemas, and services are next |
| Frontend | 🔲 Phase 3 | Planned: Next.js, Mol* 3D viewer, search, compare, dashboard |

## Tech Stack

| Layer | Technology |
|-------|------------|
| Backend | FastAPI, SQLAlchemy 2.0, PostgreSQL, Alembic |
| Ingestion | Biopython, requests, UniProt REST API, AlphaFold DB API |
| Frontend | Next.js, TypeScript, Tailwind CSS, Mol* Viewer (planned) |
| Infrastructure | Docker Compose, PostgreSQL 16 |

## Quick Start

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
