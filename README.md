<div align="center">
  <img src="frontend/src/assets/toxinsight_logo.png" width="280" alt="ToxINsight Logo" />

  <h1>ToxINsight</h1>

  <p><b>A Comprehensive Database and Analytical Platform for Snake Venom Proteins</b></p>

  <p>
    <a href="https://toxinsight.in/"><img src="https://img.shields.io/badge/Platform-toxinsight.in-success?style=for-the-badge&logo=google-chrome" alt="Live Platform" /></a>
    &nbsp;
    <a href="https://www.biorxiv.org/content/10.64898/2026.10.27.762231v1"><img src="https://img.shields.io/badge/Preprint-bioRxiv-B31B1B?style=for-the-badge&logo=arxiv" alt="bioRxiv Preprint" /></a>
  </p>

  <p>
    <img src="https://img.shields.io/badge/React-19-61DAFB?style=flat-square&logo=react" />
    <img src="https://img.shields.io/badge/TypeScript-5-3178C6?style=flat-square&logo=typescript" />
    <img src="https://img.shields.io/badge/FastAPI-0.115-009688?style=flat-square&logo=fastapi" />
    <img src="https://img.shields.io/badge/PostgreSQL-16-336791?style=flat-square&logo=postgresql" />
  </p>
</div>

---

## Overview

ToxINsight is a research-grade bioinformatics web platform for the molecular exploration of snake venom biology. It consolidates protein sequence data, 3D structural models, physicochemical properties, interaction networks, binding pocket predictions, and structural similarity analysis into a single, openly accessible repository.

The platform is designed for toxicologists, structural biologists, computational chemists, and pharmacologists working in the field of venom research and drug discovery.

> **Live platform:** [https://toxinsight.in](https://toxinsight.in)  
> **Preprint:** [bioRxiv 2026.10.27.762231](https://www.biorxiv.org/content/10.64898/2026.10.27.762231v1)

---

## Database

| Metric | Value |
|---|---|
| Total protein entries | 2,078 |
| Venomous species covered | 237 |
| Protein families | 92 |
| Structural coverage | > 98% |
| Manually reviewed (Swiss-Prot) | ✓ |
| Computationally annotated (TrEMBL) | ✓ |

Structural coverage is achieved by integrating experimentally determined structures from the RCSB Protein Data Bank with high-confidence AI-predicted models from AlphaFold DB and on-demand ESMFold predictions.

---

## Features

### Protein Database & Search
- Full-text and faceted search across all 2,078 venom protein entries
- Filter by species, protein family, taxonomic family, sequence length, review status, and structural availability
- Protein detail pages with sequence, physicochemical properties, structural annotations, function, mechanism, and literature

### 3D Structure Visualization
- Interactive in-browser 3D rendering powered by **PDBe Molstar**
- Supports experimental (PDB), AlphaFold, and ESMFold structures
- Pairwise 3D structure superimposition via **US-align**
- Structure download (mmCIF / PDB format)

### Structural Features Analysis
- **Binding Pocket Detection** — computational identification of druggable cavities with volume, surface area, and druggability score
- **Structural Similarity Search** — genome-scale structural homology search powered by **Foldseek** (PDB + AlphaFold Database)
- **Interaction Networks** — protein–protein interaction data
- **Ligand Information** — co-crystallized and predicted ligand binding data

### Sequence Analysis
- **Multiple Sequence Alignment** — powered by **EBI Clustal Omega**
- **BLAST-based Sequence Search** — local sequence homology queries
- Pairwise toxin comparison with property radar charts

### Distribution & Taxonomy
- **Distribution Atlas** — species and protein family distribution maps
- **Taxonomy Browser** — interactive tree navigation across Viperidae, Elapidae, Colubridae, and others
- Taxonomic family filtering with direct links to protein search

### Data Export
- Selective export of chosen proteins as **FASTA** or **CSV**
- Export is selection-based — users choose specific entries rather than bulk downloading

### Workspace
- Personal workspace to save and organize proteins of interest
- Persistent across sessions
- PDF report generation for saved collections

---

## Architecture

```
ToxINsight/
├── backend/                  # FastAPI REST API
│   ├── app/
│   │   ├── api/              # Route handlers
│   │   ├── models/           # SQLAlchemy ORM models
│   │   ├── schemas/          # Pydantic request/response schemas
│   │   ├── services/         # Business logic and analysis services
│   │   └── core/             # Database session, config, middleware
│   ├── alembic/              # Database migrations
│   ├── scripts/              # Data ingestion and utility scripts
│   └── requirements.txt
│
└── frontend/                 # React + TypeScript SPA
    ├── src/
    │   ├── api/              # API client and React Query hooks
    │   ├── components/       # Reusable UI components
    │   ├── pages/            # Route-level page components
    │   ├── context/          # React context (Workspace, etc.)
    │   └── assets/           # Static assets
    └── package.json
```

### Backend Stack
| Component | Technology |
|---|---|
| API Framework | FastAPI 0.115 |
| ORM | SQLAlchemy 2.0 |
| Database | PostgreSQL 16 |
| Migrations | Alembic |
| Structural Analysis | BioPython, US-align |
| Similarity Search | Foldseek |
| Sequence Alignment | EBI Clustal Omega API |

### Frontend Stack
| Component | Technology |
|---|---|
| Framework | React 19 + TypeScript 5 |
| Build Tool | Vite |
| State & Fetching | TanStack Query (React Query) |
| 3D Viewer | PDBe Molstar |
| Routing | React Router v7 |
| Styling | Tailwind CSS + Custom CSS |

### API
The REST API is publicly available at `https://api.toxinsight.in` and is fully documented via interactive OpenAPI/Swagger UI at `https://api.toxinsight.in/docs`.

Key endpoint groups:
- `GET /api/v1/proteins/{uniprot_id}` — Retrieve full protein record
- `POST /api/v1/search/` — Search and filter proteins
- `GET /api/v1/structures/{id}/download` — Download structure file
- `POST /api/v1/downloads/fasta` — Export selected proteins as FASTA
- `POST /api/v1/downloads/csv` — Export selected proteins as CSV
- `GET /api/v1/analysis/pockets/{protein_id}` — Binding pocket data
- `GET /api/v1/analysis/motifs/{protein_id}` — Structural similarity results

---

## Citation

If you use ToxINsight in your research, please cite:

> ToxINsight: A Comprehensive Database and Analytical Platform for Snake Venom Proteins.  
> *bioRxiv* 2026. [https://www.biorxiv.org/content/10.64898/2026.10.27.762231v1](https://www.biorxiv.org/content/10.64898/2026.10.27.762231v1)

---

## Contact

For questions, collaborations, or data-related enquiries:

📧 **toxnsight@gmail.com**

---

<div align="center">
  <sub>© 2026 ToxINsight. All rights reserved.</sub>
</div>
