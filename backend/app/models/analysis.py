from sqlalchemy import Column, Integer, String, JSON, DateTime, ForeignKey
from sqlalchemy.sql import func
from app.core.database import Base

class ProteinPocket(Base):
    __tablename__ = "protein_pockets"

    id = Column(Integer, primary_key=True, index=True)
    protein_id = Column(Integer, ForeignKey("proteins.id", ondelete="CASCADE"), nullable=False, unique=True)
    
    status = Column(String, nullable=False, default="pending")  # pending, completed, failed
    job_id = Column(String, nullable=True)  # DoGSite3 job ID
    
    # Store the actual pocket data as JSON
    pockets_data = Column(JSON, nullable=True)
    
    computed_at = Column(DateTime(timezone=True), server_default=func.now(), onupdate=func.now())

    def __repr__(self) -> str:
        return f"<ProteinPocket protein_id={self.protein_id} status={self.status}>"

class ProteinMotif(Base):
    __tablename__ = "protein_motifs"

    id = Column(Integer, primary_key=True, index=True)
    protein_id = Column(Integer, ForeignKey("proteins.id", ondelete="CASCADE"), nullable=False, unique=True)
    
    status = Column(String, nullable=False, default="pending")  # pending, completed, failed
    job_id = Column(String, nullable=True)  # Foldseek ticket ID
    
    # Store the structural motif hits as JSON
    motifs_data = Column(JSON, nullable=True)
    
    computed_at = Column(DateTime(timezone=True), server_default=func.now(), onupdate=func.now())

    def __repr__(self) -> str:
        return f"<ProteinMotif protein_id={self.protein_id} status={self.status}>"
