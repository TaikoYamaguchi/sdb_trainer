# U6 independent focused-test review

**Synthetic qualification and draft review can proceed. Operational G5 remains blocked.** Reviewer session `/root/focused_review` used the `focused_tests` instructions from `playspec prompt --no-copy` for issue #11. The reviewed package is `4f441fd6c4bb9061dadb4c441d4ae82df55f87e7`, tree `698fbe517b87dce36381d83b2fbd3734c1d12f47`. The updated test driver ran at `8fc5f5b5d341b4b0ad4792bb7d4fc87c78b7a170`. Only the result notes and published suite receipt changed between those revisions. The application, migration and restore code came from `3a0135a53489977d5ae58db9e9d01f03dbdf0fff`.

## Findings in severity order

1. **Operational blocker, open.** The owner’s RPO, RTO, maximum write interruption and representative database size, workload, roles and extension inventory are outstanding. The measured synthetic recovery intervals cannot establish compliance with those objectives. G5, operational U6 completion and progression to U7 remain held.
2. **Medium, resolved.** At the initial review revision `938b42bc9a29e187a6d8ad98eeb74e40abcda347`, the populated-predecessor suite covered a duplicate key but omitted the independent nullability and lossy numeric conversion paths. A guarded review probe on PG19 exercised both through the actual Alembic CLI. It confirmed the predecessor marker and complete manifest survived each refusal and both repaired rows survived the upgrade. The author then added durable cases for SQL NULL in `workout.routinedatas` and a fractional `exercises.modified_number`. The independent rerun of the changed suite exercised each diagnostic, complete before/after equality, predecessor revision and retained repaired values.
3. **Measurement limit.** The normal-service interval ends after admission, fault injection and re-comparison. The recorded duration is an upper bound for first authenticated service. The synthetic focused-test scope has no outstanding correctness finding.

## Independent execution

| Command run from the issue worktree | Exit | Private run under `.u0-runtime/` | Raw result SHA-256 |
| --- | ---: | --- | --- |
| `python3 scripts/u6_rehearsal.py suite` at the initial revision | 0 | `u6-fd1c84bf5fb1` | `7c80402d075a6a62451559ce74dbf25178e9ec962bbd76865433be80ece7632b` |
| `python3 scripts/u6_rehearsal.py suite` at the updated test revision | 0 | `u6-78daf4ee51bb` | `05932d035326a0acfddd46cb5c8cea569997f5b86b00095ad2b0bec0adbb3e92` |
| `python3 scripts/u6_rehearsal.py data` at the updated test revision | 0 | `u6-8cd1e0a7a317` | `dd9690fe02a0df719540b07b22de8ade6416b5ce5d383772e4aa1f01189b9948` |

Each run passed the 58 original and six U6 G0 rejections before database access. The positive probe verified create/create/drop targets and counted zero credential reads and provider calls. Six focused G0 tests passed with one warning. All 50 backend tests passed with 20 warnings, and pip check succeeded. Label-filtered checks after both final runs found zero remaining containers, networks or volumes for the seven suite and four restore allocations.

- **Migrations and API.** The updated suite reached the single head `d1f4a9c6e302` from an empty database, validated 13 application tables before FastAPI import, repeated the upgrade with an unchanged manifest and completed cross-request workout CRUD. It preserved a populated predecessor on each tested refusal. PG12 and PG19 produced byte-identical U1 HTTP/OpenAPI captures, SHA-256 `e2d55932e1621b19ff58bad0a71620f327050e03803656eab84005fe2c7a18d9`, and wire captures, SHA-256 `0544db1508d2c42bf4098fa60f53283f4df95ebee56cb27971b56b224a9ef`. The updated independent suite receipt agrees with the published one on every field after excluding only the two pytest elapsed durations.
- **Forward restore.** Both independently generated source and forward manifest files matched the published manifest byte for byte. They cover all 15 generated rows in 13 tables, 117 columns, 16 constraints, 34 indexes, 11 sequences, owners, memberships, settings and 154 ACL entries. Both restored servers observed the grantee’s 7-second timeout and the two original journal slots. The source remained offline during both restores. Populated API CRUD, subsequent manifest equality, and authenticated writes through each admitted dev/prod server passed. Both configurations denied missing, crossed, wrong-volume, revoked and stale admission. The partial restore stayed quarantined.
- **Rollback.** Recomputed all six private forward/native backup component hashes against their respective run receipts. A fresh native PG12 copy matched the original manifest. After the second fence, conflicting row state, an interrupted transaction, an omitted spent slot and partial sequence reconciliation kept recovery closed. The driver compared the complete reconciled PG12 state to the stable final PG19 cutoff before reopening the PG12 writer. The final journal contained three spent slots. In this review run, the initial fence through PG19 CRUD took 13.302 seconds, fresh native PG12 recovery through CRUD took 5.848 seconds, and the second fence through reconciled PG12 CRUD took 13.734 seconds.
- **Verification limits.** Both pinned image logs report Linux/arm64. The fixture occupied 9,241,455 bytes with UTF8, C/C locale, UTC, plpgsql 1.0 and uuid-ossp 1.1. Verification covers this local fixture, the inspected grants and the exercised failure modes. The final rollback comparison ran inside the driver. The retained full manifest files cover source and forward state. The recovery timings include the injected fault exercises within each measured interval. Separate PR and deployment decisions lie outside this phase.

## Reviewed artifact hashes

| Artifact | SHA-256 |
| --- | --- |
| `spec.md` | `5ad5fac79030af0089593e54b80d6e89a2ad52fc975cefd0eb1362d1956fb57a` |
| `plan.md` | `681c4972cc690e68641591fda1e33b54a1cdf56705473b322907325686afdd81` |
| `result.md` | `e68a9c7a2b966a80307a9119d1ae6510f06778ad79b5435e3b1f32818ae3d9cf` |
| `evidence/suite-result.json` | `46eebe13a646c494fed1d3c6610058fe193fd11c7b14e6717fe788eacc1aa800` |
| `evidence/restore-result.json` | `2e7c30e14e9d4bc7bab99a473e011795638df269fe34bc618e45e1687e22aee0` |
| `evidence/restore-manifest.json` | `f86dc33a6b3a42e8392e2adfa8cc502ac0429196db507c073dd95cac9cd2d731` |
| `scripts/u6_rehearsal.py` | `e11dd02e3eba32f8131170dacfc70ae51eac13fb6f5c40ec5ac65715be5fe313` |
