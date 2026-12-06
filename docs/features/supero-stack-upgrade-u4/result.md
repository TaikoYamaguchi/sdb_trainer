# U4 implementation and evidence

Issue #9, registry phase 5, PlaySpec task `supero-stack-upgrade-u4`. Source baseline `ce06857314eb302ea4adf6f0f0883cc69a17cdcf`. The independent specification and plan reviews are recorded in this directory. Phase 7 is in progress.

| Checkpoint | Result and scope |
| --- | --- |
| Baseline | Frozen offline pub lock b54a0c73…, 43/43 tests. Default analyzer exited 1 with 2,515 infos, 26 warnings and zero errors. The independent reviewer repeated the tests and compared all 2,541 diagnostics. [Baseline and dependency review](evidence/baseline-review.md) |
| Active session | Commit 557590cb wired app resume, JWT expiry and protected HTTP/Dio refusals to profile verification for the captured session. The first 44-test run passed. The reviewer has yet to qualify this implementation. |
| Notice submission | At 47c1cb4d the editor retained an uncertain create or multipart result for list inspection, canceled its upload on disposal and reported upload progress. Existing-ID definite rejection can retry just the upload. Locked offline resolution and 46/46 tests passed. The default analyzer exited 1 with the same 2,541 diagnostics and zero newly introduced ones. |
| Native builds | ffce56ea enabled the pre-existing Android/iOS synthetic workflows for the U4 branch. Build receipts pending. |
| External requirements | Signed iOS archive, prior same-signer install, physical device and sandbox projects/accounts have no confirmed U4 reference. OAuth/Firebase, APNs/FCM delivery and native G4 observations remain BLOCKED. U1's existing social backend trust question remains outstanding. |
| Version recheck | Public metadata and pip's strict dry-run rejected Firebase Admin 7.8.0 plus HTTPX 0.29.0. The compatible pair with HTTPX 0.28.1 resolved on CPython 3.15.2. The first global pip attempt hit the externally managed environment guard; both measured retries used a disposable target and dry-run. No server dependency changed. |

Local candidate checks used prepare_ios.py in an empty checkout with synthetic configuration. Commands were `flutter pub get --offline --enforce-lockfile`, `flutter test --no-pub --reporter expanded`, `flutter analyze --no-pub` and `git diff --check`. The comparison keyed diagnostics by severity, code, message and source path. The first active-session run introduced six infos, fixed at 47c1cb4d. No backend collection, DB operations, live provider calls or signing were performed in these local checks.
