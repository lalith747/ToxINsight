from fastapi import FastAPI
from fastapi.middleware.cors import CORSMiddleware

from app.core.config import settings
from app.api.routes import (
    downloads,
    families,
    health,
    proteins,
    search,
    species,
    stats,
    structures,
    prediction,
    graph,
    network,
    analysis,
    interactions,
    query,
    ligands,
    taxonomy,
    compare,
    msa,
)

app = FastAPI(
    title=settings.APP_NAME,
    description="Bioinformatics web server for snake venom proteins.",
    version="0.1.0",
)

app.add_middleware(
    CORSMiddleware,
    allow_origins=settings.cors_origins,
    allow_origin_regex=r"https://.*\.trycloudflare\.com",
    allow_credentials=True,
    allow_methods=["*"],
    allow_headers=["*"],
)

app.include_router(health.router, prefix="/api", tags=["Health"])
app.include_router(proteins.router, prefix="/api/v1")
app.include_router(species.router, prefix="/api/v1")
app.include_router(families.router, prefix="/api/v1")
app.include_router(taxonomy.router, prefix="/api/v1")
app.include_router(structures.router, prefix="/api/v1")
app.include_router(search.router, prefix="/api/v1")
app.include_router(stats.router, prefix="/api/v1")
app.include_router(downloads.router, prefix="/api/v1")
app.include_router(prediction.router, prefix="/api/v1")
app.include_router(graph.router, prefix="/api/v1")
app.include_router(network.router, prefix="/api/v1")
app.include_router(analysis.router, prefix="/api/v1")
app.include_router(interactions.router, prefix="/api/v1")
app.include_router(ligands.router, prefix="/api/v1")
app.include_router(query.router, prefix="/api/v1")
app.include_router(compare.router)
app.include_router(msa.router)


@app.get("/")
def root():
    return {"message": "VenomScope API is running"}
