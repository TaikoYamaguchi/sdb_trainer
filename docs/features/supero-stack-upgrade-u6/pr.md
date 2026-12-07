Fixes #11

## Summary

Qualifies PostgreSQL 19.0 using a populated PG12 source, separate PG19 storage and a fresh native PG12 rollback. Compose starts the candidate only after the verified data volume matches an independent admission receipt. The merged U5 schema, workout relationships, notification intents and spent send slots are included.

**Operational G5 is open.** The measured fixture and timings do not establish recovery against an operator-approved RPO, RTO or write window at a representative size and extension inventory. On 2026-12-07 the owner delegated the integration decision. After independent review of the final published revision, this PR may merge for development and release the U7 dependency. Issue #14 owns operational G5. Full U9 completion and release readiness require the missing objectives, representative inventory and qualifying recovery evidence. See the amended phase plan and total specification in this PR.

## Changed files

- `docker-compose.yml`, `postgres/start-verified.sh` and `scripts/build.sh` pin the image and protect application startup.
- `backend/alembic.ini`, `backend/app/alembic.ini`, `backend/app/alembic/env.py`, `backend/app/alembic/catalog_u6.py` and revision `d1f4a9c6e302_u5_application_schema.py` implement guarded historical and clean migration paths.
- `scripts/u6_rehearsal.py` and the U6 `evidence/` directory provide the isolated replay, fixtures, catalog checks, API probes and measured results.
- `docs/features/supero-stack-upgrade-u6/` contains the specification, plan, independent reviews, recovery runbook and results.

## Tests run

- `python3 scripts/u6_rehearsal.py negative`, `suite` and `data`.
- `alembic heads`, clean and repeated `alembic upgrade head`, populated predecessor, unversioned, missing-object, duplicate, additional schema/view, UNLOGGED relation, NULL and nonintegral data, downgrade and purge cases.
- `python u0_probe.py`, `python -m pytest -q app/tests/test_u0_safety.py`, `python -m pytest -q`, `python -m pip check`; paired U1 HTTP/OpenAPI and wire captures.
- On the final fixture, the source was 9,241,455 bytes with 15 rows in 13 tables. The source fence through first PG19 CRUD took 13.261 seconds, native rollback through CRUD took 6.395 seconds and post-write reconciliation through CRUD took 14.829 seconds. These are synthetic timings.
- All-table PG12/19 catalog and data comparisons, separate application reads/writes, interrupted restore, revoked and crossed approvals, same backing volume, native rollback with PG12 offline and complete post-write reconciliation. Both normal-overlay checks also reject the retired restore administrator. Both versioned Alembic paths refuse a misbound serial.
- Redis and both worker overlay render-only regressions using inert volume names. The U6 result and independent report give the command outputs, exact revisions and limits.

## Risk notes

PG12 and PG19 volumes have different layouts. A new installation or restore needs explicit preparation. Unknown schemas and unavailable extension/privilege mappings require review. A database with new writes requires complete reconciliation before reopening PG12. No production migration, deployment, provider or mobile tests were run.

PlaySpec task `supero-stack-upgrade-u6`. Required base `master`, including U5 merge `e3d9e6359e4c85d65855813c9720dab8515c78d3`.
