from sqlalchemy import Column, ForeignKey, Integer, String
from sqlalchemy.orm import relationship

from app.core.database import Base


class GoTerm(Base):
    """Gene Ontology term attached to a protein (one protein -> many terms)."""
    __tablename__ = "go_terms"

    id = Column(Integer, primary_key=True, index=True)
    protein_id = Column(Integer, ForeignKey("proteins.id"), nullable=False, index=True)

    go_id = Column(String(20), nullable=False, index=True)  # e.g. GO:0004866
    term = Column(String(255), nullable=False)
    category = Column(String(50), nullable=True)  # biological_process / molecular_function / cellular_component

    protein = relationship("Protein", back_populates="go_terms")

    def __repr__(self) -> str:
        return f"<GoTerm {self.go_id}>"
