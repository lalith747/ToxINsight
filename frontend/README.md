# ToxINsight — Frontend

React + TypeScript SPA for the ToxINsight venom protein database.

**Live:** [https://toxinsight.in](https://toxinsight.in)

---

## Stack

| Component | Technology |
|---|---|
| Framework | React 19 + TypeScript 5 |
| Build Tool | Vite |
| Data Fetching | TanStack Query (React Query v5) |
| Routing | React Router v7 |
| 3D Viewer | PDBe Molstar |
| Styling | Tailwind CSS + Custom CSS |
| Charts | Recharts |

---

## Directory Structure

```
frontend/src/
├── api/
│   ├── client.ts                 # Axios instance with base URL config
│   └── queries/                  # React Query hooks (one file per resource)
│       ├── useSearch.ts          # Search and filter proteins
│       ├── useProtein.ts         # Single protein detail
│       ├── useAnalysis.ts        # Pocket and motif analysis
│       ├── useInteractions.ts    # Protein-protein interactions
│       └── useLigands.ts         # Ligand data
│
├── components/
│   ├── layout/
│   │   └── Layout.tsx            # App shell — sidebar nav, header, mobile menu
│   ├── protein/
│   │   ├── AnalysisPanel.tsx     # Tabbed panel: pockets, similarity, interactions, ligands
│   │   └── StructureMetadata.tsx # Structure source, resolution, pLDDT info
│   ├── search/
│   │   └── SearchFiltersForm.tsx # Sidebar filter controls for the search page
│   └── ui/                       # Shared UI primitives
│       ├── StructureViewer.tsx   # PDBe Molstar 3D viewer wrapper
│       ├── Legend.tsx            # Glossary/legend component
│       ├── InfoTile.tsx          # Card/tile container
│       └── FeatureMarquee.tsx    # Scrolling feature highlight strip
│
├── pages/
│   ├── Home.tsx                  # Landing page with platform overview
│   ├── Search.tsx                # Protein search with filters, table, export
│   ├── ProteinDetail.tsx         # Full protein page with 3D viewer and metadata
│   ├── ProteinAnalysisPage.tsx   # Structural features analysis (pockets, Foldseek, etc.)
│   ├── AnalysisHubPage.tsx       # Analysis overview hub
│   ├── TaxonomyBrowse.tsx        # Taxonomy tree browser
│   ├── DistributionAtlas.tsx     # Species and family distribution charts
│   ├── MSAPage.tsx               # Multiple sequence alignment
│   ├── CompareProteins.tsx       # Pairwise structure superimposition
│   ├── WorkspacePage.tsx         # Saved protein collections
│   ├── Guide.tsx                 # Platform usage guide
│   ├── About.tsx                 # About the project
│   └── Contact.tsx               # Contact information
│
├── context/
│   └── WorkspaceContext.tsx      # Persistent saved proteins (localStorage)
│
└── assets/                       # Static images, logo
```

---

## Pages & Features

| Page | Route | Description |
|---|---|---|
| Home | `/` | Platform overview, stats, feature highlights |
| Search | `/search` | Full-text + faceted search, checkbox selection, FASTA/CSV export |
| Protein Detail | `/proteins/:id` | Sequence, 3D structure, physicochemical properties, literature |
| Structural Features | `/proteins/:id/analysis` | Binding pockets, Foldseek similarity, interactions, ligands |
| Taxonomy Browser | `/taxonomy` | Interactive taxonomy tree with species counts |
| Distribution Atlas | `/atlas` | Protein family and species distribution charts |
| MSA | `/msa` | Multiple sequence alignment (Clustal Omega) |
| Compare | `/compare` | Pairwise 3D structure superimposition (US-align) |
| Workspace | `/workspace` | Personal saved protein collections and PDF report export |
| Guide | `/guide` | Platform documentation |
| About | `/about` | Project background and team |

---

## Contact

📧 toxnsight@gmail.com
