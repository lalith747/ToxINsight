# ToxINsight

**Live Access:** [https://toxinsight.in/](https://toxinsight.in/)

ToxINsight is a comprehensive, research-grade bioinformatics web server and structured database dedicated to the molecular exploration of venom biology. The platform is designed for toxicologists, structural biologists, and pharmacologists who require a centralized repository to explore venomous snake toxin data with integrated, advanced analytical capabilities.

## Overview

ToxINsight consolidates and unifies protein sequence data, three-dimensional structural models, physicochemical properties, interaction networks, and literature references from leading global repositories into a single, cohesive interface. By integrating data from UniProt, the RCSB Protein Data Bank (PDB), AlphaFold Protein Structure Database, and others, ToxINsight provides structural coverage for over 98% of its entries.

The platform bridges the gap between raw sequencing data and structural biology by providing built-in tools for sequence alignment, binding pocket prediction, motif analysis, and interactive 3D visualization.

## Key Features

- **Comprehensive Database:** Contains over 2,000 toxin protein entries spanning 237 venomous species.
- **Structural Visualization:** Interactive 3D rendering of both experimentally determined (PDB) and computationally predicted (AlphaFold) structures directly within the browser using PDBe Molstar.
- **Advanced Querying:** Perform full-text searches with filtering capabilities, or execute local BLAST-based sequence similarity queries.
- **Sequence Alignment:** Submit protein sets for multiple sequence alignment powered by the EBI Clustal Omega API.
- **Physicochemical Profiling:** Automated calculation of molecular weight, isoelectric point, GRAVY index, and instability index via Biopython.
- **Structural Analysis:** Binding pocket predictions (DoGSite3) and structural motif identification (Foldseek/Folddisco).
- **Network Interactions:** Integration of protein-protein interaction networks (STRING DB, IntAct) and small-molecule ligand binding data (BindingDB, ChEMBL).
- **Geographic Distribution:** Interactive 3D atlas mapping species distribution across 124 countries and territories.

## Technology Stack

ToxINsight is built using a modern, scalable three-tier architecture.

**Frontend:**
- Developed using **React 19 (TypeScript)** and **Vite**.
- Styled with **TailwindCSS v4** for a responsive, research-focused user interface.
- Client-side data fetching and server-state management via **TanStack React Query v5**.
- 3D protein structure visualization powered by the **PDBe Molstar** plugin.

**Backend:**
- Developed in **Python** using the **FastAPI** framework and served via **Uvicorn**.
- Exposes a robust RESTful API for all data transactions.
- Data validation and serialization handled by **Pydantic v2**.

**Database:**
- Relational data model implemented on **PostgreSQL 16**.
- Database interactions managed via **SQLAlchemy 2.0** ORM.
- Schema migrations controlled using **Alembic**.

**Infrastructure & Pipelines:**
- Containerized using **Docker** and orchestrated via **Docker Compose**.
- Complex data ingestion, enrichment, and synchronization tasks are handled through modular Python pipelines.

## Data Sources

The platform aggregates and cross-references data from multiple authoritative scientific resources:
- **UniProt:** Primary sequence data, taxonomy, functional annotations, and Gene Ontology (GO) terms.
- **RCSB PDB:** Experimental 3D structures and complexed ligand coordinates.
- **AlphaFold DB:** Predicted structural models and per-residue pLDDT confidence scores.
- **ProteinsPlus (DoGSite3):** Binding pocket predictions and druggability scoring.
- **Foldseek:** Structural motif similarity searches.
- **STRING DB & IntAct:** Protein-protein interaction networks.
- **BindingDB & ChEMBL:** Ligand binding affinities and bioactivity data.

## Local Setup Instructions

For development or local deployment, ToxINsight can be run using Docker.

1. Clone the repository:
   ```bash
   git clone https://github.com/lalith747/ToxINsight.git
   cd ToxINsight
   ```

2. Initialize the backend environment:
   ```bash
   cd backend
   cp .env.example .env
   docker-compose up -d
   ```

3. Set up the Python environment:
   ```bash
   python3 -m venv .venv
   source .venv/bin/activate
   pip install -r requirements.txt
   alembic upgrade head
   uvicorn app.main:app --reload
   ```

4. Initialize the frontend development server:
   ```bash
   cd ../frontend
   npm install
   npm run dev
   ```

5. Access the application in your browser at `http://localhost:5173`.

## Contact

For inquiries, feature requests, or data submissions, please contact:
**toxnsight@gmail.com**
