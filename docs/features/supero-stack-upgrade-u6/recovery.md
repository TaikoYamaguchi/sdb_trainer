# PostgreSQL 12 → 19 recovery

The U6 rehearsal runs entirely on a local Colima internal network with generated accounts and exercise records. Capture the operator-approved database inventory, capacity, allowed data loss, time to verified service and maximum write interruption before planning a live cutover. Record the qualified architecture, database sizes, owners, memberships, grants, extension packages/versions, locale provider, collation versions and every database and tablespace. An unexplained difference holds the cutover.

## Repeat the isolated qualification

From the registered worktree, run:

```sh
python3 scripts/u6_rehearsal.py negative
python3 scripts/u6_rehearsal.py suite
python3 scripts/u6_rehearsal.py data
```

The runner stages a sanitized backend, rejects unsafe DB targets before imports, generates unique identities and uses the following images. The suite writes its private receipts beneath the printed .u0-runtime directory.

| Purpose | Docker Official Image |
| --- | --- |
| Source and native rollback server/client | postgres:12@sha256:2f2a8c2a7d10862e7fba2602e304523554f9df8244c632dafe2628ccb398fb5c |
| Forward dump, restore and normal server | postgres:19.0@sha256:4ea94de574c17f0372722806c949757050fbb1cd7648410fe45d6bba275cc00e |

The ordinary postgres service only starts an admitted cluster. To render the existing U5 isolation commands without allocating PostgreSQL storage, prefix them with the following inert variables. Use an empty environment file for render-only inspection.

```sh
export SUPERO_PG19_VOLUME=supero-render-only-data
export SUPERO_PG_ADMISSION_VOLUME=supero-render-only-admission
docker compose --env-file /dev/null -f docker-compose.yml config --no-env-resolution redis >/dev/null
docker compose --env-file /dev/null -f docker-compose.yml -f docker-compose.dev.yml config --no-env-resolution worker redis >/dev/null
docker compose --env-file /dev/null -f docker-compose.yml -f docker-compose.prod.yml config --no-env-resolution worker redis >/dev/null
```

## Capture and forward restore

1. Fence API writes, scheduled jobs, the publisher/scanner, workers and other clients. Drain or stop in-flight transactions. Verify no other write-capable sessions remain and record the last acknowledged writes, including notification reservations. Keep both API and worker off the recovery network until verification is complete. The rehearsal reloads an HBA restriction, proves that a new ordinary client is refused, confirms existing sessions have drained, and obtains two equal manifests. It keeps both snapshots in private run directories and takes the source offline for both restores.
2. Keep the original PG12 volume and digest. Under the same write fence, capture the database owner, locale, connection limit, role/database settings, public-schema owner and grants including explicit owner revocations. Include these in the integrity-checked backup so recovery can proceed with the source offline. Capture a restorable pre-cutover snapshot with PG12 tools and a separate forward archive with PG19 tools. For each include cluster globals and the complete database. The reference operations are `pg_dumpall --roles-only --no-role-passwords` and `pg_dump --format=custom --quote-all-identifiers`. Test credentials are explicitly re-established in the rehearsal. A real administrator needs separate handling for login secrets, tablespaces, database settings and authentication configuration. Store backups privately and verify integrity before use.
3. Allocate a fresh named PG19 volume mounted at /var/lib/postgresql. Initialize the isolated cluster with matching encoding, collation, ctype and a distinct bootstrap administrator. Verify the source role names do not collide. Restore trusted globals with `psql -X -v ON_ERROR_STOP=1`. Create the destination from template0 with its source owner and locale, restore the mapped database properties, ACLs and role/database settings, then use `pg_restore --exit-on-error --single-transaction` into the authorized database. Retire the temporary bootstrap administrator with NOLOGIN after restoring ownership and grants. Verify that its ordinary network login is refused and verify effective privileges with the restored grantee login. Abort on any missing extension/library, unknown object, ACL difference or restore error. Isolate a failed target and retry on another fresh volume.
4. Compare count and sorted full-row hashes for every source-owned table, physical types, constraints, indexes, sequences including is_called, owners, grants, memberships, extension versions and locale. Verify the six JSON columns retain their source type. Check the send journal and its slot/unique/FK constraints. Exercise real API reads and CRUD on an isolated equivalent copy or undo generated test writes and sequence changes before repeating the entire comparison. Disallow ordinary service startup until the target matches the verified cutoff.
5. Inspect Alembic state without importing app.main. An unversioned, model-created U5 restore keeps that schema and remains unversioned. The Alembic CLI refuses historical replay on populated unversioned or unrecognized layouts. It admits an empty database, the recognized predecessor, and a validated current head. The guarded path runs the actual 21 historical migrations and the U6 child on a clean install. It also rejects incompatible existing rows before mutation. The public historical schema and the qualified plpgsql 1.0 and public uuid-ossp 1.1 layouts have been considered. Additional schemas or extension objects require separate catalog qualification. Historical Alembic databases keep JSONB; ORM-origin restores keep JSON. Never stamp a version to bypass this distinction.

## Admit the prepared volume

The isolated verifier owns the data volume and a separate control volume; the normal service mounts the control volume read-only. Assign an unpredictable 32-character lowercase hexadecimal attempt ID to each fresh preparation. After the final comparison, stop the isolated server cleanly. Read the system identifier from pg_controldata on that exact volume, then write a seven-line UTF-8 receipt (LF after every line) to a temporary regular file in PGDATA and rename it to .supero-restore. Lines are, in order:

1. The literal supero-restore-v1
2. Major number 19
3. Decimal control-file system identifier
4. Exact external data volume name
5. Verified database name (the service defaults to postgres)
6. Attempt ID
7. Lowercase SHA-256 of the verified canonical manifest

Publish the SHA-256 of those exact receipt bytes with an atomic rename to the file sha256 at the root of the independent control volume. Restrict write access to the verifier. Set SUPERO_PG19_VOLUME and SUPERO_PG_ADMISSION_VOLUME to distinct external names. Startup also compares the device and inode of both mounted directories, so a second mount of the same data volume cannot issue its own approval. The ordinary start checks both records and the real control file before the database accepts clients. A restart repeats the check. Revoke by withdrawing the control digest and stopping/draining the running service. Use a new volume and attempt for replacement; never reinitialize an admitted volume. A clean installation uses the same preparation/admission process on an empty cluster after alembic upgrade head, a schema comparison and CRUD qualification. Any intentional initial seeding belongs in that isolated preparation before verification. scripts/build.sh starts the admitted service and leaves existing records alone.

## Abort, rollback and reconcile

Before new writes, restore the original native PG12 snapshot on another fresh PG12 volume with the old digest and compare the complete pre-cutover manifest. Read the account and exercise history and verify real CRUD separately. Record elapsed time through verified service. Keep the source available.

After PG19 accepts any write, close every ingress again, drain active transactions and capture a second complete manifest. Preserve both copies. Compare the frozen PG19 state to the pre-cutover state and inventory every addition, modification, deletion and changed sequence. Under the fence, apply a reviewed repair to the PG12 recovery copy in a transaction with explicit expected-before and expected-after values. An already-applied update is a no-op. Stop on any conflict. Restore each sequence's last_value and is_called separately from DML because setval persists across transaction rollback. Require the expected old or already-applied value on every retry. Repeat the complete comparison against the PG19 cutoff before reopening the recovered PG12 service. An unexplained journal or checksum difference keeps writers closed. Never start PG12 against PG19 files or rely on a PG19 logical dump as a PG12 recovery snapshot.

The synthetic example includes a changed workout, a third spent slot and two sequence allocations. Its repair is specific to those known differences. Measure elapsed time through the first verified successful request after recovery, compare with the authorized objectives under a representative load, and retain the exact runtime evidence for G5.
