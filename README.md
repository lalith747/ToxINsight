# VenomScope

A comprehensive bioinformatics web server and database for snake venom proteins.

## What is VenomScope?

VenomScope is a structured database and interactive web interface for exploring snake venom proteins. It provides in-depth data on sequences, 3D structures (experimental + AlphaFold predicted), physicochemical properties, Gene Ontology annotations, and linked literature. The platform integrates structural biology and bioinformatics tools, including 3D structure visualization, structural similarity searches (Foldseek), pocket prediction (DoGSite3), protein-protein interaction networks (STRING), and small molecule ligand binding data (BindingDB).

## Repository Structure

```
venomscope/
├── backend/              # FastAPI + PostgreSQL API
│   ├── app/              #   Application source (models, routes, services)
│   ├── scripts/          #   Data ingestion & background analysis pipelines
│   └── alembic/          #   Database migrations
├── frontend/             # React + Vite + Tailwind CSS frontend
│   ├── public/           #   Static assets
│   └── src/              #   React components, pages, routing, state
└── README.md             # This file
```

## Current Status

| Component | Status | Details |
|-----------|--------|---------|
| Database schema | ✅ Complete | Tables for species, families, proteins, structures, properties, go_terms, references, pockets, motifs, interactions, and ligands. |
| Data Pipelines | ✅ Complete | Scripts for UniProt ingestion, structure parsing, property computation, and automated background analysis (pockets, interactions, ligands). |
| Backend API | ✅ Complete | Complete suite of endpoints including Knowledge Graph, Similarity Network, BindingDB ligands, STRING interactions, Sequence Similarity query, and async Structural Analysis (DoGSite3/Foldseek). |
| Frontend UI | ✅ Complete | React app featuring a modern design, interactive dashboard, advanced search/filtering, protein detail pages, Mol* 3D structure viewer, and side-by-side protein comparison. |

## Tech Stack

| Layer | Technology |
|-------|------------|
| Backend | FastAPI, SQLAlchemy 2.0, PostgreSQL, Alembic, Biopython |
| Ingestion & Analysis | Python, requests, UniProt REST, AlphaFold API, STRING, BindingDB |
| Frontend | React 18, Vite, TypeScript, Tailwind CSS, Recharts, React Query, React Router |
| Structure Viewer | PDBe Mol* (Molstar) |
| Infrastructure | Docker Compose, PostgreSQL 16 |

## Quick Start

### For Reviewers (Pre-Packaged Database)
If you are reviewing this project, please **do not** clone this repository directly. Instead, download the fully-loaded ZIP package which contains all experimental 3D structures and the pre-computed database.

👉 **[Download venomscope_for_professor.zip from the Releases Page](https://github.com/lalith747/venomscope-backend/releases)**

1. Unzip the file and navigate to the backend folder:
   ```bash
   cd venomscope/backend
   ```
2. Start the database using Docker:
   ```bash
   docker-compose up -d
   ```
3. Load the pre-computed database dump:
   ```bash
   cat venomscope_db_dump.sql | docker-compose exec -T db psql -U venomscope -d venomscope
   ```
4. Set up the Python environment and run the backend server:
   ```bash
   python3 -m venv .venv
   source .venv/bin/activate
   pip install -r requirements.txt
   uvicorn app.main:app --reload
   ```
5. In a new terminal, start the frontend development server:
   ```bash
   cd venomscope/frontend
   npm install
   npm run dev
   ```
6. Open your browser and navigate to **http://localhost:5173** to view the application.

---

### For Developers (From Scratch)
See [`backend/README.md`](backend/README.md) and [`frontend/README.md`](frontend/README.md) for detailed setup instructions.

```bash
# Backend Setup
cd backend
cp .env.example .env
docker compose up -d
python3 -m venv .venv && source .venv/bin/activate
pip install -r requirements.txt
alembic upgrade head
python -m scripts.ingest_proteins_from_uniprot # Optional ingestion script

# Frontend Setup
cd ../frontend
npm install
npm run dev
```

## External APIs Used

| API | Purpose | Auth Required? |
|-----|---------|---------------|
| [UniProt REST](https://rest.uniprot.org) | Protein metadata, sequences, GO terms, references | No |
| [RCSB PDB](https://data.rcsb.org) | Structure metadata (used via local file parsing) | No |
| [AlphaFold DB](https://alphafold.ebi.ac.uk/api) | Predicted structure downloads + quality metrics | No |
| [ESM Atlas (ESMFold)](https://esmatlas.com/about) | Real-time 3D structure prediction from sequence | No |
| [Proteins.plus DoGSite3](https://proteins.plus/help/dogsite3_rest) | Binding pocket and subpocket prediction | No |
| [Foldseek Search](https://search.foldseek.com/folddisco) | Structural motif search across PDB and AFDB50 | No |
| [STRING DB](https://string-db.org/cgi/help) | Protein-protein interaction partners and confidence scores | No |
| [BindingDB](https://www.bindingdb.org/) | Small molecule ligands and binding affinities | No |
