from fastapi import APIRouter, Depends, HTTPException
from sqlalchemy.orm import Session

from app.core.database import get_db
from app.models.protein import Protein
from app.models.msa import MSAJob
from app.schemas.msa import MSASubmitRequest, MSAJobResponse, MSAResultResponse
from app.services import clustalo_service

import logging

logger = logging.getLogger(__name__)

router = APIRouter(prefix="/api/v1/msa", tags=["msa"])


@router.post("/submit", response_model=MSAJobResponse)
def submit_msa(request: MSASubmitRequest, db: Session = Depends(get_db)):
    """
    Submit a multiple sequence alignment job to EBI Clustal Omega.
    Requires at least 2 protein IDs. Each protein must exist and have a sequence.
    """
    # Fetch all requested proteins
    proteins = db.query(Protein).filter(Protein.id.in_(request.protein_ids)).all()

    # Check for missing IDs
    found_ids = {p.id for p in proteins}
    missing_ids = [pid for pid in request.protein_ids if pid not in found_ids]
    if missing_ids:
        raise HTTPException(
            status_code=404,
            detail=f"Protein ID(s) not found: {missing_ids}",
        )

    # Filter to proteins that actually have sequences (all should, but be safe)
    sequenced = [(p.uniprot_id, p.sequence) for p in proteins if p.sequence]
    if len(sequenced) < 2:
        raise HTTPException(
            status_code=400,
            detail="At least 2 proteins with sequences are required.",
        )

    # Submit to EBI Clustal Omega
    try:
        job_id = clustalo_service.submit_alignment(sequenced)
    except Exception as e:
        logger.error(f"EBI Clustal Omega submission failed: {e}")
        raise HTTPException(status_code=502, detail=str(e))

    # Persist the job record
    job = MSAJob(
        job_id=job_id,
        protein_ids=request.protein_ids,
        status="RUNNING",
    )
    db.add(job)
    db.commit()
    db.refresh(job)

    return MSAJobResponse(job_id=job.job_id, status=job.status)


@router.get("/status/{job_id}", response_model=MSAJobResponse)
def get_msa_status(job_id: str, db: Session = Depends(get_db)):
    """
    Check the status of a Clustal Omega job. Updates the DB record with the latest status.
    """
    job = db.query(MSAJob).filter(MSAJob.job_id == job_id).first()
    if not job:
        raise HTTPException(status_code=404, detail=f"MSA job '{job_id}' not found.")

    # If already terminal, return cached status without hitting EBI again
    if job.status in ("FINISHED", "ERROR", "FAILURE", "NOT_FOUND"):
        return MSAJobResponse(job_id=job.job_id, status=job.status)

    try:
        status = clustalo_service.check_status(job_id)
    except Exception as e:
        logger.error(f"EBI status check failed for job {job_id}: {e}")
        raise HTTPException(status_code=502, detail=str(e))

    # Update DB status
    job.status = status
    db.commit()

    return MSAJobResponse(job_id=job.job_id, status=status)


@router.get("/result/{job_id}", response_model=MSAResultResponse)
def get_msa_result(job_id: str, db: Session = Depends(get_db)):
    """
    Fetch the alignment result for a finished job.
    If the result is already cached in the DB, return it directly without re-hitting EBI.
    If the job is not yet FINISHED, return current status without alignment data.
    """
    job = db.query(MSAJob).filter(MSAJob.job_id == job_id).first()
    if not job:
        raise HTTPException(status_code=404, detail=f"MSA job '{job_id}' not found.")

    # Return early if not finished
    if job.status != "FINISHED":
        return MSAResultResponse(
            job_id=job.job_id,
            status=job.status,
            alignment=None,
            protein_ids=job.protein_ids,
        )

    # Return cached result if available
    if job.alignment_result:
        return MSAResultResponse(
            job_id=job.job_id,
            status=job.status,
            alignment=job.alignment_result,
            protein_ids=job.protein_ids,
        )

    # Fetch from EBI and cache
    try:
        alignment_text = clustalo_service.get_result(job_id)
    except Exception as e:
        logger.error(f"EBI result fetch failed for job {job_id}: {e}")
        raise HTTPException(status_code=502, detail=str(e))

    job.alignment_result = alignment_text
    db.commit()

    return MSAResultResponse(
        job_id=job.job_id,
        status=job.status,
        alignment=alignment_text,
        protein_ids=job.protein_ids,
    )


@router.get("/search", tags=["msa"])
def msa_protein_search(
    q: str = "",
    limit: int = 25,
    db: Session = Depends(get_db),
):
    """
    MSA-specific protein search with a tighter pg_trgm threshold (0.38 vs 0.2 for site search).
    Prioritises exact substring matches and exact family/species matches above pure fuzzy ranking.
    Isolated from the main search service — does NOT modify site-wide search behaviour.
    """
    from sqlalchemy import or_, func, case
    from app.models.family import Family
    from app.models.species import Species

    # Cap at 500 to prevent accidental full-DB dumps
    limit = min(limit, 500)

    query = (
        db.query(
            Protein.id,
            Protein.uniprot_id,
            Protein.name,
            Protein.length,
        )
        .join(Species, Protein.species_id == Species.id)
        .outerjoin(Family, Protein.family_id == Family.id)
    )

    if q and q.strip():
        term = q.strip()

        # Tighter similarity threshold (0.38 vs 0.2 for main search)
        MSA_THRESHOLD = 0.38

        sim = func.greatest(
            func.similarity(Protein.name, term),
            func.similarity(Protein.uniprot_id, term),
            func.similarity(Species.scientific_name, term),
            func.coalesce(func.similarity(Species.common_name, term), 0.0),
            func.similarity(Species.genus, term),
            func.coalesce(func.similarity(Family.name, term), 0.0),
        )

        # Bonus score: exact substring match in name or uniprot_id bumped to front
        exact_bonus = case(
            (Protein.name.ilike(f"%{term}%"), 1.0),
            (Protein.uniprot_id.ilike(f"%{term}%"), 1.0),
            (Species.scientific_name.ilike(f"%{term}%"), 0.5),
            else_=0.0,
        )

        rank = sim + exact_bonus

        query = (
            query
            .filter(sim > MSA_THRESHOLD)
            .order_by(rank.desc())
        )
    else:
        query = query.order_by(Protein.id)

    rows = query.limit(limit).all()

    return [
        {
            "id": r.id,
            "uniprot_id": r.uniprot_id,
            "name": r.name,
            "length": r.length,
        }
        for r in rows
    ]

