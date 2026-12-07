"""Run the PG12/19 rehearsal on newly allocated, internal Colima resources only."""
import argparse
from dataclasses import dataclass, replace
import hashlib
import ipaddress
import json
import os
from pathlib import Path
import re
import secrets
import shutil
import subprocess
import sys
import time

import u0_baseline as baseline

ROOT = baseline.ROOT
FEATURE = ROOT / "docs/features/supero-stack-upgrade-u6"
PG12 = baseline.POSTGRES_IMAGE
PG19 = "postgres:19.0@sha256:4ea94de574c17f0372722806c949757050fbb1cd7648410fe45d6bba275cc00e"
APP = "supero_test"
ADMIN = "u6_restore_admin"
PASSWORD = "synthetic_only"
LABEL = "supero.u6.run"


def docker(*args, data=None, check=True):
    # All calls use the verified local context, including read-only inspections.
    proc = subprocess.run([*baseline.DOCKER, *args], input=b"" if data is None else data, capture_output=True,
                          env=baseline.ENV, cwd=ROOT)
    if check and proc.returncode:
        message = proc.stderr.decode(errors="replace")[-1800:]
        raise RuntimeError(f"{args[0]} failed ({proc.returncode}): {message}")
    return proc


def target(token, host, name):
    if (not re.fullmatch(r"[0-9a-f]{12}", token) or
            host != f"supero-test-db-{token}" or name != f"supero_upgrade_test_{token}"):
        raise ValueError("U6: unexpected database target")


def ownership(obj, token):
    labels = obj.get("Labels", obj.get("Config", {}).get("Labels")) or {}
    if labels.get(LABEL) != token:
        raise ValueError("U6: resource ownership mismatch")


def negatives():
    baseline.command([sys.executable, str(ROOT / "scripts/u0_negative.py")])
    token = "012345abcdef"
    host, name = f"supero-test-db-{token}", f"supero_upgrade_test_{token}"
    for args in [(token, "localhost", name), (token, host, "postgres"), ("wrong", host, name)]:
        try:
            target(*args)
        except ValueError:
            continue
        raise AssertionError("unsafe target accepted")
    try:
        ownership({"Labels": {LABEL: "other"}}, token)
    except ValueError:
        pass
    else:
        raise AssertionError("unowned resource accepted")
    # Execute the real Alembic env bootstrap with a sentinel module and no
    # SQLAlchemy or DBAPI import. Wrong DSN must fail before touching either.
    env = dict(baseline.ENV, PYTHONPATH=str(ROOT / "backend"), SUPERO_TEST_MODE="1",
               SUPERO_TEST_RUN_ID=token, DATABASE_URL="postgresql://localhost/postgres")
    code = """import sys,runpy,types
from test_safety import UnsafeTestTarget
sys.modules['alembic']=types.SimpleNamespace(context=None)
try: runpy.run_path('backend/app/alembic/env.py')
except UnsafeTestTarget: pass
else: raise AssertionError('Alembic accepted external target')
assert not {'sqlalchemy','psycopg2','app.main','pytest'}.intersection(sys.modules)
"""
    baseline.command([sys.executable, "-c", code], env=env)
    sentinel = Cluster(PG12, "unused")
    try:
        restore(sentinel, PG19, Backup(sentinel.token, sentinel.volume, b"", b"", {}))
    except ValueError as error:
        assert "distinct" in str(error)
    else:
        raise AssertionError("source accepted as restore destination")
    print("G0: existing 58 and six U6 preconnection rejections passed", flush=True)


class Cluster:
    def __init__(self, image, runner_image, *, restore=False):
        self.token = secrets.token_hex(6)
        self.prefix = "supero_u6_" + self.token
        self.host = "supero-test-db-" + self.token
        self.db = "supero_upgrade_test_" + self.token
        self.server = self.prefix + "_db"
        self.runner = self.prefix + "_runner"
        self.network = self.prefix + "_net"
        self.volume = self.prefix + "_data"
        self.image = image
        self.runner_image = runner_image
        self.admin = ADMIN if restore else APP
        # The official image creates this isolated maintenance DB at initdb.
        # Only the restore bootstrap uses it to allocate the actual mapped DB.
        self.bootstrap_token = secrets.token_hex(6) if restore else self.token
        self.bootstrap_db = "supero_upgrade_test_" + self.bootstrap_token
        self.mount = "/var/lib/postgresql" if image == PG19 else "/var/lib/postgresql/data"
        self.fenced = False
        self.label = LABEL + "=" + self.token

    def start(self):
        for kind, name in (("network", self.network), ("volume", self.volume),
                           ("container", self.server), ("container", self.runner)):
            if baseline.inspect(kind, name) is not None:
                raise RuntimeError("U6: allocated resource already exists")
        docker("network", "create", "--internal", "--label", self.label, self.network)
        docker("volume", "create", "--label", self.label, self.volume)
        self.verify(False)
        docker("run", "-d", "--name", self.server, "--label", self.label,
               "--network", self.network, "--network-alias", self.host,
               "--mount", f"type=volume,source={self.volume},target={self.mount}",
               "-e", f"POSTGRES_USER={self.admin}", "-e", f"POSTGRES_PASSWORD={PASSWORD}",
               "-e", f"POSTGRES_DB={self.bootstrap_db}", "-e", "POSTGRES_INITDB_ARGS=--locale=C --encoding=UTF8",
               self.image)
        self.verify()
        for _ in range(90):
            if docker("exec", self.server, "pg_isready", "-h", "127.0.0.1", "-U", self.admin,
                      "-d", self.bootstrap_db, check=False).returncode == 0:
                if self.admin == ADMIN:
                    self.create_restore_database()
                return
            time.sleep(0.3)
        raise RuntimeError("isolated server startup timed out")

    def create_restore_database(self):
        self.verify()
        if (self.admin != ADMIN or self.bootstrap_db == self.db or
                not re.fullmatch(r"supero_upgrade_test_[a-f0-9]{12}", self.bootstrap_db) or
                self.bootstrap_db != "supero_upgrade_test_" + self.bootstrap_token):
            raise ValueError("U6: unexpected maintenance DB")
        # New cluster, exact owned server/socket and generated maintenance name.
        # CREATE without IF NOT EXISTS also rejects a competing allocation.
        result = docker("exec","-i",self.server,"psql","-XqAt","-v","ON_ERROR_STOP=1",
                        "-U",ADMIN,"-d",self.bootstrap_db,"-v",f"dest={self.db}",
                        data=b"SELECT EXISTS (SELECT 1 FROM pg_database WHERE datname=:'dest');")
        if result.stdout.strip() != b"f":
            raise ValueError("U6: destination database already exists")
        docker("exec","-i",self.server,"psql","-Xq","-v","ON_ERROR_STOP=1","-U",ADMIN,
               "-d",self.bootstrap_db,"-v",f"dest={self.db}",
               data=b'''CREATE DATABASE :"dest" WITH TEMPLATE template0 ENCODING 'UTF8' LC_COLLATE 'C' LC_CTYPE 'C';''')

    def verify(self, server=True):
        target(self.token, self.host, self.db)
        net = baseline.inspect("network", self.network)
        volume = baseline.inspect("volume", self.volume)
        ownership(net, self.token)
        ownership(volume, self.token)
        assert net["Internal"] and volume["Name"] == self.volume
        assert all(c["Name"] in {self.server, self.runner} for c in net["Containers"].values())
        if server:
            db = baseline.inspect("container", self.server)
            ownership(db, self.token)
            assert db["Config"]["Image"] == self.image
            assert set(db["NetworkSettings"]["Networks"]) == {self.network}
            assert not db["HostConfig"]["PortBindings"]
            assert [(m.get("Name"), m["Destination"]) for m in db["Mounts"]] == [(self.volume, self.mount)]
        return True

    def client(self, binary, *args, image=None, data=None, admin=None, check=True, ordinary=False):
        self.verify()
        network = "container:" + self.server if self.fenced and not ordinary else self.network
        return docker("run", "--rm", "-i", "--pull", "never", "--network", network,
                      "--label", self.label, "-e", f"PGPASSWORD={PASSWORD}",
                      "--entrypoint", binary, image or self.image, "-h", self.host,
                      "-U", admin or self.admin, *args, data=data, check=check)

    def sql(self, statement, *, admin=None):
        return self.client("psql", "-X", "-qAt", "-v", "ON_ERROR_STOP=1",
                           "-d", self.db, admin=admin, data=statement.encode()).stdout.decode().strip()

    def app(self, *args, data=None, check=True):
        self.verify()
        network = "container:" + self.server if self.fenced else self.network
        return docker("run", "--rm", "-i", "--pull", "never", "--name", self.runner,
                      "--label", self.label, "--network", network, "-e", "SUPERO_TEST_MODE=1",
                      "-e", f"SUPERO_TEST_RUN_ID={self.token}", "-e",
                      f"DATABASE_URL=postgresql://{APP}:{PASSWORD}@{self.host}:5432/{self.db}",
                      self.runner_image, *args, data=data, check=check)

    def clear(self):
        self.verify()
        docker("rm", "-f", self.server)
        self.verify(False)
        docker("volume", "rm", self.volume)
        docker("network", "rm", self.network)
        for kind, name in (("network", self.network), ("volume", self.volume),
                           ("container", self.server), ("container", self.runner)):
            assert baseline.inspect(kind, name) is None


def prepare(directory):
    if not __debug__:
        raise RuntimeError('U6 verification requires Python assertions')
    negatives()
    baseline.endpoint()
    directory.mkdir(mode=0o700, parents=True, exist_ok=False)
    for image in (PG12, PG19):
        baseline.local_service_image(image, directory / ("pg19.log" if image == PG19 else "pg12.log"))
    context = directory / "context"
    baseline.stage(context)
    shutil.copyfile(ROOT / "backend/alembic.ini", context / "alembic.ini")
    # Only allowlisted application files enter this context.
    image = "supero-u6-runner:" + secrets.token_hex(6)
    docker("build", "-q", "-t", image, str(context))
    return image


def probe(cluster, name, *args, check=True):
    return cluster.app("python", "-", *args, data=(FEATURE / "evidence" / name).read_bytes(), check=check)


def manifest(cluster):
    return json.loads(probe(cluster, "manifest.py").stdout)


def identical(before, after):
    if before != after:
        keys = [k for k in before.keys() | after.keys() if before.get(k) != after.get(k)]
        raise ValueError(f"U6: manifest differs: {keys}")


@dataclass(frozen=True)
class Backup:
    token: str
    volume: str
    roles: bytes
    database: bytes
    metadata: dict


def archive(source, image):
    if not source.fenced:
        raise ValueError("U6: source must remain fenced during capture")
    roles = source.client("pg_dumpall", "--roles-only", "--no-role-passwords",
                          "-l", source.db, image=image).stdout
    database = source.client("pg_dump", "-Fc", "--quote-all-identifiers", "-d", source.db, image=image).stdout
    # Freeze every database property needed by pg_restore without --create.
    # The generated commands retain identifier/literal quoting and defer only
    # the destination database identifier to psql's quoted variable expansion.
    metadata = json.loads(source.sql("""
      SELECT json_build_object(
        'owner',pg_get_userbyid(d.datdba), 'connection_limit',d.datconnlimit,
        'encoding',pg_encoding_to_char(d.encoding),'ctype',d.datctype,'collation',d.datcollate,
        'public_owner',(SELECT pg_get_userbyid(nspowner) FROM pg_namespace WHERE nspname='public'),
        'grants',(SELECT json_agg(format('SET ROLE %I; GRANT %s ON DATABASE :"dest" TO %s%s; RESET ROLE;',
             pg_get_userbyid(grantor),privilege_type,
             CASE WHEN grantee=0 THEN 'PUBLIC' ELSE quote_ident(pg_get_userbyid(grantee)) END,
             CASE WHEN is_grantable THEN ' WITH GRANT OPTION' ELSE '' END) ORDER BY grantee,privilege_type)
             FROM aclexplode(coalesce(d.datacl,acldefault('d',d.datdba)))),
        'settings',(SELECT json_agg(CASE WHEN setrole=0 THEN 'ALTER DATABASE :"dest"'
             ELSE format('ALTER ROLE %I IN DATABASE :"dest"',pg_get_userbyid(setrole)) END ||
             format(' SET %I TO %L;',split_part(item,'=',1),substr(item,strpos(item,'=')+1)))
             FROM pg_db_role_setting CROSS JOIN LATERAL unnest(setconfig) item WHERE setdatabase=d.oid)
      ) FROM pg_database d WHERE datname=current_database()
    """))
    return Backup(source.token, source.volume, roles, database, metadata)


def store_backup(directory, backup):
    directory.mkdir(mode=0o700, exist_ok=False)
    parts = {"roles.sql": backup.roles, "database.dump": backup.database,
             "metadata.json": json.dumps({"token": backup.token, "volume": backup.volume,
                                          "database": backup.metadata}, sort_keys=True).encode()}
    hashes = {}
    for name, data in parts.items():
        path = directory / name
        with path.open("xb") as stream:
            stream.write(data)
            stream.flush()
            os.fsync(stream.fileno())
        hashes[name] = hashlib.sha256(data).hexdigest()
    return hashes


def load_backup(directory, hashes):
    parts = {}
    for name in ("roles.sql", "database.dump", "metadata.json"):
        data = (directory / name).read_bytes()
        if hashlib.sha256(data).hexdigest() != hashes[name]:
            raise ValueError("U6: staged backup checksum mismatch")
        parts[name] = data
    metadata = json.loads(parts["metadata.json"])
    return Backup(metadata["token"], metadata["volume"], parts["roles.sql"],
                  parts["database.dump"], metadata["database"])


def restore(copy, image, backup):
    if copy.token == backup.token or copy.volume == backup.volume:
        raise ValueError("U6: source and destination must be distinct")
    copy.verify()
    if copy.admin != ADMIN:
        raise ValueError("U6: wrong bootstrap role")
    initial = copy.sql("SELECT rolname FROM pg_roles WHERE rolname !~ '^pg_' ORDER BY 1")
    if initial != ADMIN or copy.sql("SELECT to_regclass('public.workout') IS NULL") != "t":
        raise ValueError("U6: target is not a fresh bootstrap cluster")
    meta = backup.metadata
    if (meta["owner"], meta["public_owner"]) != (APP, APP):
        raise ValueError("U6: unqualified owner mapping")
    locale = copy.sql("SELECT pg_encoding_to_char(encoding),datctype,datcollate FROM pg_database "
                      "WHERE datname=current_database()")
    if locale.split("|") != [meta["encoding"],meta["ctype"],meta["collation"]]:
        raise ValueError("U6: target locale or encoding differs")
    copy.client("psql", "-Xq", "-v", "ON_ERROR_STOP=1", "-d", copy.db, data=backup.roles, image=image)
    copy.sql("ALTER ROLE supero_test PASSWORD 'synthetic_only'; ALTER ROLE u6_reader PASSWORD 'synthetic_only'")
    ddl = ['ALTER DATABASE :"dest" OWNER TO supero_test;',
           f'ALTER DATABASE :"dest" CONNECTION LIMIT {int(meta["connection_limit"])};',
           'REVOKE ALL ON DATABASE :"dest" FROM PUBLIC, supero_test;']
    ddl.extend(meta["grants"] or [])
    ddl.extend(meta["settings"] or [])
    copy.client("psql","-Xq","-v","ON_ERROR_STOP=1","-v", f"dest={copy.db}","-d",copy.db,
                data="\n".join(ddl).encode())
    copy.client("pg_restore", "--exit-on-error", "--single-transaction", "-d", copy.db,
                data=backup.database, image=image, admin=APP)
    # The public schema is created by initdb with a version-specific owner/ACL.
    # This fixture's frozen PG12 catalog grants CREATE and USAGE to PUBLIC.
    copy.sql("ALTER SCHEMA public OWNER TO supero_test")
    # The bootstrap principal has finished allocating the destination. Retain
    # its ownership history without leaving another login on application intake.
    copy.sql("ALTER ROLE u6_restore_admin NOLOGIN", admin=APP)
    copy.admin = APP
    assert copy.sql("SELECT rolcanlogin FROM pg_roles WHERE rolname='u6_restore_admin'") == "f"
    return copy.client("psql", "-XqAt", "-v", "ON_ERROR_STOP=1", "-d", copy.db, admin="u6_reader",
                       data=b"SHOW statement_timeout; SELECT count(*) FROM push_attempt;").stdout.decode().splitlines()


def freeze(cluster):
    # Ordinary clients have their own network addresses. During the cutoff
    # only the owned server network namespace may open a TCP connection. The
    # verifier still uses the exact G0 hostname, DB name and guarded DBAPI.
    cluster.verify()
    if cluster.fenced:
        raise ValueError("U6: cluster already fenced")
    start = time.monotonic()
    db = baseline.inspect("container", cluster.server)
    ip = ipaddress.IPv4Address(db["NetworkSettings"]["Networks"][cluster.network]["IPAddress"])
    # Preserve the image's password authentication (PG12 also supports SCRAM
    # negotiation under its md5 rule). Local socket access is container-local.
    rules = f"host {cluster.db} all {ip}/32 md5\nhost all all 0.0.0.0/0 reject\nhost all all ::/0 reject\n"
    docker("exec","-i","--user","postgres",cluster.server,"sh","-ec",
           'cd "$PGDATA"; test ! -e pg_hba.u6-original; cp pg_hba.conf pg_hba.u6-original; '
           'umask 077; cat > pg_hba.u6-next; cat pg_hba.u6-original >> pg_hba.u6-next; '
           'mv pg_hba.u6-next pg_hba.conf; pg_ctl reload', data=rules.encode())
    cluster.fenced = True
    for _ in range(30):
        denied = cluster.client("psql","-Xqw","-d",cluster.db,"-c","SELECT 1",ordinary=True,check=False)
        if denied.returncode and b"pg_hba.conf rejects" in denied.stderr:
            break
        time.sleep(.1)
    else:
        raise ValueError("U6: ordinary credentials still admitted at write fence")
    # Abort if a client that predates the fence has an open session.
    others = cluster.sql("SELECT count(*) FROM pg_stat_activity WHERE datname=current_database() "
                         "AND backend_type='client backend' AND pid<>pg_backend_pid()")
    if others != "0":
        raise ValueError("U6: existing sessions have not drained")
    frozen = manifest(cluster)
    identical(frozen, manifest(cluster))
    return start, frozen


def reopen(cluster):
    cluster.verify()
    if not cluster.fenced:
        raise ValueError("U6: expected fenced cluster")
    docker("exec","--user","postgres",cluster.server,"sh","-ec",
           'cd "$PGDATA"; mv pg_hba.u6-original pg_hba.conf; pg_ctl reload')
    cluster.fenced = False
    assert cluster.sql("SELECT 1") == "1"


def save(path, value):
    path.write_text(json.dumps(value, ensure_ascii=False, sort_keys=True, indent=2) + "\n")


def run_data(directory):
    image = prepare(directory)
    report = {}
    clusters = {}

    def allocate(name, pg, restore_target=False):
        cluster = Cluster(pg, image, restore=restore_target)
        cluster.start()
        clusters[name] = cluster
        save(directory / "resources.json", {k: vars(v) for k, v in clusters.items()})
        return cluster

    source = allocate("source", PG12)
    source.app("python", "-c", "import app.main")
    source.client("psql", "-qX", "-v", "ON_ERROR_STOP=1", "-v", f"db={source.db}", "-d", source.db,
                  data=(FEATURE / "evidence/fixture.sql").read_bytes())
    acknowledged = time.monotonic()
    start, before = freeze(source)
    assert len(before["tables"]) == 13 and all(n > 0 for n, h in before["tables"].values())
    save(directory / "source.json", before)
    captured = {}
    for label, pg in (("forward", PG19), ("rollback", PG12)):
        captured[label] = store_backup(directory / (label+"-backup"), archive(source, pg))
    report["backup_sha256"] = captured
    save(directory/"backup-hashes.json", captured)
    fwd = load_backup(directory/"forward-backup", captured["forward"])

    report["source"] = {"rows": {t: v[0] for t, v in before["tables"].items()},
                        "database_bytes": int(source.sql("SELECT pg_database_size(current_database())")),
                        "forward_archive_bytes": len(fwd.database), "rollback_archive_bytes": (directory/"rollback-backup/database.dump").stat().st_size}
    # Prove forward retry and native rollback can recover from the captured
    # bundle while the original PG12 server is unavailable.
    source.verify()
    docker("stop", source.server)
    assert not baseline.inspect("container",source.server)["State"]["Running"]
    failed = allocate("failed", PG19, True)
    try:
        restore(failed, PG19, replace(fwd, database=fwd.database[:len(fwd.database)//2]))
    except RuntimeError as exc:
        assert "pg_restore" in str(exc) or "archive" in str(exc), str(exc)
        report["quarantined"] = failed.volume
    else:
        raise AssertionError("truncated archive was accepted")
    candidate = allocate("candidate", PG19, True)
    report["effective_grant_probe"] = restore(candidate, PG19, fwd)
    assert report["effective_grant_probe"] == ["7s", "2"]
    after = manifest(candidate)
    save(directory / "forward.json", after)
    identical(before, after)
    report["forward_verified_seconds"] = round(time.monotonic() - start, 3)
    report["populated_crud"] = json.loads(probe(candidate, "api.py", "populated").stdout)
    report["write_fence_to_verified_crud_seconds"] = round(time.monotonic() - start, 3)
    report["last_ack_to_verified_pg19_seconds"] = round(time.monotonic() - acknowledged, 3)
    report["acknowledged_source_marker"] = {"entity": "push_attempt", "primary_key": [1,2], "lost_rows": 0}
    # pg sequence allocation survives transaction rollback; restore this isolated
    # smoke test's known sequence state then recompare every object and row.
    candidate.sql("SELECT setval('workout_id_seq',20,false)", admin=APP)
    identical(before, manifest(candidate))
    for invalid in (
        "INSERT INTO push_attempt(intent_id,slot,outcome) VALUES (1,4,'reserved')",
        "INSERT INTO push_attempt(intent_id,slot,outcome) VALUES (1,1,'reserved')",
        "INSERT INTO push_attempt(intent_id,slot,outcome) VALUES (8000,1,'reserved')",
        """INSERT INTO push_intent SELECT 8888,kind,source_id,recipient_id,author_id,title,body,state,reason,
                  eligible_at,publish_after,published_at,expires_at FROM push_intent LIMIT 1""",
    ):
        rejected = candidate.client("psql","-Xq","-v","ON_ERROR_STOP=1","-d",candidate.db,
                                    data=("BEGIN;"+invalid+";ROLLBACK;").encode(),check=False)
        assert rejected.returncode and b"violates" in rejected.stderr
    identical(before,manifest(candidate))
    refusal = candidate.app("alembic", "upgrade", "head", check=False)
    assert refusal.returncode and b"unversioned" in refusal.stderr
    identical(before, manifest(candidate))

    report["admission"] = check_admission(candidate, before, directory, failed)
    identical(before, manifest(candidate))
    report["forward_normal_service_seconds"] = round(time.monotonic() - start, 3)

    rollback_start = time.monotonic()
    recovery = allocate("rollback", PG12, True)
    assert restore(recovery, PG12, load_backup(directory/"rollback-backup", captured["rollback"])) == ["7s", "2"]
    identical(before, manifest(recovery))
    report["snapshot_recovery_seconds"] = round(time.monotonic() - rollback_start, 3)
    report["rollback_crud"] = json.loads(probe(recovery, "api.py", "populated").stdout)
    report["pg12_recovery_through_crud_seconds"] = round(time.monotonic()-rollback_start, 3)
    recovery.sql("SELECT setval('workout_id_seq',20,false)", admin=APP)
    identical(before, manifest(recovery))
    reconcile(candidate, recovery, before, report)
    assert not baseline.inspect("container",source.server)["State"]["Running"]
    docker("start",source.server)
    for _ in range(60):
        if not docker("exec",source.server,"pg_isready","-h","127.0.0.1",check=False).returncode:
            break
        time.sleep(.2)
    identical(manifest(source),before)
    report["source_offline_during_both_restores"] = True
    report["ordinary_writer_denied"] = ["pg12 source", "pg19 final cutoff", "pg12 reconciliation"]
    report["no_unreconciled_rows"] = True
    report["recovery_targets"] = "Awaiting operator RPO, RTO, write window and representative workload."
    save(directory / "data-result.json", report)
    for cluster in reversed(list(clusters.values())):
        cluster.clear()
    print(directory / "data-result.json", flush=True)


def reconcile(candidate, recovery, before, report):
    mutation = """UPDATE workout SET routinedatas='[{"sets":[9]}]' WHERE id=1;
      INSERT INTO push_attempt(intent_id,slot,reserved_at,outcome)
        VALUES(1,3,'2026-01-03T12:06Z','reserved');"""
    candidate.sql("BEGIN;" + mutation + "COMMIT; SELECT nextval('workout_id_seq'),nextval('push_intent_id_seq')",
                  admin=APP)
    start, cutoff = freeze(candidate)
    _, rollback_snapshot = freeze(recovery)
    identical(before, rollback_snapshot)
    assert cutoff["tables"]["public.push_attempt"] != before["tables"]["public.push_attempt"]
    assert cutoff["tables"]["public.workout"] != before["tables"]["public.workout"]
    sequences = ("workout_id_seq", "push_intent_id_seq")

    def repair(old_manifest, *, interrupt=False):
        observed = manifest(recovery)
        if observed["tables"] == cutoff["tables"]:
            return
        if observed["tables"] != old_manifest["tables"]:
            raise ValueError("U6: conflict with pre-cutover rows")
        # All other app/verifier sessions have drained. Lock both write sets for
        # the synthetic delta and apply their checked before-images together.
        recovery.sql('BEGIN; LOCK TABLE workout,push_attempt IN ACCESS EXCLUSIVE MODE;' + mutation +
                     ('ROLLBACK;' if interrupt else 'COMMIT;'), admin=APP)

    recovery.sql("UPDATE workout SET routinedatas='[]' WHERE id=1", admin=APP)
    try:
        repair(before)
    except ValueError:
        pass
    else:
        raise AssertionError("conflicting change accepted")
    recovery.sql("""UPDATE workout SET routinedatas='[{"sets":[3, 2],"운동":"수영"}]' WHERE id=1""", admin=APP)
    repair(before, interrupt=True)
    identical(before, manifest(recovery))
    repair(before)
    assert manifest(recovery) != cutoff
    # Deliberately omit a spent slot on the fenced recovery copy.
    recovery.sql("DELETE FROM push_attempt WHERE intent_id=1 AND slot=3", admin=APP)
    assert manifest(recovery)["tables"]["public.push_attempt"] != cutoff["tables"]["public.push_attempt"]
    recovery.sql("INSERT INTO push_attempt(intent_id,slot,reserved_at,outcome) "
                 "VALUES (1,3,'2026-01-03T12:06Z','reserved')", admin=APP)

    def repair_sequence(sequence):
        key = "public." + sequence
        observed = manifest(recovery)["sequences"][key]
        desired = cutoff["sequences"][key]
        if observed == desired:
            return
        if observed != before["sequences"][key]:
            raise ValueError("U6: unexpected sequence state")
        value, called = desired
        recovery.sql(f"SELECT setval('{sequence}', {int(value)}, {'true' if called else 'false'})", admin=APP)

    repair_sequence(sequences[0])
    assert manifest(recovery) != cutoff  # interrupted after first durable setval
    repair(before)
    for seq in sequences:
        repair_sequence(seq)
    identical(cutoff, manifest(recovery))
    assert recovery.sql("SELECT count(*) FROM push_attempt WHERE intent_id=1", admin=APP) == "3"
    identical(cutoff, manifest(candidate))
    reopen(recovery)
    verified = probe(recovery,"api.py","clean")
    assert json.loads(verified.stdout)["CRUD"][-1] == "fresh-session absence"
    report["postcutover_last_acknowledged"] = {"entity": "push_attempt", "primary_key": [1,3],
                                              "spent_slots": 3, "lost_rows": 0}
    report["reconciled_seconds"] = round(time.monotonic() - start, 3)
    report["changed_sequences"] = {seq: [before["sequences"]["public."+seq], cutoff["sequences"]["public."+seq]]
                                   for seq in sequences}
    return cutoff


def check_admission(candidate, final, directory, failed):
    """Restart the actual service entrypoint under both resolved overlay policies."""
    name = candidate.prefix + "_admission"
    assert baseline.inspect("volume", name) is None
    candidate.verify()
    ctl = docker("exec", candidate.server, "pg_controldata", "/var/lib/postgresql/19/docker").stdout.decode()
    system = re.search(r"Database system identifier:\s+([0-9]+)", ctl).group(1)
    digest = hashlib.sha256(json.dumps(final, sort_keys=True).encode()).hexdigest()
    receipt = ("\n".join(["supero-restore-v1", "19", system, candidate.volume, candidate.db,
                          secrets.token_hex(16), digest]) + "\n").encode()
    expected = hashlib.sha256(receipt).hexdigest().encode() + b"\n"
    docker("stop", candidate.server)
    docker("volume", "create", "--label", candidate.label, name)
    results = {}

    def file_op(volume, path, instruction, data=None):
        ownership(baseline.inspect("volume", volume), candidate.token)
        return docker("run", "--rm", "-i", "--network", "none", "--label", candidate.label,
                      "--mount", f"type=volume,src={volume},dst={path}",
                      "--entrypoint", "sh", PG19, "-ec", instruction, data=data)

    file_op(candidate.volume, candidate.mount,
            'umask 077; cat > "$PGDATA/.supero-restore.tmp"; mv "$PGDATA/.supero-restore.tmp" "$PGDATA/.supero-restore"',
            receipt)
    for env in ("dev", "prod"):
        variables = dict(baseline.ENV, SUPERO_PG19_VOLUME=candidate.volume, SUPERO_PG_ADMISSION_VOLUME=name)
        model = json.loads(subprocess.run([*baseline.DOCKER, "compose", "--env-file", "/dev/null",
                             "-p", candidate.prefix, "-f", "docker-compose.yml", "-f", f"docker-compose.{env}.yml", "config",
                             "--no-env-resolution", "--format", "json"], env=variables, cwd=ROOT, check=True,
                             capture_output=True).stdout)
        service = model["services"]["postgres"]
        assert service["image"] == PG19
        assert service["environment"]["SUPERO_PG_VOLUME"] == candidate.volume
        assert service["environment"]["SUPERO_PG_ADMISSION_VOLUME"] == name
        mounts = {m["target"]: m for m in service["volumes"]}
        assert model["volumes"][mounts[candidate.mount]["source"]]["name"] == candidate.volume
        assert model["volumes"][mounts["/run/supero-admission"]["source"]]["name"] == name
        assert mounts["/run/supero-admission"]["read_only"]
        script = mounts["/usr/local/bin/supero-start-verified"]["source"]
        assert Path(script) == ROOT/"postgres/start-verified.sh"
        drain = mounts["/usr/local/bin/supero-postgres-drain"]
        assert Path(drain["source"]) == ROOT / "scripts/postgres-drain.sh" and drain["read_only"]
        assert service["environment"]["SUPERO_HTTP_DRAIN_PROJECT"] == candidate.prefix
        assert service["entrypoint"] == ["/bin/bash", "/usr/local/bin/supero-postgres-drain"]
        server = candidate.prefix + "_gate"
        assert baseline.inspect("container", server) is None
        args = ["create", "--name", server, "--network", candidate.network,
                "--network-alias", candidate.host, "--label", candidate.label,
                "--restart", service.get("restart","no"), "--mount", f"src={candidate.volume},dst={candidate.mount}",
                "--mount", f"src={name},dst=/run/supero-admission,readonly",
                "--mount", f"type=bind,src={script},dst=/usr/local/bin/supero-start-verified,readonly",
                "--mount", f"type=bind,src={drain['source']},dst=/usr/local/bin/supero-postgres-drain,readonly",
                "--tmpfs", "/run/supero-http-drain", "--stop-signal", service["stop_signal"],
                "-e", f"SUPERO_HTTP_DRAIN_PROJECT={candidate.prefix}", "-e", f"PGHOST={candidate.host}",
                "-e", f"POSTGRES_USER={APP}", "-e", f"POSTGRES_PASSWORD={PASSWORD}",
                "-e", f"POSTGRES_DB={candidate.db}", "-e", f"SUPERO_PG_VOLUME={candidate.volume}",
                "-e", f"SUPERO_PG_ADMISSION_VOLUME={name}",
                "--entrypoint", service["entrypoint"][0], PG19, *service["entrypoint"][1:], *service["command"]]
        docker(*args)
        cid = baseline.inspect("container", server)["Id"]
        def start(valid):
            old_logs = docker("logs", cid).stderr
            docker("start", cid)
            if valid:
                for _ in range(100):
                    if not docker("exec", cid, "test", "-f", "/run/supero-http-drain/accepting", check=False).returncode:
                        break
                    time.sleep(.1)
                else:
                    raise ValueError("admitted DB failed to start")
                # A Unix socket or pg_isready alone cannot demonstrate that an
                # authenticated application on another container is admitted.
                net = baseline.inspect("network",candidate.network)
                assert set(net["Containers"]) == {cid}
                target(candidate.token,candidate.host,candidate.db)
                url = f"postgresql://{APP}:{PASSWORD}@{candidate.host}:5432/{candidate.db}"
                result = docker("run","--rm","-i","--network",candidate.network,"--label",candidate.label,
                                "-e","SUPERO_TEST_MODE=1","-e",f"SUPERO_TEST_RUN_ID={candidate.token}",
                                "-e",f"DATABASE_URL={url}",candidate.runner_image,"python","-",
                                data=b"from fastapi.testclient import TestClient\n"
                                     b"from app.main import app\nfrom app.db.session import engine\n"
                                     b"with TestClient(app) as client:\n"
                                     b" r=client.get('/api/workout/first@example.invalid')\n"
                                     b" assert r.status_code==200 and r.json()['routinedatas'][0]['sets']==[3,2]\n"
                                     b"with engine.begin() as db:\n"
                                     b" assert db.exec_driver_sql('SELECT count(*) FROM push_attempt').scalar_one()==2\n"
                                     b" assert db.exec_driver_sql('UPDATE workout SET date=date WHERE id=1').rowcount==1\n")
                assert result.returncode == 0
                denied = docker("run","--rm","--network",candidate.network,"--label",candidate.label,
                                "-e",f"PGPASSWORD={PASSWORD}","--entrypoint","psql",PG19,
                                "-Xqw","-h",candidate.host,"-U",ADMIN,"-d",candidate.db,
                                "-c","SELECT 1",check=False)
                assert denied.returncode and b'is not permitted to log in' in denied.stderr
            else:
                for _ in range(100):
                    state = baseline.inspect("container",cid)["State"]
                    recent = docker("logs",cid).stderr[len(old_logs):]
                    if (b"PostgreSQL startup refused" in recent and state["ExitCode"] == 1
                            and state["Status"] in {"exited","restarting"}):
                        break
                    time.sleep(.1)
                else:
                    raise ValueError("missing refusal")
                assert docker("exec", cid, "pg_isready", "-h", "127.0.0.1", check=False).returncode
            docker("stop", cid)
        start(False)
        file_op(name, "/admit", "cat > /admit/new; mv /admit/new /admit/sha256", expected)
        start(True)
        original_receipt = receipt
        for old, wrong in ((system, "0"), (candidate.volume, "wrong-volume")):
            swapped = original_receipt.replace((old+"\n").encode(), (wrong+"\n").encode(), 1)
            file_op(candidate.volume, candidate.mount, 'cat > "$PGDATA/.supero-restore"', swapped)
            file_op(name, "/admit", "cat > /admit/sha256", hashlib.sha256(swapped).hexdigest().encode()+b"\n")
            start(False)
        file_op(candidate.volume,candidate.mount,'cat > "$PGDATA/.supero-restore"',original_receipt)
        file_op(name, "/admit", "rm /admit/sha256")
        start(False)  # same stopped container and immutable original environment
        file_op(name, "/admit", "cat > /admit/new; mv /admit/new /admit/sha256", b"0"*64+b"\n")
        start(False)
        file_op(name, "/admit", "rm /admit/sha256")
        ownership(baseline.inspect("container", server), candidate.token)
        docker("rm", cid)
        results[env] = ["missing refused", "verified external application read and committed write", "bootstrap login refused", "crossed identity refused", "wrong volume refused", "revoked restart refused", "stale digest refused"]
    # A data volume carrying its own matching digest cannot issue approval.
    # Check both the explicit same-name mistake and a misleading control label.
    file_op(candidate.volume, candidate.mount,
            "cat > /var/lib/postgresql/sha256", expected)
    for declared in (candidate.volume, name):
        denied = docker("run","--rm","--network","none","--label",candidate.label,
                        "--mount",f"src={candidate.volume},dst={candidate.mount}",
                        "--mount",f"src={candidate.volume},dst=/run/supero-admission,readonly",
                        "--mount",f"type=bind,src={script},dst=/verify,readonly",
                        "-e",f"POSTGRES_DB={candidate.db}","-e",f"SUPERO_PG_VOLUME={candidate.volume}",
                        "-e",f"SUPERO_PG_ADMISSION_VOLUME={declared}",
                        "--entrypoint","sh",PG19,"/verify","postgres","--version",check=False)
        assert denied.returncode == 1 and b"PostgreSQL startup refused" in denied.stderr
    file_op(candidate.volume,candidate.mount,"rm /var/lib/postgresql/sha256")
    results["same_backing_volume"] = "refused matching self-issued digest under equal and distinct configured names"
    # Feed the quarantined partial restore the valid target's external approval.
    # It must not open the database or initialize a replacement.
    failed.verify()
    docker("stop", failed.server)
    file_op(name, "/admit", "cat > /admit/sha256", expected)
    denied = docker("run", "--rm", "--network", "none", "--label", failed.label,
                    "--mount", f"src={failed.volume},dst={failed.mount}",
                    "--mount", f"src={name},dst=/run/supero-admission,readonly",
                    "--mount", f"type=bind,src={script},dst=/verify,readonly",
                    "-e", f"POSTGRES_DB={failed.db}", "-e", f"SUPERO_PG_VOLUME={failed.volume}",
                    "-e",f"SUPERO_PG_ADMISSION_VOLUME={name}",
                    "--entrypoint","sh",PG19,"/verify","postgres",check=False)
    assert denied.returncode == 1 and b"PostgreSQL startup refused" in denied.stderr
    results["partial_restore"] = "refused independently approved digest before postmaster"
    ownership(baseline.inspect("volume", name), candidate.token)
    docker("volume", "rm", name)
    docker("start", candidate.server)
    for _ in range(90):
        if not docker("exec",candidate.server,"pg_isready","-h","127.0.0.1",check=False).returncode:
            break
        time.sleep(.1)
    return results


def run_suite(directory):
    image = prepare(directory)
    report = {}
    captures = {}
    prior = ROOT / "docs/features/supero-stack-upgrade-u1/evidence"
    allocations = {}
    def new(label, pg):
        c = Cluster(pg, image)
        c.start()
        allocations[label] = vars(c)
        save(directory / "resources.json", allocations)
        return c
    def check_history_preserved(cluster, expected):
        previous = manifest(cluster)
        rejected = cluster.app("alembic","stamp","--purge","base",check=False)
        assert rejected.returncode and b"purging revision history is prohibited" in rejected.stderr
        assert cluster.sql("SELECT version_num FROM alembic_version") == expected
        identical(previous,manifest(cluster))

    migration = new("migration", PG19)
    report["heads"] = migration.app("alembic", "heads").stdout.decode().strip()
    assert report["heads"] == "d1f4a9c6e302 (head)"
    migration.app("alembic", "upgrade", "3de82dbf4ebd")
    rejected_downgrade = migration.app("alembic","downgrade","-1",check=False)
    assert rejected_downgrade.returncode and b"downgrade or stamp refused" in rejected_downgrade.stderr
    assert migration.sql("SELECT version_num FROM alembic_version") == "3de82dbf4ebd"
    migration.sql("INSERT INTO version (version_num) VALUES ('conflict'),('conflict')")
    before = manifest(migration)
    check_history_preserved(migration, "3de82dbf4ebd")
    rejected = migration.app("alembic", "upgrade", "head", check=False)
    assert rejected.returncode and b"duplicate key in version.version_num" in rejected.stderr
    identical(manifest(migration), before)
    migration.sql("DELETE FROM version WHERE ctid=(SELECT ctid FROM version LIMIT 1)")
    for ddl, undo in (
        ("ALTER SEQUENCE workout_id_seq OWNED BY history.id", "ALTER SEQUENCE workout_id_seq OWNED BY workout.id"),
        ("ALTER SEQUENCE workout_id_seq INCREMENT BY 5", "ALTER SEQUENCE workout_id_seq INCREMENT BY 1"),
        ("ALTER TABLE version SET UNLOGGED", "ALTER TABLE version SET LOGGED"),
        ("CREATE VIEW u6_extra AS SELECT * FROM version", "DROP VIEW u6_extra"),
        ("CREATE SCHEMA audit; CREATE TABLE audit.log(id serial PRIMARY KEY); INSERT INTO audit.log DEFAULT VALUES",
         "DROP TABLE audit.log; DROP SCHEMA audit"),
    ):
        migration.sql(ddl)
        unchanged = manifest(migration)
        refused = migration.app("alembic", "upgrade", "head", check=False)
        assert refused.returncode and b"unrecognized" in refused.stderr
        identical(unchanged, manifest(migration))
        if "ALTER SEQUENCE" in ddl:
            assert b"unrecognized sequence ownership or parameters" in refused.stderr
        if "UNLOGGED" in ddl:
            assert migration.sql("SELECT version_num FROM version") == "conflict"
            assert migration.sql("SELECT relpersistence FROM pg_class WHERE oid='version'::regclass") == "u"
        if "VIEW" in ddl:
            assert migration.sql("SELECT version_num FROM u6_extra") == "conflict"
        migration.sql(undo)

    for seed, reason, fix in (
        ("INSERT INTO workout(user_email,routinedatas,date) VALUES ('null-fixture@example.invalid',NULL,'2026-01-02')",
         b"incompatible null in workout.routinedatas",
         "UPDATE workout SET routinedatas='[]' WHERE user_email='null-fixture@example.invalid'"),
        ("INSERT INTO exercises(user_email,exercises,date,modified_number) VALUES "
         "('fraction-fixture@example.invalid','[]','2026-01-02',3.5)",
         b"outside the integer contract",
         "UPDATE exercises SET modified_number=3 WHERE user_email='fraction-fixture@example.invalid'"),
    ):
        migration.sql(seed)
        unchanged = manifest(migration)
        rejected = migration.app("alembic", "upgrade", "head", check=False)
        assert rejected.returncode and reason in rejected.stderr
        assert migration.sql("SELECT version_num FROM alembic_version") == "3de82dbf4ebd"
        identical(unchanged,manifest(migration))
        migration.sql(fix)
    migration.app("alembic", "upgrade", "head")
    assert migration.sql("SELECT routinedatas::text FROM workout WHERE user_email='null-fixture@example.invalid'") == "[]"
    assert migration.sql("SELECT modified_number FROM exercises WHERE user_email='fraction-fixture@example.invalid'") == "3"
    assert migration.sql("SELECT version_num FROM version") == "conflict"
    migration.clear()
    fresh = new("fresh", PG19)
    fresh.app("alembic", "upgrade", "head")
    stable = manifest(fresh)
    fresh.app("alembic", "upgrade", "head")
    identical(stable, manifest(fresh))
    report["migrated_schema"] = json.loads(probe(fresh, "check_schema.py").stdout)
    report["migration_crud"] = json.loads(probe(fresh,"api.py","clean").stdout)
    fresh.sql("INSERT INTO version VALUES ('head-marker')")
    check_history_preserved(fresh, "d1f4a9c6e302")
    fresh.sql("ALTER SEQUENCE push_intent_id_seq OWNED BY workout.id")
    crossed = manifest(fresh)
    refused = fresh.app("alembic", "upgrade", "head", check=False)
    assert refused.returncode and b"unrecognized sequence ownership or parameters" in refused.stderr
    identical(crossed, manifest(fresh))
    fresh.sql("ALTER SEQUENCE push_intent_id_seq OWNED BY push_intent.id")
    fresh.app("alembic", "upgrade", "head")
    fresh.sql("DROP TABLE push_attempt")
    damaged = manifest(fresh)
    refused = fresh.app("alembic", "upgrade", "head", check=False)
    assert refused.returncode and b"missing=['push_attempt']" in refused.stderr
    identical(damaged, manifest(fresh))
    report["refused_layouts"] = ["misbound sequence on both heads", "altered sequence increment",
                                "unlogged populated table", "unrecognized view", "additional schema/table", "current head without push_attempt", "duplicate version rows", "incompatible JSON NULL", "lossy float-to-integer conversion",
                                "purge at predecessor and head"]
    fresh.clear()
    for label, pg in (("pg12",PG12),("pg19",PG19)):
        captures[label] = {}
        for filename in ("capture.py", "capture_wire.py"):
            cluster = new(label + filename[:-3], pg)
            data = (prior / filename).read_bytes()
            if filename == "capture.py":
                # Same fixed application clock on both servers, without filtering the output.
                prefix = """import datetime
from types import SimpleNamespace
from app.db import crud_workout
class Clock(datetime.datetime):
    @classmethod
    def utcnow(cls):
        return cls(2026,1,2,3,4,5,123456)
crud_workout.datetime=SimpleNamespace(datetime=Clock,timedelta=datetime.timedelta)
"""
                data = prefix.encode() + data
            result = cluster.app("python", "-", data=data)
            captures[label][filename] = json.loads(result.stdout)
            save(directory / (label + "-" + filename + ".json"), captures[label][filename])
            cluster.clear()
    for filename in captures["pg12"]:
        raw = baseline.command([sys.executable,str(prior/"compare.py"),
                                str(directory/("pg12-"+filename+".json")),
                                str(directory/("pg19-"+filename+".json"))]).stdout
        assert json.loads(raw) == [], raw[:600]
    report["capture_diffs"] = {k: [] for k in captures["pg12"]}
    suite = new("pytest", PG19)
    for args in (("python","u0_probe.py"), ("python","-m","pytest","-q","app/tests/test_u0_safety.py"),
                 ("python","-m","pytest","-q"), ("python","-m","pip","check")):
        result = suite.app(*args, check=False)
        tail = result.stdout.decode()[-600:] + result.stderr.decode()[-500:]
        if result.returncode:
            raise RuntimeError(f"{args} failed: {tail}")
        report[" ".join(args)] = tail.strip()
    suite.clear()
    save(directory/"suite-result.json", report)
    print(directory/"suite-result.json", flush=True)


if __name__ == "__main__":
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("mode", choices=["negative", "suite", "data"])
    args = parser.parse_args()
    if not __debug__:
        raise RuntimeError("U6 verification requires Python assertions")
    if args.mode == "negative":
        negatives()
    else:
        directory = baseline.LOCAL / ("u6-" + secrets.token_hex(6))
        print(directory, flush=True)
        (run_data if args.mode == "data" else run_suite)(directory)
