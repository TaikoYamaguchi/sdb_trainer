# U5 notification delivery decision

On 2026-12-07 the owner directed the operator to choose the outstanding notification policy and keep Supero moving. The operator chose to reduce missed workout, comment and mention pushes by retrying an uncertain send. A person may receive duplicate pushes when Firebase already accepted an attempt whose response was lost. Persistent failure can still leave a push missing. This decision applies to U5 and its corresponding U9 regression oracles in this run. The original total spec and phase plan remain the source for the other requirements.

## Sender and recovery

- Use one durable intent per committed event, notification kind and intended recipient. Recheck current eligibility and exclusive destination ownership before every send. Rollback, suppressed notifications and disputed destinations produce zero sends. Broker duplicates, concurrent claims, scanner repeats and redelivery after a durably recorded success must produce zero additional sends.
- Allow **three total outbound FCM send attempts per intent**, including the initial attempt. Persistently reserve each slot before a possible send. A crash can consume a slot even if no POST reaches Firebase. Use one send POST per slot across SDK, credentials, HTTP transport, worker retries and process restarts. Prevent implicit POST retries and redirects for this sender, or put every actual resend through the same durable budget. Ordinary credential acquisition can retry independently. Use the existing FCM v1 interface and sender identity.
- After ambiguous acceptance or a retryable pre-accept failure, schedule the two remaining attempts with minimum delays of 60 seconds and 5 minutes respectively, measured from the preceding attempt. Honor any longer provider retry delay. Fence overlapping senders, enforce the cap across crashes, and make fresh claims re-read terminal status. A provider acknowledgment stops further sends once durably recorded. Record definitive permanent failure or loss of eligibility without retrying that destination.
- At exhaustion preserve the intent, attempt history and last known outcome for inspection. Distinguish confirmed acceptance, confirmed failure, and an unknown outcome if any earlier send could still have been accepted. A local retry count, empty queue or missing analytics entry cannot prove delivery. Exhausted intents must not be replayed by automatic recovery.

## Acceptance tests

Use the real application producers, an isolated broker/worker, and a non-idempotent recording HTTP receiver. Count actual send POSTs and external accepts per logical intent. Exercise both the SDK transport and worker-restart paths. With three available slots and an eligible recipient:

| Injected condition | Expected outcome |
|---|---|
| Ordinary success, including duplicate broker deliveries after recorded success | One accepted push |
| First send provably never accepted, second succeeds | One accepted push |
| First send accepted but acknowledgment lost, second succeeds | Two accepted pushes are permitted and recorded |
| First send outcome unknown to sender but observer records zero accepts, second succeeds | One accepted push |
| Each send accepted but every reply lost | Three accepts, exhausted unknown outcome, zero further POSTs |
| No send accepted across all three slots | Zero accepts, exhausted; record confirmed failure only where conclusive, otherwise unknown |
| Duplicate messages, concurrent workers or further scanner runs after exhaustion | Same intent and unchanged attempt and effect counts |

Ordinary broker recovery before any external send must still recover the committed intent exactly once. Preserve the prior exhibits demonstrating that the old unrestricted guarantee fails, and report the above ambiguity cases explicitly at U9. Independent spec, plan, implementation and actual PR review still apply. This decision grants no release or production access.
