"""Bring the historical Alembic schema up to the merged U5 application contract."""
from alembic import op
import sqlalchemy as sa

from app.alembic.catalog_u6 import LEGACY, validate_layout

revision = "d1f4a9c6e302"
down_revision = "3de82dbf4ebd"
branch_labels = None
depends_on = None

REQUIRED = {
    "exercises": ("exercises",), "famous": ("routinedata",),
    "history": ("nickname", "exercises"), "notification": ("ispopup", "content"),
    "user": ("created_at", "isMan"), "workout": ("routinedatas",),
}
UNIQUE = {
    "workout": ("user_email",), "history": ("user_email", "nickname"),
    "famous": ("user_email",), "exercises": ("user_email",), "version": ("version_num",),
}


def upgrade():
    conn = op.get_bind()
    quote = conn.dialect.identifier_preparer.quote
    tables = sorted(sa.inspect(conn).get_table_names(schema="public"))
    if tables:
        conn.exec_driver_sql("LOCK TABLE " + ", ".join('public.' + quote(t) for t in tables)
                             + " IN ACCESS EXCLUSIVE MODE")
    columns_before = validate_layout(conn, LEGACY)
    for table, columns in REQUIRED.items():
        for col in columns:
            if conn.exec_driver_sql(f"SELECT 1 FROM {quote(table)} WHERE {quote(col)} IS NULL LIMIT 1").first():
                raise RuntimeError(f"U6: incompatible null in {table}.{col}")
    for table, columns in UNIQUE.items():
        for col in columns:
            if conn.exec_driver_sql(f"SELECT 1 FROM {quote(table)} GROUP BY {quote(col)} "
                                    "HAVING count(*) > 1 LIMIT 1").first():
                raise RuntimeError(f"U6: duplicate key in {table}.{col}")
    if conn.exec_driver_sql("""
        SELECT 1 FROM exercises WHERE modified_number <> trunc(modified_number)
          OR NOT (modified_number BETWEEN -2147483648 AND 2147483647) LIMIT 1
    """).first():
        raise RuntimeError("U6: modified_number contains a value outside the integer contract")

    for table, col, sql_type, _, _ in columns_before:
        if table != "alembic_version" and sql_type.startswith("character varying("):
            op.alter_column(table, col, type_=sa.String())
    op.alter_column("exercises", "modified_number", type_=sa.Integer(),
                    postgresql_using="modified_number::integer")
    for table, columns in REQUIRED.items():
        for col in columns:
            op.alter_column(table, col, nullable=False)
    op.alter_column("user", "phone_number", nullable=True)
    op.alter_column("interview", "ip", nullable=True)
    op.create_primary_key("version_pkey", "version", ["version_num"])
    for table, columns in UNIQUE.items():
        if table != "version":
            for col in columns:
                op.create_index(f"ix_{table}_{col}", table, [col], unique=True)
    for table in tables:
        if table not in ("version", "alembic_version"):
            op.create_index(f"ix_{table}_id", table, ["id"])
    op.create_index("ix_user_username", "user", ["username"])
    op.create_index("ix_interview_user_email", "interview", ["user_email"])

    op.create_table(
        "push_intent",
        sa.Column("id", sa.Integer(), primary_key=True),
        sa.Column("kind", sa.String(), nullable=False),
        sa.Column("source_id", sa.Integer(), nullable=False),
        sa.Column("recipient_id", sa.Integer(), nullable=False),
        sa.Column("author_id", sa.Integer()),
        sa.Column("title", sa.Text(), nullable=False),
        sa.Column("body", sa.Text(), nullable=False),
        sa.Column("state", sa.String(), nullable=False),
        sa.Column("reason", sa.String()),
        sa.Column("eligible_at", sa.DateTime(timezone=True), nullable=False, server_default=sa.func.now()),
        sa.Column("publish_after", sa.DateTime(timezone=True), nullable=False, server_default=sa.func.now()),
        sa.Column("published_at", sa.DateTime(timezone=True)),
        sa.Column("expires_at", sa.DateTime(timezone=True)),
        sa.UniqueConstraint("kind", "source_id", "recipient_id"),
    )
    op.create_index("ix_push_due", "push_intent", ["state", "publish_after"])
    op.create_table(
        "push_attempt",
        sa.Column("intent_id", sa.Integer(), sa.ForeignKey("push_intent.id"), primary_key=True),
        sa.Column("slot", sa.Integer(), primary_key=True),
        sa.Column("reserved_at", sa.DateTime(timezone=True), nullable=False, server_default=sa.func.now()),
        sa.Column("outcome", sa.String(), nullable=False),
        sa.Column("observed_at", sa.DateTime(timezone=True)),
        sa.Column("reason", sa.String()),
        sa.CheckConstraint("slot BETWEEN 1 AND 3"),
    )


def downgrade():
    raise RuntimeError("Restore the verified pre-cutover PG12 backup and reconcile acknowledged writes")
