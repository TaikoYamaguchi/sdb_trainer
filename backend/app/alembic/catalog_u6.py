"""Frozen physical layouts for U6 Alembic admission."""
import hashlib
import json

import sqlalchemy as sa

# Derived from an empty database upgraded through the unmodified 21 revisions.
# Physical column order, OIDs, owners, role grants and row values may vary.
LEGACY_SCHEMA_SHA256 = "5cf27c592e939b369c99655cca83b727b53d18032066554cda83f54b23d05c53"
COLUMNS = """
    SELECT c.relname, a.attname, format_type(a.atttypid,a.atttypmod), a.attnotnull,
           pg_get_expr(d.adbin,d.adrelid)
    FROM pg_class c JOIN pg_namespace n ON n.oid=c.relnamespace
    JOIN pg_attribute a ON a.attrelid=c.oid AND a.attnum>0 AND NOT a.attisdropped
    LEFT JOIN pg_attrdef d ON d.adrelid=c.oid AND d.adnum=a.attnum
    WHERE n.nspname='public' AND c.relkind IN ('r','p')
"""
KEYS = """
    SELECT c.relname, con.contype, pg_get_constraintdef(con.oid)
    FROM pg_constraint con JOIN pg_class c ON c.oid=con.conrelid
    JOIN pg_namespace n ON n.oid=c.relnamespace
    WHERE n.nspname='public' AND con.contype IN ('p','u','f','c','x')
"""
INDEXES = "SELECT tablename,indexname,indexdef FROM pg_indexes WHERE schemaname='public'"


LEGACY = "3de82dbf4ebd"
CURRENT = "d1f4a9c6e302"
CURRENT_SCHEMA_SHA256 = "2fb79e1b3fccbd5d674070110af54faf12c5cc1bb0b0bef282d483e6a9777602"
HISTORIC_TABLES = {
    "alembic_version", "user", "version", "workout", "history", "exercises",
    "famous", "notification", "interview", "comment", "temporaryImage", "temporaryVideo",
}


def validate_layout(conn, revision):
    expected_tables = HISTORIC_TABLES | ({"push_intent", "push_attempt"} if revision == CURRENT else set())
    tables = set(sa.inspect(conn).get_table_names(schema="public"))
    if tables != expected_tables:
        raise RuntimeError(f"U6: unexpected application tables missing={sorted(expected_tables-tables)} "
                           f"extra={sorted(tables-expected_tables)}")
    # The two qualified layouts contain only ordinary application tables,
    # their indexes and owned serial sequences. Extensions have separate ownership.
    objects = conn.exec_driver_sql("""
        SELECT c.relname FROM pg_class c JOIN pg_namespace n ON n.oid=c.relnamespace
        WHERE n.nspname='public' AND (c.relpersistence<>'p' OR NOT (
          c.relkind IN ('r','i') OR (c.relkind='S' AND EXISTS (
              SELECT 1 FROM pg_depend d WHERE d.classid='pg_class'::regclass
              AND d.objid=c.oid AND d.refclassid='pg_class'::regclass AND d.deptype='a'))))
        UNION ALL SELECT tgname FROM pg_trigger t JOIN pg_class c ON c.oid=t.tgrelid
           JOIN pg_namespace n ON n.oid=c.relnamespace WHERE n.nspname='public' AND NOT t.tgisinternal
        UNION ALL SELECT policyname FROM pg_policies WHERE schemaname='public'
    """).scalars().all()
    if objects:
        raise RuntimeError(f"U6: unrecognized application objects {sorted(objects)}")
    serials = set(conn.exec_driver_sql("""
        SELECT c.relname, n.nspname, t.relname, a.attname, d.deptype, format_type(s.seqtypid,NULL),
               s.seqstart, s.seqincrement, s.seqmin, s.seqmax, s.seqcache, s.seqcycle
        FROM pg_sequence s JOIN pg_class c ON c.oid=s.seqrelid
        LEFT JOIN pg_depend d ON d.classid='pg_class'::regclass AND d.objid=c.oid
             AND d.refclassid='pg_class'::regclass AND d.deptype IN ('a','i')
        LEFT JOIN pg_class t ON t.oid=d.refobjid LEFT JOIN pg_namespace n ON n.oid=t.relnamespace
        LEFT JOIN pg_attribute a ON a.attrelid=t.oid AND a.attnum=d.refobjsubid
        WHERE c.relnamespace='public'::regnamespace
    """).all())
    id_tables = expected_tables - {"alembic_version", "version", "push_attempt"}
    expected_serials = {(table + "_id_seq", "public", table, "id", "a", "integer",
                         1, 1, 1, 2147483647, 1, False) for table in id_tables}
    if serials != expected_serials:
        raise RuntimeError("U6: unrecognized sequence ownership or parameters")
    parts = [sorted([list(r) for r in conn.exec_driver_sql(q)]) for q in (COLUMNS, KEYS, INDEXES)]
    fingerprint = hashlib.sha256(json.dumps(parts, separators=(",", ":")).encode()).hexdigest()
    wanted = CURRENT_SCHEMA_SHA256 if revision == CURRENT else LEGACY_SCHEMA_SHA256
    if fingerprint != wanted:
        raise RuntimeError(f"U6: unexpected application catalog {fingerprint}; preserve and inspect")
    return parts[0]


def check_namespaces(conn):
    schemas = conn.exec_driver_sql("""
        SELECT nspname FROM pg_namespace WHERE nspname !~ '^pg_'
          AND nspname NOT IN ('public','information_schema')
    """).scalars().all()
    if schemas:
        raise RuntimeError(f"U6: unrecognized application schemas {sorted(schemas)}")
    extensions = set(conn.exec_driver_sql("""
        SELECT extname,extversion,extnamespace::regnamespace::text FROM pg_extension
    """).all())
    if extensions - {("plpgsql","1.0","pg_catalog"),("uuid-ossp","1.1","public")}:
        raise RuntimeError("U6: unqualified extension inventory")
    # Reject namespace-owned objects besides tables/indexes/sequences, their
    # internally dependent objects, constraints, and qualified extension members.
    unexpected = conn.exec_driver_sql("""
        SELECT pg_describe_object(d.classid,d.objid,d.objsubid) FROM pg_depend d
        WHERE d.refclassid='pg_namespace'::regclass AND d.refobjid='public'::regnamespace
          AND d.classid NOT IN ('pg_class'::regclass,'pg_constraint'::regclass,'pg_extension'::regclass)
          AND NOT EXISTS (SELECT 1 FROM pg_depend x WHERE x.classid=d.classid
              AND x.objid=d.objid AND x.deptype IN ('e','i'))
    """).scalars().all()
    if unexpected:
        raise RuntimeError(f"U6: unrecognized schema objects {unexpected}")
