Fixes #12

## Summary

Pins Nginx 1.30.8 and pgAdmin 9.19 to the U0 release digests and qualifies the base, dev and prod Compose configurations. Nginx follows backend address changes, preserves the public scheme and port on redirects and supports optional TLS on the existing HTTPS port. pgAdmin management binds to loopback and retains its account and database registration across replacement.

An ordinary PostgreSQL restart can interrupt a request after SQL has begun. The new entrypoint withdraws HTTP admission, drains active transactions, forwards fast shutdown and reopens admission after an authenticated query. A held video request and a queued request both completed through Nginx on each overlay, with exactly two view increments. The API and proxy preserve uploaded files on the original application paths across backend replacement.

## Changed files

- The three root Compose files define image pins, storage, port bindings, health checks, dependency ordering and stop budgets.
- `nginx/{nginx.conf,conf.d/default.conf,start.sh,CLAUDE.md}`, `pgadmin/start.py`, `scripts/start-media.sh` and `scripts/postgres-drain.sh` implement and document startup, routing and storage admission.
- `backend/app/{main.py,core/request_drain.py,db/session.py,worker.py,tests/test_u0_safety.py}` implement request admission, guarded connection opening, worker readiness and the safety regression.
- `scripts/{build.sh,test.sh,test_backend.sh,u6_rehearsal.py,u7_stack.py,u7_checks.py,u7_drain_checks.py}` provide the normal shell entrypoints and isolated rehearsals.
- `docs/features/supero-stack-upgrade-u7/` contains the runbook, specification, plan, result, independent reviews and sanitized receipts.

## Tests run

- `python3 scripts/u6_rehearsal.py negative` passed 64 preconnection checks. `scripts/test.sh -q` and `scripts/test_backend.sh -q` passed 51 backend tests with 20 warnings on the corrected product. The focused reviewer ran seven safety tests and checked cancellation on both waiting and admitted requests.
- `python3 scripts/u7_stack.py dev` and `python3 scripts/u7_stack.py prod` used the verified Compose v5.8.1 plugin. Each ran `docker compose --env-file /dev/null -f docker-compose.yml -f docker-compose.<overlay>.yml config --quiet`, then tested its six services in a fresh internal project. Both completed a 49 MiB upload and retrieval, rejected an oversized upload with 413, exercised TLS, forwarding and timeout behavior, and queried the generated database through pgAdmin after replacement.
- Independent runs returned 206 to both requests across the planned PostgreSQL restart. An intentionally unavailable database admission gate returned 503 after 50.04s in dev and 50.09s in prod, with zero database mutations. Other sampled DB, Redis and worker restart reads returned 200. The fixture containers, networks and volumes were removed. Local synthetic image tags and private rehearsal receipts were retained.
- Two `python3 scripts/u6_rehearsal.py data` runs passed the PG12 to PG19 restore, rollback and post-write reconciliation. The local Docker engine held some one-shot attachments after their processes exited. Releasing those verified empty fixture clients allowed both rehearsals to finish. Shell syntax, targeted Python compilation, build-wrapper exit propagation and the CRLF-aware Git diff check also passed.

## Risk notes

Qualification covers Linux ARM64 on local Colima, generated credentials and a bounded planned stop. Before any separately authorized operational cutover, the actual storage identities, certificates and workload recovery objectives need verification. Preserve the existing media, pgAdmin store and admitted PostgreSQL volumes for rollback. Operational G5 is tracked in #14. AMD64 runtime, ELK, Flutter, native devices, providers and deployment were outside this rehearsal. npm has no scripts manifest in the affected directory.

PlaySpec task `supero-stack-upgrade-u7`. Base `master` includes the U6 merge `4aa8afd20351362ce2c3f636977f9c01d5471cc8`.
