# U6 PostgreSQL upgrade qualification

**Synthetic PG12 → PG19 restore and native PG12 rollback qualified. Operational G5 remains open.** The measured database contains 15 generated rows in all 13 U5 application tables, including two related accounts, a nested workout and the spent notification slots. The operator has yet to supply the representative inventory, tolerated data loss, restore time and maximum write interruption. Under the integration decision of 2026-12-07, U7 follows the actual merge of the independently reviewed U6 PR. U9 issue #14 owns operational G5, which blocks full U9 completion and release readiness. [Initial draft gate interpretation](https://github.com/TaikoYamaguchi/sdb_trainer/issues/11#issuecomment-7470841325)

## What changed

The Compose postgres service uses the pinned PG19.0 image and an independently named, pre-verified volume mounted at /var/lib/postgresql. Startup checks the external digest, restore receipt, major, real cluster ID, volume and database before accepting clients. The dev/prod wrapper waits for the admitted database and no longer replays historical migrations or demo seeding over existing data.

Alembic uses the application's guarded psycopg2 engine. A transaction-level lock protects identification and upgrade of supported schemas. The new child revision brings clean historical migrations up to the U5 logical keys, nullability and send journal requirements. A populated unversioned U5 schema retains its original JSON columns and data. Unknown layouts, missing objects, duplicate keys and unsafe downgrades require separate recovery. A clean historical Alembic install keeps JSONB. The recovery runbook covers both paths, initial preparation, quarantined retries and the second write fence after candidate writes. [Runbook](recovery.md)

## Verification

| Measured boundary on local Linux/arm64 | Seconds |
| --- | ---: |
| PG12 source fence through first PG19 CRUD | 13.261 |
| PG12 source fence through normal Compose-entrypoint qualification checks | 28.594 |
| Allocate PG12 rollback storage, restore native backup, verify, complete CRUD | 6.395 |
| Second PG19 fence through reconciliation checks and verified PG12 CRUD | 14.829 |

These intervals include the fault checks executed inside their respective boundaries. The source measured 9,241,455 bytes. The forward archive was 43,876 bytes and the PG12 rollback archive was 42,481 bytes. PG12 stayed offline through both restores. The old source, forward restore and native rollback had matching full-row hashes before new writes. The fixture used UTF8, C/C, UTC, plpgsql 1.0 and uuid-ossp 1.1. The owner privilege revocation, grantee login, role/database setting, both account relationships and spent slots survived restoration. The second write cutoff included a changed workout, attempt slot 3 and changes to both sequence states. An omitted reservation, conflicting row or partially restored sequence held recovery until the complete state matched. [Data and timing receipt](evidence/restore-result.json) · [Compared source manifest](evidence/restore-manifest.json)

- **Safety.** `python3 scripts/u6_rehearsal.py negative` runs the existing 58 G0 cases and six U6 rejection cases. `python u0_probe.py` verified real guarded create/create/drop binds with zero credential reads and provider calls.
- **Migrations.** `python3 scripts/u6_rehearsal.py suite` ran `alembic heads`, a clean `alembic upgrade head`, repeat head, an upgrade from the populated historical head, and pre-import catalog checks. The single head was `d1f4a9c6e302`. Unknown schema/view, missing journal table, duplicate version rows, downgrade and `alembic stamp --purge base` on the populated predecessor and current head were rejected. Version, rows and sequence states survived their refusal. The G2 U1 `capture.py` and `capture_wire.py` outputs were compared with `compare.py` across PG12 and PG19. Both diffs were empty.
- **Regression.** The suite ran `python -m pytest -q app/tests/test_u0_safety.py` (6 passed), `python -m pytest -q` (50 passed, 20 warnings), and `python -m pip check` (success) on isolated PG19. [Suite receipt](evidence/suite-result.json)
- **Restore and startup.** `python3 scripts/u6_rehearsal.py data` ran the forward and native role/database restores, per-table comparisons, real workout CRUD, database check/FK/unique probes, two writer fences and rollback against the sealed backup. For each overlay, a separate network client read a restored workout and committed a write through the normal admitted service. Revoked, mismatched and failed-restore starts were refused before service. [Reproduction and overlay render commands](recovery.md)
- **Scope.** No affected npm project was found. Flutter, npm, native/mobile, hosted provider, live infrastructure and production database suites were skipped. The synthetic run used a small single-cluster workload. The earlier intermediate failures included a missing Alembic import path, mixed Compose warning/JSON streams and missing extension-object recognition; the corrected runs exercised each path.

The independent implementation review identifies the exact tested code, raw hashes, severity-ordered findings, their disposition and remaining operational limits. [Independent implementation review](implementation-review.md)

### Focused migration tests

The suite at `8fc5f5b5d341b4b0ad4792bb7d4fc87c78b7a170` also exercised two populated predecessor rows: SQL NULL in workout.routinedatas and a nonintegral exercises.modified_number. Both upgrades stopped with the expected diagnostic. The entire manifest and the 3de82dbf4ebd marker matched the state before each attempt. After correcting only the synthetic fixture rows, upgrade succeeded and retained the repaired values. The repeated full suite, six positive safety checks and paired HTTP comparisons passed.

### Branch review

The independent focused reviewer repeated the updated suite and the restore rehearsal and verified cleanup of all eleven resource groups. The branch diff against the U5 merge keeps the U6 implementation and verification changes together. Further rearrangement of historical revisions or the existing baseline harness would invalidate independently tested inputs without improving data preservation. [Focused-test review](focused-tests-review.md)


Final branch qualification at `53a215c18b40e9daeb18f1e61c424790c4c3c169` added two refusal checks. Normal startup verifies that the configured names and the mounted data/control directories are distinct. A data volume carrying its own matching digest was rejected with both equal and misleadingly different names. The migration guard rejects nonpermanent application relations. On a populated UNLOGGED predecessor table, the upgrade refused before changing revision, data or sequence state. Both complete guarded replays passed again. The next review retained both regressions.

[U6 PR #22](https://github.com/TaikoYamaguchi/sdb_trainer/pull/22) targets master. The independent branch review approved the synthetic scope at fa8fdb27. The U6 runbook contains the project-specific operating instructions. The owner delegated the U6 engineering integration decision on 2026-12-07. The operator selected development integration after independent review. The operational recovery decision remains outstanding.


### Published PR review

The initial published-head review found that the restore administrator retained LOGIN and the migration catalog allowed a serial owned by a different column. The repaired code at `8a92dc4a404790b127d21e4985e81272bdf95668` retires the restore administrator with NOLOGIN. An ordinary client authenticated successfully as the application user and was denied the bootstrap identity on both normal overlay starts. The predecessor and current head both reject a misbound sequence, and the predecessor also refuses an altered increment. Refusal preserved revision, rows and sequence state. The original reviewer corrected a truncated wire-capture digest in the branch report. The timings and receipts above are from the new replays. [Initial published-head findings](https://github.com/TaikoYamaguchi/sdb_trainer/issues/11#issuecomment-7471499867)
