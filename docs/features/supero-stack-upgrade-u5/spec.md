# U5 Celery and Redis delivery specification

Issue #10, mono-spec task `supero-stack-upgrade-u5`, registry phase 6. The implementation base is U4 merge `5052a8a1979d1bfe7104181bef20de2a05f048eb`. The total specification and phase plan match the issue SHA-256 values `5d8bfe4289828a52e6eaae331cf4df0450e9a8aa844c9c032ae59b7c39f60dfa` and `85b56e29f6cdc4ec4dd0bbd090f48895a2352e195bb4dcb67409291854cfc3ac`. PR #20's progression decision applies to U4. U5 owns G1 for its dependencies and the async part of G6.

People should receive each intended workout, comment or mention notification once when a broker or worker restarts. The proposed worker must preserve the existing API, recipients, display text, queue and encoding. The current Firebase send interface leaves one design decision open before implementation.

## Current entry points and structured evidence

| Source and field | Observed value at the base | U5 use |
|---|---|---|
| `backend/app/main.py`, `GET /api/v1/task` | Publishes `app.tasks.example_task` with positional `["Hello World"]` and returns HTTP 200 with `{"message":"success"}` | Preserve the API. Observe the worker return independently of the response. |
| `backend/app/core/celery_app.py`, `backend/app/tasks.py`, base Compose worker | `redis://redis:6379/0`, `app.tasks.*` routed to `main-queue`, `acks_late=True` on the only registered app task, `-Q main-queue -c 1`. Observed envelope content type `application/json`. No configured result backend. | Retain queue, JSON, existing task name/arguments and result string. |
| `backend/requirements.txt`, U1 pip freeze | `celery==5.7.0`, `redis==8.2.0`, resolved `kombu==5.7.0`, `billiard==4.3.2`, `amqp==5.4.2`, `vine==5.1.0` | Direct pins already match the current PyPI releases. Check clean resolution/pip check and prefork-worker behavior on Python 3.15.2. |
| `docker-compose.yml`, `services.redis`, dev/prod overlays | Floating `redis`, named `redis-data:/data`. Overlays set ports and prod restart behavior. U1's isolated regression fixture identifies Redis 7 by digest. Deployed server digest and queue contents are unknown. | Freeze server independently of redis-py. Only use fresh test-owned volumes. |
| `evidence/registry.json`, Redis release/tag | 8.12.1 supersedes U0 candidate 8.12.0. Official index `sha256:0bcd6f821eb9c2f05eb90b2442f3dde12785a76d006f57b1c524a2ced486ff96`, separate Linux arm64/amd64 descriptors. | Proposed image pin. Tagged Redis license offers RSALv2, SSPLv1, AGPLv3. Deployed environment and distribution suitability remain unverified. |
| `crud_history.create_history`, `main.db_session_middleware` | `POST /api/historycreate` creates a row, resolves follower tokens from `User.liked` and adds an in-memory `after_commit` callback. The callback uses asyncio and Firebase. Firebase errors are swallowed. Rollback clears the callback. | Keep committed-only dispatch, skip absent users/tokens, preserve nickname title/body and existing anonymous behavior. A crash after commit can lose the callback. |
| `crud_comment.create_comment`, `POST /api/comments` | Sends inline before request commit. A non-self comment can notify the history owner. The first `@(\w+)` can independently notify the matched user. Missing mentioned user can raise on token access. | Distinguish the two intended messages by kind, preserve their titles and body. Skip unresolved/ineligible recipients. Rolled-back comments must produce zero pushes. |
| `app/core/firebase.py`, Flutter `main.dart` and `firebase_fcm.dart` | Sender calls `messaging.send(message)` with notification text and an installation token. The recipient sees a display notification. Tap handling uses the Firebase message ID and session receipt. | Every retry must count external accepts with the real provider's semantics. The popup CRUD in `crud_notification.py` writes announcements and does not send these pushes. |

The tagged Celery release notes list CPython 3.15 and the tagged Linux CI matrix includes it. PyPI classifiers end at 3.14. Redis-py lists 3.15. A passing runtime experiment qualifies the observed combination for that scenario. Keep broader support unqualified where evidence is missing. Preserve the U1 Firebase Admin/HTTPX intermediate decision.

## Proposed producer and worker contract

1. Store durable notification intent atomically with the originating history/comment write. A logical intent is keyed by the committed entity ID, notification kind and intended recipient. Multiple deliveries of one intent share that identity. Comment and mention are distinct existing messages even when addressed to the same person. A unique database constraint must survive concurrent writes and process restarts. An in-memory after-commit callback alone is insufficient.
2. Recover committed, unfinished intents after publisher or Redis interruptions. Use an idempotently repeatable relay that publishes only a versioned logical identifier on the existing JSON route. A wakeup after commit may shorten latency. A periodic scanner must also reach missed wakeups and interrupted publishes. Preserve API response bodies, ownership rules and transaction rollback. Resolve current recipient eligibility before dispatch, including cleared or reassigned tokens, without sending to a different owner or exposing tokens in queue payloads or logs.
3. Consume with late acknowledgment, bounded time limits, recovery after worker loss and backoff for known transient failures before acceptance. Relate visibility timeout to the maximum task duration and retry scheduling so intentional backoff does not multiply concurrent sends. Use durable state for duplicate and concurrent deliveries. A stale lease, task ID or broker ack alone cannot establish whether Firebase accepted a previous send. Track invalid tokens, revoked recipients and deliberately expired intents explicitly. Do not silently expire an ordinary notification as a substitute for successful delivery.
4. The success condition is one external acceptance for each eligible committed intent across the required fault cases. The G6 mock must reflect non-idempotent sends and expose effect counts to the test observer. It must not grant the sender a status lookup or idempotency feature absent from the production contract. Device delivery, transport outages and OS rendering introduce separate qualifications. The U5 blocker below already occurs at the earlier external-acceptance boundary.

## Unresolved send outcome

If the worker stops while awaiting the provider, a durable outbox can prove the intent exists. It cannot distinguish a request that failed to reach the provider from an accepted request whose response never reached durable storage. Both leave an unacknowledged Celery delivery and the same local send state. Retrying risks a second acceptance. Suppressing retries risks an unsent notification. The FCM v1 send request has a message and optional validation flag. The provider assigns the output message name. Collapse keys replace still-pending messages and cannot retract a notification already delivered. Existing clients can display a background notification before any Dart callback can check an application key. [FCM send method](https://firebase.google.com/docs/reference/fcm/rest/v1/projects.messages/send) · [Message resource](https://firebase.google.com/docs/reference/fcm/rest/v1/projects.messages) · [Collapse behavior](https://firebase.google.com/docs/cloud-messaging/customize-messages/collapsible-message-types) · [Display handling](https://firebase.google.com/docs/cloud-messaging/customize-messages/set-message-type)

The disposable experiment uses the two base app task/config modules, a real broker, a real worker and a non-idempotent provider substitute. The observer blocks the first attempt before its return and kills the worker. Kombu restores the unacked delivery after the two-second test visibility timeout. The recovering sender sees only its durable `uncertain` marker and the redelivered task. The observer alone measures first acceptance and the number of effects.

| First call accepted before kill | Suppress redelivery's send | Retry redelivery's send |
|---|---:|---:|
| No | 0 | 1 |
| Yes | 1 | 2 |

All four deliveries were redelivered and acknowledged. The legacy example task also succeeded. The experiment uses a solo worker to make whole-worker death deterministic. Its two-second timeout is specific to the experiment. The source, pinned runtime and cleanup receipt are in [the worker evidence](evidence/worker-probe.json). The G0 negative run covered 58 checks with zero forbidden effects. [G0 evidence](evidence/g0-negative.json)

**Decision required.** Preserve strict acceptance if an approved downstream interface provides caller-keyed, retry-safe acceptance or a definitive query by intent ID that covers in-flight requests. A durable inbox plus revised client presentation is a separate cross-layer design that changes what the guarantee measures and must cover existing installations. Alternatively, the owner can explicitly select a bounded ambiguity policy and state its user-visible consequence (possible missed push or possible duplicate). Until the delivery contract is decided, strict G6 and U5 publication remain blocked. U4's progression exception did not change this requirement.

## Remaining qualification and rollback

| Check on the implemented candidate | Required observation |
|---|---|
| G0 and API | On a new allowlisted project, repeat negative checks before app import or discovery. Check actual request/fixture binds, provider-disabled paths and cleanup. Run the full backend suite. Compare history, comment and mention HTTP inputs/outputs and all three real producer paths, including commit failure, invalid/empty recipient and token revocation. |
| Broker and worker | Trace the HTTP example through publish, queue, consume, return and ack. Trace actual notification intents through publish and worker dispatch to a recording non-idempotent provider. Test duplicate/concurrent delivery, known pre-accept failure and backoff, worker child and whole-worker death before send, at ambiguous acceptance and after recorded success, visibility redelivery, time limits and explicit expiry. Verify rows, exact effect counts and ack state independently. |
| Persistence and config | Check the rendered base+dev and base+prod Redis/worker configs with inert inputs. Use only a separate internal test network, unique volumes and synthetic recipients for execution. Interrupt and restart Redis, preserve queued and unacked tasks, reconcile committed unpublished intents, compare persisted state and effect counts after recovery. Capture exact candidate platform/digests and clean dependency check. |
| Backout | Capture the old pinned test worker/client/image and broker persistence backup. Rehearse restore to a fresh compatible old-version volume. Test the legacy example payload on both worker versions and each new payload against the old registry. The base worker recognizes only the example task. Prevent mixed-version consumption of unknown messages. Stop new publishers, reconcile database intents and drain or preserve ready, delayed and unacked new tasks using a compatible worker before restoring old consumers. Verify no loss/duplicates. A running production digest or successful downgrade of a new RDB format must never be assumed. |

No operational drain, provider call, deployment, destructive broker command or migration is part of this investigation. Real production topology and credentials are unnecessary for the isolated evidence.

## Baseline reproduction

The existing isolated Python 3.15.2 backend suite passed 50 tests with 22 warnings. Six positive G0 tests and pip check passed. On the pinned U1 Redis 7.4.12 fixture, two HTTP calls in separate probe runs each produced exactly one legacy envelope. The normal prefork worker consumed each and returned the expected value. The second receipt records its task ID, payload, return and final empty ready/unacked counts. The four synthetic ambiguity runs above used the candidate Redis 8.12.1. [HTTP receipt](evidence/http.json) · [Backend commands and log hashes](evidence/backend-baseline.json)

Commands used from the issue worktree follow. The harness generated the baseline token shown. A replay must use its own newly generated token and verified resources. The guarded harness ran `python --version`, `python -m pip freeze`, `python -m pip check`, `python u0_probe.py`, `python -m pytest -v --tb=line app/tests/test_u0_safety.py` and `python -m pytest`. The package-only worker image in the second experiment is the retained U1 linux/arm64 dependency build. The replay launcher verifies its immutable image ID.

```sh
python3 scripts/u0_negative.py
docker --context colima pull --platform linux/arm64 redis:8.12.1@sha256:0bcd6f821eb9c2f05eb90b2442f3dde12785a76d006f57b1c524a2ced486ff96
python3 docs/features/supero-stack-upgrade-u5/evidence/probe.py
python3 scripts/u0_baseline.py prepare
python3 scripts/u0_baseline.py run 163e2084db5c
# Check local endpoint and all resource identities before executing in the runner.
python3 -c "import sys; sys.path.insert(0,'scripts'); import u0_baseline as b; b.endpoint(); b.resource_check('163e2084db5c',require_runner=True)"
docker --context colima exec -i supero_u0_163e2084db5c_runner python - < docs/features/supero-stack-upgrade-u5/evidence/http_probe.py
python3 scripts/u0_baseline.py cleanup 163e2084db5c
```

Each command exited 0. Both disposable environments had their owned resources removed and verified absent. The candidate implementation, actual notification enqueue integration, Redis interruption/backup restore, expiry, backoff, mixed-worker rollback and candidate G6 qualification remain unexecuted.
