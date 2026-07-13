"""taxonomy_indexes

Revision ID: e27ef2f3d222
Revises: c8d14d44bef8
Create Date: 2026-07-09 16:37:24.921465

"""
from typing import Sequence, Union

from alembic import op
import sqlalchemy as sa


# revision identifiers, used by Alembic.
revision: str = 'e27ef2f3d222'
down_revision: Union[str, None] = 'c8d14d44bef8'
branch_labels: Union[str, Sequence[str], None] = None
depends_on: Union[str, Sequence[str], None] = None


def upgrade() -> None:
    # Ensure pg_trgm is enabled
    op.execute("CREATE EXTENSION IF NOT EXISTS pg_trgm;")

    # Standard b-tree indexes
    op.create_index(op.f('ix_species_genus'), 'species', ['genus'], unique=False)
    op.create_index(op.f('ix_species_taxonomic_family'), 'species', ['taxonomic_family'], unique=False)
    
    # GIN trigram indexes for fuzzy searching
    op.execute("CREATE INDEX ix_species_taxonomic_family_trgm ON species USING gin (taxonomic_family gin_trgm_ops);")
    op.execute("CREATE INDEX ix_species_genus_trgm ON species USING gin (genus gin_trgm_ops);")


def downgrade() -> None:
    # Drop GIN indexes
    op.execute("DROP INDEX IF EXISTS ix_species_genus_trgm;")
    op.execute("DROP INDEX IF EXISTS ix_species_taxonomic_family_trgm;")
    
    # Drop standard b-tree indexes
    op.drop_index(op.f('ix_species_taxonomic_family'), table_name='species')
    op.drop_index(op.f('ix_species_genus'), table_name='species')
