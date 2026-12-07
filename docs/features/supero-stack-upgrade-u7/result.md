# U7 proxy and administration qualification

Issue #12, PlaySpec task `supero-stack-upgrade-u7`, starts at the U6 merge `4aa8afd20351362ce2c3f636977f9c01d5471cc8`. The U7 branch preserves the admitted PG19 data/control pair and the U5 worker supervisor. The tests use generated data on a host-local Linux ARM64 Colima engine.

## Product changes

- Base Compose pins Nginx 1.30.8 and pgAdmin 9.19 to the U0 multi-platform indices. The dev and prod overlays retain the original port numbers. The published pgAdmin ports now bind to loopback. PostgreSQL's TCP check authenticates to its own service, Redis answers PING, the worker reports current-boot consumption and the backend and proxy serve HTTP readiness probes. The build script waits for startup. [Release metadata](evidence/release-check.json)
- Nginx resolves the backend through Docker DNS, supports an explicitly selected TLS listener, retains the 50 MiB request limit, and rewrites same-authority redirects to preserve the public scheme and port. Nginx retains the access log format and paths while omitting raw queries and referrers. Uvicorn omits its duplicate request log.
- The backend checks the role/name marker of each external media volume. pgAdmin checks its retained store, SQLite integrity and an active internal administrator before starting the vendor image. Production SQLAlchemy sessions pre-ping pooled connections and retry narrowly classified connection-opening errors for a short restart. Every guarded attempt checks its target. The retry ends before executing any user transaction. [Runtime inputs and rollback](runbook.md)

## Verification boundaries

`python3 scripts/u6_rehearsal.py negative` passed the 58 U0 and six U6 preconnection refusal cases. `scripts/test_backend.sh -q` passed the original 50 tests with 20 warnings. After the added engine guard regression, `scripts/test.sh -q` passed 51 with the same 20 warnings. Both shell entrypoints use a freshly allocated PG19 fixture and preserve pytest arguments. The six service qualification uses separate databases. [Independent G0 review](g0-review.md)

The Compose v5.8.1 plugin was downloaded into a private workspace and verified against the U0 SHA256. The runner executed the following commands with an empty environment file, synthetic inputs and an explicit project and local socket. `config --format json` supplied the models for the isolated rehearsals.

```sh
docker compose --env-file /dev/null -f docker-compose.yml -f docker-compose.dev.yml config --quiet
docker compose --env-file /dev/null -f docker-compose.yml -f docker-compose.prod.yml config --quiet
python3 scripts/u7_stack.py dev
python3 scripts/u7_stack.py prod
```

The first dev/prod runtime captures exposed one HTTP 500 each during PostgreSQL restart. The original pgAdmin test client also used the wrong form endpoint and omitted the authenticated CSRF token. Both findings were carried forward into the normal service tests. Independent review identified public redirect handling, a busy worker's pre-probe consumption, secret-log coverage for replaced services, and the need to compare a post-restart nonce and committed view count. [Source review](implementation-static-review.md)

`sh -n nginx/start.sh`, `sh -n scripts/start-media.sh`, `bash -n scripts/build.sh`, targeted `python3 -m py_compile`, and `git -c core.whitespace=cr-at-eol diff --check` passed. Plain `git diff --check` reported CR endings in the existing tracked Compose file convention. npm was skipped because the scripts directory has an empty lock and no package manifest. Flutter, native/device/provider, ELK search, representative load, production data recovery and deployment were outside this U7 rehearsal. The production CPU, certificate, stores and recovery objectives remain unverified. Issue #14 retains operational G5.

## PostgreSQL restart correction

A later prod-policy rehearsal at ba5bdb19 still recorded a 500 on a database-backed video request. The independent reviewer withheld approval. A diagnostic captured a connection loss inside a running SQL query. Retrying a connection before dispatch cannot recover that query safely. The corrected Compose path brackets each HTTP transaction with a shared lock on a project-local volume. At planned shutdown the database service withdraws admission, waits for active requests to finish, and then forwards SIGINT. Admission reopens only after PostgreSQL accepts an authenticated TCP query. The API returns 503 after 50 seconds of closed admission. [First independent runtime findings](implementation-review.md)

The corrected implementation at 7b40fe3e also retains the real U6 restore-rehearsal entrypoint. A stop during the pre-postmaster shell closes the admission path. A coordination volume backed by either PostgreSQL storage root is rejected before any file can be written. Independent G0 review checked the generated storage, network, SQL target and child process boundaries. Static review closed the three implementation findings. [Source review](implementation-static-review.md) · [Fixture safety review](g0-review.md)

| Changed area | Files |
| --- | --- |
| Service settings and proxy | All three docker-compose files, nginx/nginx.conf, nginx/conf.d/default.conf, nginx/start.sh, nginx/CLAUDE.md |
| Admission and readiness | pgadmin/start.py, scripts/start-media.sh, scripts/postgres-drain.sh, backend/app/core/request_drain.py, backend/app/main.py, backend/app/db/session.py, backend/app/worker.py |
| Reproduction and entrypoints | scripts/build.sh, scripts/test.sh, scripts/test_backend.sh, scripts/u6_rehearsal.py, scripts/u7_stack.py, scripts/u7_checks.py, scripts/u7_drain_checks.py, backend/app/tests/test_u0_safety.py |
| Qualification records | This feature directory contains the specification, plan, reviews, local reproduction guide and sanitized test evidence. |

The author prod-policy run returned HTTP 206 to both eight-byte range requests and committed exactly two view increments. The old postmaster drained for 12.53 seconds, shut down in 0.02 seconds and reopened authenticated admission 0.33 seconds later. In a separate deliberately closed interval the client received 503 at 50.04 seconds, the view count stayed unchanged and an exclusive lock was immediately available. All five sampled reads during the other restart checks returned 200. Sessions before and after were two idle and zero idle-in-transaction. The fixture containers, networks and volumes were removed. Local synthetic image tags and private rehearsal receipts were retained. The original local result SHA256 is dd692cd72416dadf0df946f73a1602aae47604ffb68351ab4afaf72a128d510d.

The build entrypoint passed a private command-shim check for both overlays. Each invocation waited first on PostgreSQL and then on the full stack, propagated a simulated exit 17 from the first call, and rejected an unknown environment with exit 2 before calling Docker. The normal build command targets externally provisioned stores. Only isolated Compose projects were started here.

During the U6 compatibility runs, the local Docker engine occasionally kept an attached one-shot client open after its process had exited. Before releasing an attachment, the executor checked its exact fixture identity and confirmed that it had zero live processes. The subsequent rehearsal assertions and ownership checks remained enabled. Elapsed times from those runs cannot establish an operational recovery target.

Two separate runs of `python3 scripts/u6_rehearsal.py data` passed. Both restored the synthetic PG12 source to PG19 and rehearsed rollback against matching 13-table, 15-row manifests. The real dev and prod entrypoints accepted the verified pair and rejected missing, mismatched, revoked and stale admission. Post-write reconciliation had zero outstanding rows. The reviewer also independently checked six backup hashes per run and confirmed no labeled container, network or volume remained across the eight allocated groups. [U6 regression review](u6-regression-review.md)

## Independent corrected overlay results

| Through the service entrypoints | Dev | Prod |
| --- | --- | --- |
| Held request and queued request | 206 and 206, +2 committed views | 206 and 206, +2 committed views |
| Seconds to drain, stop and reopen | 12.55 / 0.03 / 0.33 | 12.49 / 0.03 / 0.33 |
| Closed-admission response | 503 at 50.04s, +0 views | 503 at 50.09s, +0 views |
| Other sampled reads during PG, Redis and worker restarts | All 200 | All 200 |
| Idle / idle-in-transaction, before and after | 2 / 0 | 2 / 0 |

Both overlays qualified a 49 MiB video upload and byte-identical retrieval after backend replacement, an authenticated resized image round trip, HTTP 413 for an oversized body, and a genuine upstream timeout. An authenticated pgAdmin session queried the fixture database after pgAdmin replacement. Anonymous and incorrect-password access failed. Neither overlay left any owned container, network or volume. The independent backend suite passed 51 tests with 20 warnings. [Corrected runtime review and evidence](implementation-review.md)

## Focused verification

On the corrected product, `scripts/test_backend.sh -q` independently of the stack fixture passed 51 tests with 20 warnings in 4.38s after the 64 preconnection checks. The new engine-lifetime safety test rejects an unguarded DBAPI connection if test mode disappears after initialization. The service tests drive the actual HTTP and pgAdmin routes across replacement, hold a real row during a restart, time the exhausted-waiter response and check the resulting database state and lock release. Existing focused coverage was retained. Full suite transcript SHA256 e8f0f7045fcb7e107947bc81f601f714c934156aacf81ef57a06e19259c112fd.

## Final branch review

Compared the service and fixture changes with origin/master at 4aa8afd2. The normal entrypoints still use the code exercised at 7b40fe3e, including their shutdown and cleanup paths. The focused reviewer additionally verified cancellation both while waiting for admission and after admission, and ran seven safety tests. The service boundaries and fixture separation already follow the reviewed plan. This phase adds review records only. Formatting across the existing Compose files would create unrelated CRLF churn. [Focused verification](focused-tests-review.md)

[Draft PR #23](https://github.com/TaikoYamaguchi/sdb_trainer/pull/23) targets master from agent/issue-12-supero-u7. The runbook and the proxy directory guide contain the reusable service-specific guidance. Existing repository-wide G0 and independent-review instructions apply to future phases. The registered issue worktree retains the issue branch for the queue handoff.
