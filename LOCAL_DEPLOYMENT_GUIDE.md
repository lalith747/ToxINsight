# ToxINsight Local Deployment Guide

This guide covers everything you need to know to get the entire ToxINsight stack running locally on a brand new system. 

## 1. Prerequisites

Before starting, ensure the new system has the following installed:
- **Git** (for cloning the repo)
- **Docker & Docker Compose** (for running the PostgreSQL database)
- **Python 3.11+** (for the backend and ingestion pipeline)
- **Node.js v18+** (for the frontend React application)

---

## 2. Clone the Repository

First, get the code onto the new system:

```bash
git clone <your-repository-url> toxinsight
cd toxinsight
```

---

## 3. Backend Setup

The backend is built with FastAPI and uses a PostgreSQL database.

### Start the Database
We use Docker to spin up the PostgreSQL database easily.

```bash
cd backend

# Copy the example environment variables
cp .env.example .env

# Start the database container in the background
docker compose up -d
```

### Install Python Dependencies
Set up an isolated Python environment and install the required packages.

```bash
# Create a virtual environment
python3 -m venv .venv

# Activate it (Mac/Linux)
source .venv/bin/activate
# Or on Windows:
# .venv\Scripts\activate

# Install dependencies
pip install -r requirements.txt
```

### Initialize the Database Schema
Use Alembic to create all the necessary tables in your database.

```bash
alembic upgrade head
```

### Start the Backend Server
Run the FastAPI application.

```bash
uvicorn app.main:app --reload
```
*The backend will now be running at `http://localhost:8000`.*
*You can view the interactive API docs at `http://localhost:8000/docs`.*

---

## 4. Data Ingestion

Right now, your database is empty. You need to populate it with proteins and structures for the app to be useful.

1. **Prepare Structure Files:** 
   Place your experimental structure files (`.cif` or `.pdb`) into the `backend/data/structures/experimental/` directory. Ensure they are named using the format `UniProtID_PDBID.cif` (e.g., `P0C1Z0_1JD0.cif`).
   
2. **Run the Pipeline:**
   Open a new terminal (keep the backend server running in the other one), activate your virtual environment, and run the pipeline:

```bash
cd backend
source .venv/bin/activate

# Run the complete data ingestion pipeline
python -m scripts.pipeline --source-dir data/structures/experimental/
```

This script will automatically:
1. Extract UniProt IDs from your files.
2. Fetch full protein metadata and taxonomy from the UniProt API.
3. Parse and ingest your experimental structures.
4. Calculate physicochemical properties (Mass, pI, GRAVY, etc.).
5. Download available AlphaFold predictions for those proteins.

---

## 5. Frontend Setup

The frontend is a React application built with Vite and TailwindCSS.

Open a new terminal window and navigate to the frontend folder.

```bash
cd frontend

# Install Node.js dependencies
npm install

# Start the development server
npm run dev
```

*The frontend will now be running at `http://localhost:5173`.*

---

## 6. Accessing the Site

Open your web browser and navigate to **`http://localhost:5173`**. 

You will now see the full ToxINsight application running locally, pulling data from your local PostgreSQL database via the FastAPI backend!

> [!TIP]
> **Stopping the System**
> - To stop the frontend or backend, press `Ctrl+C` in their respective terminals.
> - To stop the database, run `docker compose down` in the `backend` directory. Your data will be preserved in a Docker volume.
