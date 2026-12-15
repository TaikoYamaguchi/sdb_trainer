# Independent plan validation for the nine Pub dependencies

Session `/root/transitive_plan` reviewed `c96dd0d96d23e418f53479bdafa9967352b18696` on published parent `1ac8f7484a71af735524fc816364a077aae00c04`. **Scoped readiness approved, 99/100.** No plan blockers. Candidate and publication reviews are separate.

1. **Release blockers remain.** G1 and G3 fail. Devices, signing, test providers, advisories, representative staging and recovery, and auxiliary evidence remain outstanding.
2. **Low, −1 testability.** http_parser 4.1.3 changes RFC 850 year rollover in lib/src/http_date.dart lines 72–78. Only firebase_auth_web uses this parser outside the package in the projection. Cover current UTC year +50 and +51 and oversized chunks explicitly.
3. **Verification guidance.** Use Batch.apply for explicit transactions because commit adds its own transaction. Keep the disposable runner inside the existing isolated namespace. Test late feed sharing after invalidation per feedCard.dart lines 710–722 and 838–850.

The reviewer checked master ancestry, unchanged Flutter, third_party and workflows since 7036dae5, all thirteen trial digests, three 239-entry locks, selected sources, kinds, versions and archives. Only sqflite_common differed from the December 12 proposal. Seven constrained, nine other upgradable and eight resolvable entries remain. The trial kept 61 unique passes, zero skips and 231 analyzer locations. The reviewer checked SDK, Pod lock, both iOS checks, immediate and historical SDK selection, trigger gap, U2 fences, actual cache migration and index behavior, Google cancellation and cleanup.

Used Git rev-parse, ls-remote, diff and merge-base, gh api, SHA-256, rg, sed, jq, diff -qr, Ruby YAML and Python comparisons. No solver rerun, native launch, CI dispatch, database, Docker or provider access.

- correctness 30/30 — Exact predecessor and superseded trial agree with the named solver deltas.
- contracts 25/25 — Lock-only app change, isolated identity and feed caller tests, native registration, migration and identity contracts.
- failure_handling 20/20 — Re-review on drift, owned emulator, identical previous APK, rollback and cold reopen.
- testability 14/15 — Tracked configuration, identities, native and SQL observations.
- scope 10/10 — Issue 14 continuation without feature expansion or field waiver.

Reviewed SHA-256 values

```text
d28924a84b680651a123a9fdb51ae09764bf7a313b1e7b0c6c1794d0051f31e6  docs/features/supero-stack-upgrade-u9/plan.md
d79f55effde0ceb83cce72f0604232567b241ec2d6e6fe07937a6108efe8720f  docs/features/supero-stack-upgrade-u9/spec.md
f070a7733dd1d1bbe82f676267c6094346f578798a46fc096cb8ebce5d3bf8d3  docs/features/supero-stack-upgrade-u9/evidence/transitives/plan.md
78fa3c07b2023a43be6027565e973e8398621a0aa9c52699f5417fbbe31bd270  docs/features/supero-stack-upgrade-u9/evidence/transitives/trial.json
67f348045f67be142bcec946515b4b9534c9fb5acf2176a7e87806c407c0ef27  docs/features/supero-stack-upgrade-u9/evidence/transitives/package-archives.json
ba14e16eedb78d1e07caf9bb4abbea2c530a83f90cdc3c30d2c528d498993d65  flutter/pubspec.lock
d9c7152cbaf3e923a56ecae69948c3d5e8190325a376c3fdf8747137e07967db  flutter/ios/Podfile.lock
23ed15491983ec740c258e5f19c704c8b1879d95218c070e4179ee725989c786  proposed lock
```
