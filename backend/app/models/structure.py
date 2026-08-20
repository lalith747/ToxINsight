import enum

from sqlalchemy import Column, Enum, Float, ForeignKey, Integer, String, DateTime, func
from sqlalchemy.orm import relationship

from app.core.database import Base


class StructureSource(str, enum.Enum):
    EXPERIMENTAL = "experimental"
    ALPHAFOLD = "alphafold"
    ESMFOLD = "esmfold"


class Structure(Base):
    """
    One protein can have multiple structures (e.g. several PDB entries,
    or one AlphaFold model). `source` distinguishes experimental vs predicted.
    """
    __tablename__ = "structures"

    id = Column(Integer, primary_key=True, index=True)
    protein_id = Column(Integer, ForeignKey("proteins.id"), nullable=False, index=True)

    source = Column(Enum(StructureSource), nullable=False, index=True)

    # Experimental (RCSB PDB / PDBe) fields
    pdb_id = Column(String(10), nullable=True, index=True)
    method = Column(String(100), nullable=True)  # e.g. X-ray diffraction, Cryo-EM
    resolution = Column(Float, nullable=True)
    chains = Column(String(50), nullable=True)
    ligands = Column(String(255), nullable=True)

    # AlphaFold fields
    plddt = Column(Float, nullable=True)
    ptm = Column(Float, nullable=True)
    iptm = Column(Float, nullable=True)

    file_path = Column(String(500), nullable=True)  # local or object-storage path to the structure file

    created_at = Column(DateTime(timezone=True), server_default=func.now())

    protein = relationship("Protein", back_populates="structures")

    def __repr__(self) -> str:
        return f"<Structure {self.pdb_id or 'AlphaFold'} for protein_id={self.protein_id}>"
