from sqlalchemy import Column, Integer, String, Text
from sqlalchemy.orm import relationship

from app.core.database import Base
from app.models.associations import protein_references


class Reference(Base):
    """A publication (PubMed / DOI) that can be linked to many proteins."""
    __tablename__ = "references"

    id = Column(Integer, primary_key=True, index=True)

    title = Column(Text, nullable=False)
    authors = Column(Text, nullable=True)
    journal = Column(String(255), nullable=True)
    year = Column(Integer, nullable=True)
    doi = Column(String(100), nullable=True, index=True)
    pubmed_id = Column(String(20), nullable=True, index=True)

    proteins = relationship("Protein", secondary=protein_references, back_populates="references")

    def __repr__(self) -> str:
        return f"<Reference {self.pubmed_id or self.doi}>"
