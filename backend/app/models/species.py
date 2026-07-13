from sqlalchemy import Column, Integer, String, Text, DateTime, func
from sqlalchemy.orm import relationship

from app.core.database import Base


class Species(Base):
    __tablename__ = "species"

    id = Column(Integer, primary_key=True, index=True)
    scientific_name = Column(String(150), nullable=False, unique=True, index=True)
    common_name = Column(String(150), nullable=True, index=True)
    taxonomy_id = Column(String(20), nullable=True, index=True)  # NCBI Taxonomy ID
    genus = Column(String(100), nullable=True, index=True)
    taxonomic_family = Column(String(100), nullable=True, index=True)  # taxonomic family, e.g. Viperidae, Elapidae
    habitat = Column(Text, nullable=True)
    image_url = Column(String(500), nullable=True)

    created_at = Column(DateTime(timezone=True), server_default=func.now())
    updated_at = Column(DateTime(timezone=True), onupdate=func.now())

    proteins = relationship("Protein", back_populates="species")

    def __repr__(self) -> str:
        return f"<Species {self.scientific_name}>"
