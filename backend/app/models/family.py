from sqlalchemy import Column, Integer, String, Text
from sqlalchemy.orm import relationship

from app.core.database import Base


class Family(Base):
    """
    Protein family, e.g. SVMP, PLA2, SVSP, 3FTx, CTL, CRISP, Disintegrins,
    Kunitz, LAAO, Hyaluronidase, NGF, Natriuretic Peptides.
    """
    __tablename__ = "families"

    id = Column(Integer, primary_key=True, index=True)
    name = Column(String(150), nullable=False, unique=True, index=True)
    code = Column(String(20), nullable=False, unique=True, index=True)  # short code, e.g. "SVMP"
    description = Column(Text, nullable=True)
    mechanism = Column(Text, nullable=True)

    proteins = relationship("Protein", back_populates="family")

    def __repr__(self) -> str:
        return f"<Family {self.code}>"
