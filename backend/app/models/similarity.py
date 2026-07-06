from sqlalchemy import Column, Float, ForeignKey, Integer
from app.core.database import Base

class ProteinSimilarity(Base):
    __tablename__ = "protein_similarities"

    id = Column(Integer, primary_key=True, index=True)
    protein_a_id = Column(Integer, ForeignKey("proteins.id", ondelete="CASCADE"), nullable=False, index=True)
    protein_b_id = Column(Integer, ForeignKey("proteins.id", ondelete="CASCADE"), nullable=False, index=True)
    
    # Percentage identity (0.0 to 100.0)
    sequence_identity = Column(Float, nullable=False, index=True)

    def __repr__(self) -> str:
        return f"<ProteinSimilarity A={self.protein_a_id} B={self.protein_b_id} ID={self.sequence_identity}%>"
