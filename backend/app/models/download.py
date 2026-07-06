import enum

from sqlalchemy import Column, Enum, ForeignKey, Integer, String, DateTime, func
from sqlalchemy.orm import relationship

from app.core.database import Base


class FileType(str, enum.Enum):
    CSV = "csv"
    JSON = "json"
    FASTA = "fasta"
    PDB = "pdb"


class Download(Base):
    """
    Record of a downloadable file generated for a protein (or, in future,
    a whole family/species export). protein_id is nullable to allow
    bulk/family-level exports later without schema changes.
    """
    __tablename__ = "downloads"

    id = Column(Integer, primary_key=True, index=True)
    protein_id = Column(Integer, ForeignKey("proteins.id"), nullable=True, index=True)

    file_type = Column(Enum(FileType), nullable=False)
    file_path = Column(String(500), nullable=False)

    created_at = Column(DateTime(timezone=True), server_default=func.now())

    protein = relationship("Protein", back_populates="downloads")

    def __repr__(self) -> str:
        return f"<Download {self.file_type} for protein_id={self.protein_id}>"
