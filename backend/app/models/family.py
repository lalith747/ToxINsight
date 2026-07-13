from sqlalchemy import Column, Integer, String, Text, ForeignKey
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
    subgroups = relationship("FamilySubgroup", back_populates="family", cascade="all, delete-orphan")

    def __repr__(self) -> str:
        return f"<Family {self.code}>"


class FamilySubgroup(Base):
    """
    Family subgroup representing structural/pharmacological classifications 
    (e.g., PLA2 Group I, 3FTx short-chain, SVMP P-I).
    """
    __tablename__ = "family_subgroups"

    id = Column(Integer, primary_key=True, index=True)
    family_id = Column(Integer, ForeignKey("families.id"), nullable=False, index=True)
    name = Column(String(100), nullable=False, index=True)

    family = relationship("Family", back_populates="subgroups")
    proteins = relationship("Protein", back_populates="subgroup")

    def __repr__(self) -> str:
        return f"<FamilySubgroup {self.name}>"
