"""create core tables

Revision ID: 0002_create_core_tables
Revises: 0001_initial_placeholder
Create Date: 2026-06-11
"""

from alembic import op

from app.core.database import Base
from app.shared import models  # noqa: F401

revision = "0002_create_core_tables"
down_revision = "0001_initial_placeholder"
branch_labels = None
depends_on = None


def upgrade() -> None:
    Base.metadata.create_all(bind=op.get_bind())


def downgrade() -> None:
    Base.metadata.drop_all(bind=op.get_bind())
