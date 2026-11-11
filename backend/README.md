# ToxINsight — Backend

FastAPI-based REST API powering the ToxINsight platform.

**Live API:** `https://api.toxinsight.in`  
**API Docs (Swagger):** `https://api.toxinsight.in/docs`

---

## Stack

| Component | Technology |
|---|---|
| Framework | FastAPI 0.115 |
| ORM | SQLAlchemy 2.0 |
| Database | PostgreSQL 16 |
| Migrations | Alembic |
| Structural Analysis | BioPython, US-align |
| Similarity Search | Foldseek |
| Pocket Detection | Local SASA-based detection (BioPython) |

---

## Directory Structure

```
backend/
├── app/
│   ├── main.py                   # FastAPI entrypoint, CORS config, router registration
│   ├── core/
│   │   ├── config.py             # Pydantic Settings — environment-based configuration
│   │   └── database.py           # SQLAlchemy engine, session factory, get_db dependency
│   ├── models/                   # SQLAlchemy ORM models (one file per table)
│   │   ├── species.py            # Venomous species and taxonomy
│   │   ├── family.py             # Venom protein family classification
│   │   ├── protein.py            # Core protein records
│   │   ├── structure.py          # Experimental (PDB) and AlphaFold structures
│   │   ├── property.py           # Physicochemical properties (1:1 with protein)
│   │   ├── go_term.py            # Gene Ontology annotations
│   │   ├── reference.py          # Linked publications (M:N)
│   │   └── analysis.py           # Binding pocket and structural motif cache tables
│   ├── schemas/                  # Pydantic request/response schemas
│   ├── api/
│   │   └── routes/               # FastAPI routers (one per resource group)
│   │       ├── health.py         # GET /api/health
│   │       ├── proteins.py       # Protein CRUD and search
│   │       ├── structures.py     # Structure retrieval and download
│   │       ├── search.py         # Full-text and faceted search
│   │       ├── downloads.py      # FASTA / CSV export
│   │       ├── analysis.py       # Pocket detection and structural similarity
│   │       ├── msa.py            # Multiple sequence alignment
│   │       ├── compare.py        # Pairwise structure superimposition (US-align)
│   │       ├── interactions.py   # Protein-protein interactions
│   │       └── ligands.py        # Ligand binding data
│   └── services/                 # Business logic and analysis service layer
│       ├── search_service.py     # Search and filtering logic
│       ├── download_service.py   # FASTA/CSV generation
│       ├── pocket_service.py     # Binding pocket detection (local, BioPython SASA)
│       ├── foldseek_service.py   # Structural similarity via Foldseek
│       ├── msa_service.py        # EBI Clustal Omega integration
│       └── compare_service.py    # US-align 3D superimposition
│
├── alembic/                      # Database migration files
├── scripts/                      # Data ingestion pipeline scripts
├── alembic.ini
├── docker-compose.yml
└── requirements.txt
```

---

## Database Schema

| Table | Description |
|---|---|
| `species` | Venomous snake species — scientific name, taxonomy ID, taxonomic family |
| `families` | Venom protein families — SVMP, PLA2, 3FTx, Kunitz, etc. |
| `proteins` | Core protein records — UniProt ID, sequence, function, mechanism, subfamily |
| `structures` | Experimental (PDB) and AlphaFold structures with method, resolution, pLDDT |
| `properties` | Physicochemical properties — MW, pI, GRAVY, instability index (1:1 with protein) |
| `go_terms` | Gene Ontology annotations |
| `references` | Linked publications (M:N with proteins) |
| `protein_pockets` | Cached binding pocket predictions — volume, surface area, druggability score |
| `protein_motifs` | Cached Foldseek structural similarity results |
| `protein_interactions` | Protein–protein interaction partners (STRING DB) |
| `protein_ligands` | Small molecule ligand binding data (BindingDB) |

---

## Key API Endpoints

| Method | Endpoint | Description |
|---|---|---|
| `GET` | `/api/health` | Health check |
| `POST` | `/api/v1/search/` | Search and filter proteins |
| `GET` | `/api/v1/proteins/{uniprot_id}` | Full protein record |
| `GET` | `/api/v1/structures/{id}/download` | Download structure file (mmCIF/PDB) |
| `POST` | `/api/v1/downloads/fasta` | Export selected proteins as FASTA |
| `POST` | `/api/v1/downloads/csv` | Export selected proteins as CSV |
| `GET` | `/api/v1/analysis/pockets/{protein_id}` | Binding pocket prediction data |
| `GET` | `/api/v1/analysis/motifs/{protein_id}` | Structural similarity results |
| `GET` | `/api/v1/msa/search` | Multiple sequence alignment |

Full interactive documentation: `https://api.toxinsight.in/docs`

---

## Contact

📧 toxnsight@gmail.com
