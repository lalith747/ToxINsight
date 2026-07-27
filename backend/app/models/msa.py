from sqlalchemy import Column, Integer, String, JSON, Text, DateTime
from sqlalchemy.sql import func
from app.core.database import Base


class MSAJob(Base):
    """
    Stores EBI Clustal Omega multiple sequence alignment jobs.
    One row per user-submitted alignment request.
    """
    __tablename__ = "msa_jobs"

    id = Column(Integer, primary_key=True, index=True)
    job_id = Column(String(100), nullable=False, unique=True, index=True)  # EBI job ID
    protein_ids = Column(JSON, nullable=False)  # list[int] of internal protein IDs
    status = Column(String(20), nullable=False, default="RUNNING")  # RUNNING, FINISHED, ERROR, NOT_FOUND

    # Cached alignment result — populated once fetched from EBI, avoids re-hitting their API
    alignment_result = Column(Text, nullable=True)

    created_at = Column(DateTime(timezone=True), server_default=func.now())

    def __repr__(self) -> str:
        return f"<MSAJob job_id={self.job_id} status={self.status}>"
