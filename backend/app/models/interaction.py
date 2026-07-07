from sqlalchemy import Column, Integer, String, DateTime, ForeignKey
from sqlalchemy.sql import func
from app.core.database import Base

class ProteinInteraction(Base):
    __tablename__ = "protein_interactions"

    id = Column(Integer, primary_key=True, index=True)
    protein_id = Column(Integer, ForeignKey("proteins.id", ondelete="CASCADE"), nullable=False)
    
    partner_string_id = Column(String, nullable=False)
    partner_name = Column(String, nullable=False)
    
    combined_score = Column(Integer, nullable=False)
    experimental_score = Column(Integer, nullable=True)
    database_score = Column(Integer, nullable=True)
    textmining_score = Column(Integer, nullable=True)
    
    status = Column(String, nullable=False, default="cached")  # cached, pending, failed
    fetched_at = Column(DateTime(timezone=True), server_default=func.now(), onupdate=func.now())

    def __repr__(self) -> str:
        return f"<ProteinInteraction protein_id={self.protein_id} partner={self.partner_name} score={self.combined_score}>"
