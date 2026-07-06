from sqlalchemy import Column, Float, ForeignKey, Integer
from sqlalchemy.orm import relationship

from app.core.database import Base


class ProteinProperty(Base):
    """
    One-to-one with Protein. Values are computed by the property module
    (Biopython) at ingest time, not entered manually.
    """
    __tablename__ = "properties"

    id = Column(Integer, primary_key=True, index=True)
    protein_id = Column(Integer, ForeignKey("proteins.id"), nullable=False, unique=True, index=True)

    molecular_weight = Column(Float, nullable=True)
    isoelectric_point = Column(Float, nullable=True)
    charge = Column(Float, nullable=True)
    gravy = Column(Float, nullable=True)
    instability_index = Column(Float, nullable=True)
    aliphatic_index = Column(Float, nullable=True)
    aromaticity = Column(Float, nullable=True)
    extinction_coefficient = Column(Float, nullable=True)

    protein = relationship("Protein", back_populates="properties")

    def __repr__(self) -> str:
        return f"<ProteinProperty for protein_id={self.protein_id}>"
