"""
Import every model here. Alembic's env.py imports this package so that
Base.metadata is aware of all tables when autogenerating migrations.
Add new models to this list as you create them.
"""

from app.models.species import Species
from app.models.family import Family
from app.models.protein import Protein
from app.models.structure import Structure, StructureSource
from app.models.property import ProteinProperty
from app.models.go_term import GoTerm
from app.models.reference import Reference
from app.models.download import Download, FileType
from app.models.associations import protein_references
from app.models.similarity import ProteinSimilarity
from app.models.analysis import ProteinPocket, ProteinMotif
from app.models.interaction import ProteinInteraction
from app.models.binding import ProteinLigand
from app.models.msa import MSAJob

__all__ = [
    "Species",
    "Family",
    "Protein",
    "Structure",
    "StructureSource",
    "ProteinProperty",
    "GoTerm",
    "Reference",
    "Download",
    "FileType",
    "protein_references",
    "ProteinSimilarity",
    "ProteinPocket",
    "ProteinMotif",
    "ProteinInteraction",
    "ProteinLigand",
    "MSAJob",
]
