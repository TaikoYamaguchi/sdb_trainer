# U5 Celery and Redis

Issue #10 uses mono-spec task `supero-stack-upgrade-u5` on `agent/issue-10-supero-u5`. The product revision is `131b58b9c02573f60d02f600e577e56a9346f3ad`, descended from U4 merge `5052a8a1979d1bfe7104181bef20de2a05f048eb`. The backend and worker match `e89b1c16`. The final product revision checks the complete Redis persistence directory before admitting a volume and refuses a torn final AOF command. The [spec](spec.md), [plan](plan.md) and [delivery decision](../supero-stack-upgrade/u5-delivery-decision.md) define the U5 async part of G6.

## What changes for users

Saving a workout or posting a comment commits its push intents in the same database transaction. The worker sends the original workout, comment and first-mention text to the eligible recipient. A duplicate broker message after recorded success causes no additional POST. After an uncertain send, the worker can use the remaining slots to reduce missed pushes. This can produce duplicate notifications. Exhaustion can leave a notification missing.

| Changed source | Behavior |
|---|---|
| `backend/app/db/models.py`, `notification_delivery.py` | Two additive tables persist each intent and its numbered reservations. The scanner revisits published, unfinished intents. One PostgreSQL lock per intent fences competing workers. The worker holds destination and source locks during dispatch. Contested producer writes defer delivery. |
| `crud_history.py`, `crud_comment.py`, `crud.py`, `main.py` | The old callback and inline sends are removed. A hidden workout, ineligible recipient or expired intent suppresses the push. A cleared, reassigned or shared destination holds its original intent. The authenticated mobile registration route can release it after confirming exclusive ownership. |
| `backend/app/core/firebase.py` | The existing service identity supplies a bearer token. Each reserved slot permits one FCM HTTP v1 POST. Credential refresh is separate. The HTTP session disables redirects and transport resends. An interrupted reservation remains ambiguous. |
| `backend/app/tasks.py`, `core/celery_app.py`, `worker.py`, `docker-compose.yml` | The original JSON route, example task and API response are preserved. A PID 1 supervisor runs the prefork worker and database scanner. Redis uses its independently pinned server digest and synchronous AOF. Startup refuses unconverted RDB-only storage, incomplete manifests and a torn AOF tail. |
| `backend/app/tests/test_u1_transactions.py` and `evidence/` | The four existing workout cases retain their response, data and notification assertions. Their interception moved to the consumer. Additional fixtures exercise the real API, worker, recording receiver, Redis and old registry. |

## Receiver and worker observations

A fresh fixture ran Python 3.15.2, Celery/Kombu 5.7.0, redis-py 8.2.0, Redis server 8.12.1, Firebase Admin 7.8.0 and requests 2.34.2 on Linux arm64. The current project pins already matched the two Python client releases. The Redis index digest is `sha256:0bcd6f821eb9c2f05eb90b2442f3dde12785a76d006f57b1c524a2ced486ff96`. PyPI's Celery classifiers end at Python 3.14. The tagged release/CI evidence and the prefork runs qualify this scenario on 3.15.2. The amd64 descriptor was checked in the registry. Runtime qualification was arm64. [Release evidence](evidence/candidate-registry.json) · [Prior tagged CI and license inspection](evidence/registry.json)

| First or repeated send condition | Actual POSTs | Receiver accepts | Final database state |
|---|---:|---:|---|
| Ordinary success | 1 | 1 | accepted |
| Explicit retryable rejection then success | 2 | 1 | accepted |
| Accepted, reply lost, then success | 2 | 2 | accepted |
| Reply lost before acceptance, then success | 2 | 1 | accepted |
| All three accepted and every reply lost | 3 | 3 | unknown |
| Three lost replies with zero accepts | 3 | 0 | unknown |
| Three explicit rejections | 3 | 0 | failed |
| Permanent invalid destination | 1 | 0 | failed |
| Authorization rejection, then success | 2 | 1 | accepted |
| Longer provider delay, then success | 2 | 1 | accepted |
| Redirect, then a later successful slot | 2 | 1 | accepted |
| Delayed POST accepted, worker killed, next slot succeeds | 2 | 2 | accepted |

The author run waited 301.56–301.57 seconds between the second and third receiver observations. The longer provider delay was 66.94 seconds. After a delayed POST and worker death the next POST arrived 64.93 seconds later. The independent replay measured the same counts with 24 competing envelopes, 12 post-terminal duplicates and final ready/unacked/index counts of 0/0/0. A separate generated identity signed an OAuth assertion. One failed refresh response and one successful refresh produced two OAuth POSTs. The FCM receiver returned 401 after exactly one send POST. The existing baseline receipt shows how the old SDK could send twice within one call. [Candidate matrix](evidence/candidate-matrix.json) · [Independent replay](evidence/independent/index.json) · [Credential transport](evidence/candidate-credential.json) · [Old SDK control](evidence/sdk-retry.json)

Each real producer lost its first envelope after the Redis pop and before the worker recorded a reservation. The scanner recovered each already-published intent. The observer correlated the original and replacement IDs, one acceptance, a direct ACK, and empty broker indices. The original token owner resumed through `PATCH /api/v1/user/fcm_token`. A reassigned token stayed held and an expired intent remained suppressed. The separate envelope probe observed HTTP 200, the exact JSON example result and direct ACK. An expired raw task never entered its body. A malformed envelope failed and was acknowledged. [Producer recovery](evidence/candidate-producer-boundaries.json) · [Envelope receipts](evidence/candidate-envelopes.json)

The forced failure after flushing both comment intents left the comment and intent counts unchanged. A conflicting source write deferred dispatch without spending a slot. Hiding a workout after its first rejection suppressed its retry. Worker death after a recorded success produced a redelivery and one lifetime POST. A five-second hard timeout after receiver acceptance produced an orphaned slot followed by successful recovery. A later permanent rejection preserved an earlier unknown outcome. The independent watchdog control processed five delayed tasks over 82 seconds on a single healthy boot. [Transaction and crash receipts](evidence/candidate-edge-cases.json) · [Independent watchdog backlog control](evidence/independent/backlog.json)

The watchdog fenced the dead parent and the live nonconsumer in both overlays. Every old Docker host process identity disappeared from the replacement. Development stayed stopped until manual restart in its test project. Production's configured restart policy restarted the worker once per fault. Replacement readiness took 1.66–2.48 seconds. The accepted first POST followed by worker death produced two accepts and terminal recovery within 62.67 seconds of readiness. Both stalled-parent cases recorded their sole POST after replacement and reached terminal disposition within 1.17 seconds. Each original reserved ID was acknowledged and the three broker counts ended at zero. [Worker process and receiver receipts](evidence/candidate-overlays.json)

## Cutover and backout

Fence the producers, scanner and existing consumers before taking a persistence copy. Record pending envelope IDs, payload checksums, delayed work, unacked indices, and PostgreSQL intent and slot counts. Retain the original volume and old image identities. Import a verified old RDB into a fresh candidate volume with AOF initially off and client intake fenced. Compare the pending IDs, enable AOF with synchronous fsync, wait for a successful rewrite, then restart with the candidate command and compare the IDs and bytes again. Unexpected storage or an unexplained difference keeps intake closed.

For backout, fence new producers. Account for candidate-only work in the queue and database, including future retry deadlines. Drain it with a compatible worker or preserve its original intent, attempt journal and envelope under a fenced compatible owner. Held and exhausted records retain their disposition. Restore old-format persistence to a fresh old volume. Keep retired consumers and copied envelopes fenced. The legacy worker cannot consume either new task name. A successful restore of a synthetic legacy task qualifies only the tested backout case.

Formal review of the earlier candidate found that the Redis entrypoint could admit an unlisted incremental AOF. An interrupted-copy test reproduced the stale queue with the earlier command. The current command checks the manifest against every directory entry, refuses the incomplete copy and a dangling link before serving, and preserves the unlisted segment byte-for-byte. A complete copy delivered and acknowledged the pending incremental ID. A second session independently reproduced the earlier data loss and both corrected refusals. It verified the retained segment checksum, successful intact replay and owned cleanup. A structurally valid but stale backup still requires the external checksum and ID comparison. [Independent partial-copy replay](evidence/independent/corrected-backout.json)

A later independent review found that Redis could truncate an incomplete final command even with a complete manifest. The test cuts the last queue write inside the pending task ID. With the previous setting, Redis rewrote the segment and served an empty queue. With `aof-load-truncated no`, Redis exited before serving and the copied segment retained its SHA-256. The same ID on the intact copy completed and was acknowledged. Two independently owned fixtures reproduced both outcomes. A stale copy ending on a valid command boundary still requires comparison to the fenced source. [Earlier branch finding](https://github.com/TaikoYamaguchi/sdb_trainer/blob/1cdf3548b5a39b6f2a31f3190924e9ac80bed5b5/docs/features/supero-stack-upgrade-u5/final-branch-review.md) · [Independent torn-tail receipt](evidence/independent/torn-backout.json)

In the rehearsal the normal candidate refused unconverted storage. A pending task survived the fenced RDB import, completed AOF rewrite and candidate restart with byte-identical JSON. Both the candidate and separately restored old broker delivered the original ID to their respective test worker. These copies ran sequentially on isolated fixtures. The old worker rejected both new task names. [Cutover and rollback receipt](evidence/candidate-backout.json) · [Independent rollback](evidence/independent/backout.json)

A separate candidate fixture fenced new work with one ready envelope, one unacked reservation and one future database retry. The compatible scanner and worker drained all three real intents. Each had one receiver acceptance, with zero ready, unacked or index entries at handoff. Only then did the old worker join the fixture. It consumed a fresh API example and acknowledged it. The three database histories had identical checksums before and after the old worker ran. [Product drain](evidence/candidate-drain.json) · [Legacy handoff](evidence/candidate-drained-legacy.json)

## Reproduce the isolated tests

Run from the registered issue worktree. Each suite uses a fresh identity from `prepare`. G0 checks run before application import or discovery. The helper validates the local Colima endpoint, project labels, exact internal network, absence of published ports, and volume identity.

```sh
evidence=docs/features/supero-stack-upgrade-u5/evidence
python3 scripts/u0_negative.py
python3 "$evidence/transport_guard.py"
python3 "$evidence/candidate.py" prepare
# Use the 12-hex token printed by this invocation.
python3 "$evidence/candidate.py" run "$token"
python3 "$evidence/run_product.py" "$token" matrix
python3 "$evidence/candidate.py" cleanup "$token"
```

Repeat the prepare/run/cleanup sequence for `boundaries`, `edges`, `envelopes` and `drain`. Use `python3 "$evidence/overlay_qualification.py" "$token"` on a fresh fixture for the two worker overlays. For the old registry and signer checks, use `python3 "$evidence/product_backout.py" "supero_u0_${token}_runner"` and `python3 "$evidence/run_credential.py" "supero_u0_${token}_runner"` with the staged image. After the drain command, run `python3 "$evidence/drained_legacy.py" "$token" "$drain_receipt"` before cleanup, passing the JSON path saved from that run. Only test-owned resources participate. The independent report lists its exact invocations and fixture IDs.

The standard runner executes `python --version`, `python -m pip freeze`, `python -m pip check`, `python u0_probe.py`, `python -m pytest -v --tb=line app/tests/test_u0_safety.py`, and `python -m pytest`. The clean builds passed. The guarded import observed create/create/drop on the verified test target with zero credential reads or provider calls. Six positive G0 tests and all 50 backend tests passed. The 58 negative G0 cases and six extra transport-target rejections recorded zero forbidden effects. The Flutter and npm suites were outside this backend change. The runtime receipt verifies that every staged backend source matched the final product bytes and that the five measured projects were absent after cleanup. [Candidate hashes, freeze and command results](evidence/candidate-runtime.json)

The initial backend run used the existing `scripts/u0_baseline.py` helper with the candidate Redis digest supplied at prepare time. Its exact prepare command was `python3 -c 'import sys; sys.path.insert(0,"scripts"); import u0_baseline as b; b.REDIS_IMAGE="redis:8.12.1@sha256:0bcd6f821eb9c2f05eb90b2442f3dde12785a76d006f57b1c524a2ced486ff96"; sys.exit(b.main())' prepare`, followed by `python3 scripts/u0_baseline.py run "$token"` and `cleanup "$token"` using the same script. The final fixture helper additionally projects the product Redis startup command. The HTTP smoke invocation was `python3 "$evidence/run_product.py" "$token" example`. The final `envelopes` case adds direct ACK and expiry observation. Source checks included Python AST parsing of changed backend and evidence modules, JSON parsing, independent receipt hash verification, and `git -c core.whitespace=cr-at-eol diff --check` for the repository’s existing CRLF files.

The first receipt parser encountered application logging before JSON. Early receive-gap trials observed Celery startup traffic or missed the blocked pop. Another ownership test called the unversioned email route. These failed fixtures were corrected and rerun against the real worker and mobile registration path. A separate overlay assertion used an unstable PID-namespace inode. The replacement check uses Docker host process identities, process start times, the container start time and a fresh boot probe.

## Focused tests

The focused-test phase repeated the 58-case G0 rejection probe and six transport-target checks. It also checked the 12 receiver-count pairs against the raw matrix, parsed the evidence drivers, and matched every backend and Compose file to the measured candidate hash. The earlier real-worker cases cover the changed behavior and its failure paths. The separate focused-test review records its fresh backend and envelope replay, including the API return, direct ACK, expired task and rejected wire version.

## Branch review

The comparison base is the fetched U4 merge `5052a8a1979d1bfe7104181bef20de2a05f048eb`. The final refactor pass retained the twelve measured backend, test and Compose files. The reservation commit, send transaction and external acknowledgment form separate crash boundaries. Combining them would change the recovery behavior covered by the tests. Formatting the legacy CRLF modules would add unrelated changes. After the torn-tail correction, all five isolated product suites repeated on the stricter Redis startup command. The independent focused-test and branch checks bind their conclusions to the revisions recorded in their review reports. [Focused-test review](focused-tests-review.md)

## Verification limits

U5 qualifies the isolated async paths on the measured candidate. A production service-account grant, live FCM acceptance, device display, loaded multiworker deployments, abrupt host/storage loss, deployed Redis persistence and a production drain were outside this run. The longer shared user-registry lock can delay user writes for a bounded send. Rollout requires the operator to verify actual storage, capacity, compatibility and license suitability. U4's separate progression decision and the previous U1 HTTPX intermediate pin remain scoped to their recorded decisions. The U9 final checks and U6's dependency on an actual reviewed U5 merge remain open.

## Draft pull request

[Draft PR #21](https://github.com/TaikoYamaguchi/sdb_trainer/pull/21) targets `master`. The [independent branch review](final-branch-review.md) records the resolution of both Redis persistence findings. The reproduction commands, cutover checks and limits above are specific to U5 and are kept with this feature. The final independent review of the published PR head is recorded on [issue #10](https://github.com/TaikoYamaguchi/sdb_trainer/issues/10).
