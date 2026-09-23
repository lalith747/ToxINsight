<div align="center">
  <img src="frontend/src/assets/toxinsight_logo.png" width="300" alt="ToxINsight Logo" />

  <h1>ToxINsight</h1>
  
  <p>
    <b>A Comprehensive Database & Analytical Platform for Snake Venom Proteins</b>
  </p>

  <p>
    <a href="https://toxinsight.in/"><img src="https://img.shields.io/badge/Website-Live_at_toxinsight.in-success?style=for-the-badge&logo=google-chrome" alt="Live Website" /></a>
  </p>

  <p>
    <img src="https://img.shields.io/badge/React-19-blue?style=flat-square&logo=react" alt="React 19" />
    <img src="https://img.shields.io/badge/TypeScript-5-3178C6?style=flat-square&logo=typescript" alt="TypeScript" />
    <img src="https://img.shields.io/badge/FastAPI-0.115-009688?style=flat-square&logo=fastapi" alt="FastAPI" />
    <img src="https://img.shields.io/badge/PostgreSQL-16-336791?style=flat-square&logo=postgresql" alt="PostgreSQL" />
    <img src="https://img.shields.io/badge/Docker-Ready-2496ED?style=flat-square&logo=docker" alt="Docker" />
  </p>
</div>

<br />

ToxINsight is a research-grade bioinformatics web platform dedicated to the molecular exploration of venom biology. Designed for toxicologists, structural biologists, and pharmacologists, it consolidates protein sequence data, 3D structural models, physicochemical properties, interaction networks, and literature references into a single, highly interactive repository.

---

## 🔬 Core Capabilities

ToxINsight bridges the gap between raw sequencing data and structural biology by integrating advanced bioinformatics tools directly into the browser.

*   **Expansive Database:** Contains over **2,000 toxin entries** spanning **237 venomous species** (Viperidae, Elapidae, Colubridae).
*   **Structural Coverage:** Achieves **>98% structural coverage** by unifying experimentally determined structures (RCSB PDB) with high-confidence AI predictions (AlphaFold DB).
*   **Interactive 3D Visualization:** In-browser rendering of 3D structures and complexed ligands using the PDBe Molstar engine.
*   **Sequence Homology:** Perform local BLAST-based sequence similarity queries to identify homologous toxins.
*   **Multiple Sequence Alignment:** Perform structural and conservation analysis powered by the EBI Clustal Omega API.
*   **Physicochemical Profiling:** Automated calculation of molecular weight, isoelectric point, GRAVY index, and instability metrics via Biopython.
*   **Binding Pocket Prediction:** Computational detection of druggable binding cavities (volume, surface area, druggability score) using DoGSite3.
*   **Interaction Networks:** Comprehensive integration of protein-protein interactions (STRING DB, IntAct) and small-molecule binding affinities (BindingDB, ChEMBL).

## 🛠️ Technology Architecture

ToxINsight utilizes a robust, scalable three-tier architecture containerized for deployment.

<table>
  <tr>
    <td width="33%" valign="top">
      <h3>Frontend</h3>
      <ul>
        <li><b>React 19 & TypeScript</b></li>
        <li><b>Vite</b> build engine</li>
        <li><b>TailwindCSS v4</b> styling</li>
        <li><b>TanStack Query</b> state</li>
        <li><b>PDBe Molstar</b> 3D viewer</li>
      </ul>
    </td>
    <td width="33%" valign="top">
      <h3>Backend</h3>
      <ul>
        <li><b>Python 3.11+</b></li>
        <li><b>FastAPI</b> framework</li>
        <li><b>Pydantic v2</b> validation</li>
        <li><b>Biopython</b> pipelines</li>
        <li><b>Uvicorn</b> ASGI server</li>
      </ul>
    </td>
    <td width="33%" valign="top">
      <h3>Database</h3>
      <ul>
        <li><b>PostgreSQL 16</b></li>
        <li><b>SQLAlchemy 2.0</b> ORM</li>
        <li><b>Alembic</b> migrations</li>
        <li><b>Docker</b> containerization</li>
      </ul>
    </td>
  </tr>
</table>

## 🌐 Data Integrations

The platform systematically aggregates and cross-references data from authoritative scientific resources:

*   **UniProt:** Primary sequence data, taxonomy, functional annotations, and Gene Ontology (GO) terms.
*   **RCSB PDB:** Experimental 3D structures, resolution metrics, and ligand coordinates.
*   **AlphaFold DB:** Predicted structural models accompanied by per-residue pLDDT confidence scores.
*   **ProteinsPlus (DoGSite3):** Binding pocket predictions.
*   **Foldseek:** Fast, structural motif similarity searches.
*   **STRING DB & IntAct:** Protein-protein interaction networks and confidence scoring.
*   **BindingDB & ChEMBL:** Ligand binding affinities (Kd/Ki) and bioactivity measurements.

## 🚀 Local Development Setup

To run ToxINsight locally via Docker:

1. **Clone the repository**
   ```bash
   git clone https://github.com/lalith747/ToxINsight.git
   cd ToxINsight
   ```

2. **Start the database**
   ```bash
   cd backend
   cp .env.example .env
   docker-compose up -d
   ```

3. **Initialize the backend**
   ```bash
   python3 -m venv .venv
   source .venv/bin/activate
   pip install -r requirements.txt
   alembic upgrade head
   uvicorn app.main:app --reload
   ```

4. **Initialize the frontend**
   ```bash
   cd ../frontend
   npm install
   npm run dev
   ```

*The application will be available at `http://localhost:5173`.*

---
<div align="center">
  <p>For inquiries, feature requests, or data submissions, please contact: <b>toxnsight@gmail.com</b></p>
</div>
