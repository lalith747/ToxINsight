# VenomScope Frontend

The frontend interface for VenomScope, a comprehensive bioinformatics web server for snake venom proteins.

## Features

- **Dashboard**: High-level database statistics, recent additions, and quick links.
- **Advanced Search**: Filter and sort proteins by taxonomy (family, species), physicochemical properties (mass, pI), and keywords.
- **Protein Detail Pages**:
  - Detailed metadata, Gene Ontology (GO) terms, and linked literature (PMIDs, DOIs).
  - 3D Structure Viewer (PDBe Mol*) for PDB and AlphaFold structures.
  - Interactive sequence viewing.
  - Direct sequence-to-structure prediction using ESMFold.
- **Computational Analysis Hub**:
  - Pocket and cavity prediction (DoGSite3).
  - Protein-Protein Interactions (STRING DB).
  - Small Molecule Binding / Ligands (BindingDB).
  - 3D Structural similarity search (Foldseek).
- **Protein Comparison**:
  - Side-by-side physicochemical property radar charts.
  - Side-by-side 3D structural comparison.
  - Global sequence alignments.

## Tech Stack

- **Framework**: React 18 with Vite
- **Language**: TypeScript
- **Styling**: Tailwind CSS
- **Data Fetching**: React Query (TanStack Query)
- **Routing**: React Router DOM v6
- **Charts/Viz**: Recharts
- **Icons**: Lucide React
- **Structure Viewer**: PDBe Mol* (Molstar)

## Development Setup

1. Make sure the FastAPI backend is running (see `../backend/README.md`).
2. Install dependencies:
   ```bash
   npm install
   ```
3. Start the development server:
   ```bash
   npm run dev
   ```
4. Open [http://localhost:5173](http://localhost:5173) in your browser.

## Environment Variables

Create a `.env.local` file in this directory to configure the backend URL if it differs from the default:

```
VITE_API_URL=http://localhost:8000/api/v1
```
