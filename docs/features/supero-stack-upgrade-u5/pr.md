Fixes #10

## Summary

Workout, comment and first-mention notifications now commit a durable delivery intent alongside the source change. The worker rechecks eligibility and token ownership before sending. Each intent has at most three FCM HTTP v1 POSTs across retries and worker restarts. A normal send has one effect. When acceptance is uncertain, a later send can produce a duplicate. Exhaustion can leave a push missing.

The existing task endpoint, JSON envelopes and queue name are preserved. Redis 8.12.1 uses synchronous AOF and refuses incomplete persistence at startup. The prefork worker supervisor detects a dead consumer or a worker that stops taking tasks. Celery 5.7.0 and redis-py 8.2.0 were already pinned.

## Changed files

| Files | Change |
|---|---|
| `backend/app/db/{models,notification_delivery,crud,crud_comment,crud_history}.py`, `backend/app/main.py` | Persist intent and attempt history, reconcile committed work and check the original recipient. |
| `backend/app/core/{firebase,celery_app}.py`, `backend/app/{tasks,worker}.py` | Reserve and send one request per slot, retain the existing wire contracts and supervise worker recovery. |
| `docker-compose.yml`, `backend/app/tests/test_u1_transactions.py` | Pin and fence Redis persistence, start the supervisor and retain the existing workout assertions. |
| `docs/features/supero-stack-upgrade-u5/`, `docs/features/supero-stack-upgrade/u5-delivery-decision.md` | Record the agreed delivery policy, independent reviews, reproducible tests, receipts and rollback procedure. |

## Tests run

- Five fresh local Linux arm64 projects each passed 58 G0 negative cases, six positive cases, pip check and all 50 backend tests on product `131b58b9`. A sixth project independently repeated the backend suite and directly observed three broker acknowledgments. Six additional transport-target cases recorded zero outbound calls.
- A real Redis server and prefork worker exercised 12 receiver-count scenarios, including lost replies, third-slot exhaustion, competing envelopes, worker death and provider-requested delays. Expired and disputed destinations, rolled-back writes and terminal redelivery were also exercised. A synthetic signer made two OAuth requests and one send request on a 401.
- Four restart scenarios covered development and production Compose policies using disposable fixtures. Tests also exercised in-flight recovery, drained ready, unacked and delayed work, and handed the queue to the old worker.
- Two separate cutover tests reproduced silent loss with the prior startup settings. Strict startup rejected incomplete persistence and preserved the damaged bytes. The intact copies delivered and acknowledged the original pending ID. The fenced legacy RDB restored on the old Redis image.

The result records the commands, fixtures and raw observations. Flutter and npm suites were outside the backend change. [Commands and results](https://github.com/TaikoYamaguchi/sdb_trainer/blob/3bd00d4a2706c945a0af514bc03caef591c65819/docs/features/supero-stack-upgrade-u5/result.md) · [Independent branch review](https://github.com/TaikoYamaguchi/sdb_trainer/blob/94d4b25f89f97c74c502e7f8f91fa5a44f515566/docs/features/supero-stack-upgrade-u5/final-branch-review.md)

## PlaySpec task

`supero-stack-upgrade-u5` uses the `mono-spec` workflow. U4 merged at `5052a8a1979d1bfe7104181bef20de2a05f048eb`.

## Risk notes

This qualifies the isolated U5 async paths. Production service-account grants, live FCM and device receipt, deployment capacity, abrupt storage loss and production cutover remain unverified. The ownership check can briefly delay user writes. Backout requires fencing producers, accounting for pending intents and restoring an independently verified old-format backup. A stale backup can end at a valid command boundary, so compare checksums and expected queue IDs before admitting work.

The owner controls merge and rollout. U6 depends on an actual reviewed U5 merge.
