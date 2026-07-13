from sqlalchemy import Boolean, Column, ForeignKey, Integer, String, Text, DateTime, func
from sqlalchemy.orm import relationship

from app.core.database import Base
from app.models.associations import protein_references


class Protein(Base):
    """
    Core protein record. Everything else (structures, properties,
    annotations, references) hangs off this table via foreign keys.
    """
    __tablename__ = "proteins"

    id = Column(Integer, primary_key=True, index=True)

    # Identity
    uniprot_id = Column(String(20), nullable=False, unique=True, index=True)
    name = Column(String(255), nullable=False, index=True)
    reviewed = Column(Boolean, default=False, nullable=False)

    # Relations
    species_id = Column(Integer, ForeignKey("species.id"), nullable=False, index=True)
    family_id = Column(Integer, ForeignKey("families.id"), nullable=False, index=True)
    subgroup_id = Column(Integer, ForeignKey("family_subgroups.id"), nullable=True, index=True)

    # Sequence
    sequence = Column(Text, nullable=False)
    length = Column(Integer, nullable=False)
    signal_peptide = Column(String(50), nullable=True)  # e.g. "1-22" residue range
    domains = Column(Text, nullable=True)

    # Functional annotation
    function = Column(Text, nullable=True)
    mechanism = Column(Text, nullable=True)
    target = Column(Text, nullable=True)
    disease_association = Column(Text, nullable=True)
    keywords = Column(Text, nullable=True)  # comma-separated for now

    created_at = Column(DateTime(timezone=True), server_default=func.now())
    updated_at = Column(DateTime(timezone=True), onupdate=func.now())

    # --- Relationships ---
    species = relationship("Species", back_populates="proteins")
    family = relationship("Family", back_populates="proteins")
    subgroup = relationship("FamilySubgroup", back_populates="proteins")
    aliases = relationship("ProteinAlias", back_populates="protein", cascade="all, delete-orphan")
    structures = relationship("Structure", back_populates="protein", cascade="all, delete-orphan")
    properties = relationship("ProteinProperty", back_populates="protein", uselist=False, cascade="all, delete-orphan")
    go_terms = relationship("GoTerm", back_populates="protein", cascade="all, delete-orphan")
    downloads = relationship("Download", back_populates="protein", cascade="all, delete-orphan")
    references = relationship("Reference", secondary=protein_references, back_populates="proteins")

    def __repr__(self) -> str:
        return f"<Protein {self.uniprot_id}>"


class ProteinAlias(Base):
    """
    Alternative common names for toxins (e.g. 'cobrotoxin').
    """
    __tablename__ = "protein_aliases"

    id = Column(Integer, primary_key=True, index=True)
    protein_id = Column(Integer, ForeignKey("proteins.id"), nullable=False, index=True)
    name = Column(String(255), nullable=False, index=True)

    protein = relationship("Protein", back_populates="aliases")

    def __repr__(self) -> str:
        return f"<ProteinAlias {self.name}>"
