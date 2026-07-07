from datetime import datetime, timezone
from sqlalchemy import Column, Integer, String, Float, ForeignKey, DateTime
from sqlalchemy.orm import relationship
from app.core.database import Base

class ProteinLigand(Base):
    __tablename__ = "protein_ligands"

    id = Column(Integer, primary_key=True, index=True)
    protein_id = Column(Integer, ForeignKey("proteins.id", ondelete="CASCADE"), nullable=False)
    monomer_id = Column(String, nullable=False, index=True)
    smiles = Column(String, nullable=True)
    affinity_type = Column(String, nullable=False)
    affinity_value = Column(Float, nullable=False)
    affinity_unit = Column(String, default="nM", nullable=False)
    fetched_at = Column(DateTime(timezone=True), default=lambda: datetime.now(timezone.utc))
    status = Column(String, default="cached")

    protein = relationship("Protein", backref="ligands")
