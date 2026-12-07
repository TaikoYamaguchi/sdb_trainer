"""Compare the actual Alembic-built schema before FastAPI can create any tables."""
import json
import sys
import sqlalchemy as sa
from app.db.models import Base
from app.db.session import engine

assert "app.main" not in sys.modules
inspector = sa.inspect(engine)
assert set(inspector.get_table_names()) == set(Base.metadata.tables) | {"alembic_version"}
for name, table in Base.metadata.tables.items():
    actual = {c["name"]: c for c in inspector.get_columns(name)}
    assert set(actual) == set(table.columns.keys()), name
    assert {k: v["nullable"] for k,v in actual.items()} == {c.name: c.nullable for c in table.c}, name
    assert inspector.get_pk_constraint(name)["constrained_columns"] == [c.name for c in table.primary_key], name
    keys = {tuple(k["column_names"]) for k in inspector.get_unique_constraints(name)}
    keys.update(tuple(k["column_names"]) for k in inspector.get_indexes(name) if k["unique"])
    wanted = {tuple(c.name for c in k.columns) for k in table.constraints if isinstance(k, sa.UniqueConstraint)}
    wanted.update(tuple(c.name for c in k.columns) for k in table.indexes if k.unique)
    assert keys == wanted, (name, keys, wanted)
    fks = {(tuple(k["constrained_columns"]), k["referred_table"], tuple(k["referred_columns"]))
           for k in inspector.get_foreign_keys(name)}
    assert fks == {(tuple(c.parent.name for c in k.elements), k.referred_table.name,
                    tuple(c.column.name for c in k.elements)) for k in table.foreign_key_constraints}
assert len(inspector.get_check_constraints("push_attempt")) == 1
assert {x["name"] for x in inspector.get_indexes("push_intent")} == {"ix_push_due","push_intent_kind_source_id_recipient_id_key"}
with engine.connect() as conn:
    assert conn.exec_driver_sql("SELECT version_num FROM alembic_version").scalar_one() == "d1f4a9c6e302"
print(json.dumps({"model_tables":len(Base.metadata.tables),"PK_FK_unique_nullability":"matched","app_main_imported":False}))
