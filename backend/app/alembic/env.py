import os
from logging.config import fileConfig

from alembic import context
from test_safety import require_test_target, test_mode

if test_mode():
    require_test_target()

import sqlalchemy as sa
from app.db.session import engine
from app.alembic.catalog_u6 import CURRENT, LEGACY, check_namespaces, validate_layout

from app.db.models import Base

# this is the Alembic Config object, which provides
# access to the values within the .ini file in use.
config = context.config

# Interpret the config file for Python logging.
# This line sets up loggers basically.
fileConfig(config.config_file_name)

# add your model's MetaData object here
# for 'autogenerate' support
# from myapp import mymodel
# target_metadata = mymodel.Base.metadata
target_metadata = Base.metadata

# other values from the config, defined by the needs of env.py,
# can be acquired:
# my_important_option = config.get_main_option("my_important_option")
# ... etc.


def get_url():
    return os.getenv("DATABASE_URL")


def run_migrations_offline():
    """Run migrations in 'offline' mode.
    This configures the context with just a URL
    and not an Engine, though an Engine is acceptable
    here as well.  By skipping the Engine creation
    we don't even need a DBAPI to be available.
    Calls to context.execute() here emit the given string to the
    script output.
    """
    # url = config.get_main_option("sqlalchemy.url")
    url = get_url()
    context.configure(
        url=url,
        target_metadata=target_metadata,
        literal_binds=True,
        dialect_opts={"paramstyle": "named"},
    )

    with context.begin_transaction():
        context.run_migrations()


def require_forward_step(*, step, **kwargs):
    if not step.is_upgrade or step.is_stamp:
        raise RuntimeError("U6: downgrade or stamp refused; preserve snapshot and reconcile writes")


def run_migrations_online():
    """Run migrations in 'online' mode.
    In this scenario we need to create an Engine
    and associate a connection with the context.
    """
    with engine.begin() as connection:
        connection.exec_driver_sql("SELECT pg_advisory_xact_lock(704611928516)")
        if connection.exec_driver_sql("SELECT current_schema()").scalar_one() != "public":
            raise RuntimeError("U6: expected application schema public")
        check_namespaces(connection)
        objects = set(connection.exec_driver_sql("""
            SELECT n.nspname, c.relname FROM pg_class c
            JOIN pg_namespace n ON n.oid=c.relnamespace
            WHERE n.nspname !~ '^pg_' AND n.nspname <> 'information_schema'
              AND c.relkind IN ('r','p','v','m','S','f')
        """).all())
        if objects:
            if ("public", "alembic_version") not in objects:
                raise RuntimeError("U6: populated unversioned database requires reviewed adoption")
            revisions = connection.execute(sa.text(
                "SELECT version_num FROM public.alembic_version"
            )).scalars().all()
            if revisions not in ([LEGACY], [CURRENT]):
                raise RuntimeError("U6: unrecognized or partial migration history; preserve database")
            validate_layout(connection, revisions[0])
        context.configure(connection=connection, target_metadata=target_metadata,
                          on_version_apply=require_forward_step)
        # Alembic can purge its version table before computing any migration
        # step. A per-step callback cannot veto a zero-step stamp to base.
        if context.get_context().opts.get("purge"):
            raise RuntimeError("U6: purging revision history is prohibited")
        with context.begin_transaction():
            context.run_migrations()


if context.is_offline_mode():
    run_migrations_offline()
else:
    run_migrations_online()
