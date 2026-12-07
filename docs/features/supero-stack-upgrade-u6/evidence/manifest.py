"""Inspect a guarded run through the same DBAPI target as the application."""
import hashlib
import json

from psycopg2 import sql
from app.db.session import engine

conn = engine.raw_connection()
cur = conn.cursor()
cur.execute("SET TRANSACTION ISOLATION LEVEL REPEATABLE READ, READ ONLY")
cur.execute("SHOW TimeZone")
server_timezone = cur.fetchone()[0]
cur.execute("""
    SET LOCAL TIME ZONE 'UTC'; SET LOCAL DateStyle='ISO, YMD';
    SET LOCAL bytea_output='hex'; SET LOCAL extra_float_digits=3""")


def rows(statement, args=None):
    cur.execute(statement, args)
    return sorted(cur.fetchall(), key=lambda r: json.dumps(r, ensure_ascii=False, default=str))


public = "n.nspname !~ '^pg_' AND n.nspname <> 'information_schema'"
relations = f"pg_class c JOIN pg_namespace n ON n.oid=c.relnamespace WHERE {public}"
tables = rows(f"SELECT n.nspname,c.relname FROM {relations} AND c.relkind IN ('r','p')")
manifest = {"tables": {}, "sequences": {}, "timezone": server_timezone}
for schema, table in tables:
    qualified = sql.Identifier(schema, table)
    query = sql.SQL('SELECT row_to_json(t)::text AS v FROM {} t ORDER BY (row_to_json(t)::text) COLLATE "C"')
    stream = conn.cursor(name="rows")
    stream.execute(query.format(qualified))
    digest = hashlib.sha256()
    count = 0
    for (row,) in stream:
        data = row.encode()
        digest.update(len(data).to_bytes(8, "big"))
        digest.update(data)
        count += 1
    stream.close()
    manifest["tables"][f"{schema}.{table}"] = [count, digest.hexdigest()]
for schema, seq in rows(f"SELECT n.nspname,c.relname FROM {relations} AND c.relkind='S'"):
    manifest["sequences"][f"{schema}.{seq}"] = rows(
        sql.SQL("SELECT last_value,is_called FROM {}").format(sql.Identifier(schema, seq)))[0]

manifest["columns"] = rows(f"""
    SELECT n.nspname,c.relname,a.attname,format_type(a.atttypid,a.atttypmod),a.attnotnull,
           pg_get_expr(d.adbin,d.adrelid),coll.collname
    FROM pg_class c JOIN pg_namespace n ON c.relnamespace=n.oid
    JOIN pg_attribute a ON a.attrelid=c.oid AND a.attnum>0 AND NOT a.attisdropped
    LEFT JOIN pg_attrdef d ON d.adrelid=c.oid AND d.adnum=a.attnum
    LEFT JOIN pg_collation coll ON a.attcollation=coll.oid
    WHERE {public} AND c.relkind IN ('r','p')""")
manifest["constraints"] = rows(f"""
    SELECT n.nspname,c.relname,k.conname,k.contype,pg_get_constraintdef(k.oid),k.convalidated
    FROM pg_constraint k JOIN pg_class c ON k.conrelid=c.oid JOIN pg_namespace n ON n.oid=c.relnamespace
    WHERE {public} AND k.contype IN ('p','u','f','c','x')""")
manifest["indexes"] = rows("SELECT schemaname,tablename,indexname,indexdef FROM pg_indexes "
                           "WHERE schemaname !~ '^pg_' AND schemaname <> 'information_schema'")
manifest["persistence"] = rows(f"SELECT n.nspname,c.relname,c.relkind,c.relpersistence FROM {relations} "
                                "AND c.relkind IN ('r','p','S','i')")
manifest["owners"] = rows(f"SELECT n.nspname,c.relname,pg_get_userbyid(c.relowner) FROM {relations} "
                          "AND c.relkind IN ('r','p','S')")
manifest["sequence_options"] = rows(f"""
    SELECT n.nspname,c.relname,format_type(s.seqtypid,NULL),s.seqstart,s.seqincrement,s.seqmin,s.seqmax,
           s.seqcache,s.seqcycle, nt.nspname,t.relname,a.attname
    FROM pg_sequence s JOIN pg_class c ON c.oid=s.seqrelid JOIN pg_namespace n ON n.oid=c.relnamespace
    LEFT JOIN pg_depend d ON d.classid='pg_class'::regclass AND d.objid=c.oid AND d.deptype IN ('a','i')
    LEFT JOIN pg_class t ON t.oid=d.refobjid LEFT JOIN pg_namespace nt ON nt.oid=t.relnamespace
    LEFT JOIN pg_attribute a ON a.attrelid=t.oid AND a.attnum=d.refobjsubid WHERE {public}""")
manifest["database"] = rows("SELECT pg_get_userbyid(datdba),pg_encoding_to_char(encoding),datcollate,datctype,"
                            "datconnlimit,datallowconn,current_setting('timezone') FROM pg_database "
                            "WHERE datname=current_database()")
manifest["schema_owners"] = rows(f"SELECT n.nspname,pg_get_userbyid(n.nspowner) FROM pg_namespace n WHERE {public}")
manifest["extensions"] = rows("SELECT extname,extversion,extnamespace::regnamespace::text FROM pg_extension")
manifest["role_attributes"] = rows("""SELECT rolname,rolsuper,rolinherit,rolcreaterole,rolcreatedb,
    rolcanlogin,rolreplication,rolbypassrls,rolconnlimit,rolvaliduntil::text,rolconfig
    FROM pg_roles WHERE rolname !~ '^pg_' AND rolname <> 'u6_restore_admin'""")
manifest["membership"] = rows("""SELECT r.rolname,m.rolname,am.admin_option FROM pg_auth_members am
    JOIN pg_roles r ON r.oid=am.roleid JOIN pg_roles m ON m.oid=am.member
    WHERE m.rolname !~ '^pg_' AND m.rolname <> 'u6_restore_admin'""")
manifest["database_settings"] = rows("""SELECT coalesce(r.rolname,'PUBLIC'),s.setconfig
    FROM pg_db_role_setting s LEFT JOIN pg_roles r ON s.setrole=r.oid
    WHERE s.setdatabase=(SELECT oid FROM pg_database WHERE datname=current_database())""")
# PG17 added table MAINTAIN. Compare every PG12 privilege including explicit
# owner revocations; only the new intrinsic owner grant is version-specific.
manifest["acl"] = rows(f"""
    WITH objects(kind,object,owner,acl) AS (
      SELECT 'database','(database)',datdba,coalesce(datacl,acldefault('d',datdba))
      FROM pg_database WHERE datname=current_database()
      UNION ALL SELECT 'schema',n.nspname,n.nspowner,coalesce(n.nspacl,acldefault('n',n.nspowner))
      FROM pg_namespace n WHERE {public}
      UNION ALL SELECT c.relkind::text,n.nspname||'.'||c.relname,c.relowner,
          coalesce(c.relacl,acldefault(CASE WHEN c.relkind='S' THEN 's' ELSE 'r' END::"char",c.relowner))
      FROM {relations} AND c.relkind IN ('r','p','S')
    ) SELECT kind, object, CASE WHEN a.grantee=0 THEN 'PUBLIC' ELSE pg_get_userbyid(a.grantee) END,
        pg_get_userbyid(a.grantor),a.privilege_type,a.is_grantable
      FROM objects CROSS JOIN LATERAL aclexplode(acl) a WHERE NOT (a.grantee=owner AND a.privilege_type='MAINTAIN')""")
print(json.dumps(manifest, sort_keys=True, ensure_ascii=False))
conn.rollback()
conn.close()
