"""
Pure association tables (many-to-many links) live here, separate from the
entity models they connect, so it's obvious at a glance which tables are
join tables versus real entities.
"""

from sqlalchemy import Column, ForeignKey, Integer, Table

from app.core.database import Base

protein_references = Table(
    "protein_references",
    Base.metadata,
    Column("protein_id", Integer, ForeignKey("proteins.id"), primary_key=True),
    Column("reference_id", Integer, ForeignKey("references.id"), primary_key=True),
)
