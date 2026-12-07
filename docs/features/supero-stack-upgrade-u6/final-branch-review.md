# Independent U6 branch review

**Changes requested before independent draft-branch clearance. Operational G5 remains blocked.** Reviewer session `/root/branch_review` reviewed issue #11 at `3d69d7ebec664e178b3a39bfd76a1db72c6bd57a`, tree `d3fa736261d785e8acae9c4b935f8873f37524b6`, against the U5 merge `e3d9e6359e4c85d65855813c9720dab8515c78d3`. The local issue source, total specification, phase plan, approved U6 specification and plan, and the rendered `safe_refactor` prompt supplied the review criteria. The author’s result-only change after `e3923a04` accounts for the PlaySpec desynchronization warning.

## Findings in severity order

1. **High — enforce independent admission storage.** The normal Compose configuration interpolates the external data and admission volume names separately and requires each to be nonempty. It does not check that the two names designate distinct storage. The postgres entrypoint receives only the data volume name. It checks the receipt digest, control-file identifier and receipt fields, but has no check for the data mount and control mount sharing a root. Under this configuration a snapshot of the data volume also contains the expected approval digest. Restoring the snapshot can restore a withdrawn approval along with the data. Existing overlay exercises always allocate a separate control volume. Require distinct storage at startup and add a denial case alongside the existing successful external-reader check. This evidence comes from the effective source configuration and gate logic. [Compose mounts and variables](../../../docker-compose.yml) · [Startup check](../../../postgres/start-verified.sh) · [U6 plan, admission control](plan.md)
2. **Medium — refuse an unlogged application table before migration.** Both qualified layouts use persistent application tables. The populated Alembic preflight accepts ordinary tables by relation kind and compares their columns, keys and index definitions. PostgreSQL also assigns the ordinary-table kind to an unlogged table. Its persistence setting lives in `pg_class.relpersistence`, which none of these checks reads. A predecessor with an unlogged workout table can therefore be upgraded with its marker advanced despite different crash-recovery behavior for workout data. Reject unsupported persistence before revision DDL and verify that the refusal preserves a populated predecessor and its marker. This finding follows from the catalog projections at lines 10–24 and 44–59. [Catalog validator](../../../backend/app/alembic/catalog_u6.py) · [Online Alembic gate](../../../backend/app/alembic/env.py)
3. **Operational G5 blocker.** The local fixture measured 9,241,455 bytes across 13 tables. The owner’s representative workload, size, role and extension inventory, RPO, RTO and permitted interruption are outstanding. Synthetic intervals cannot establish operational compliance. Progression to U7 remains held. [Recovery results](evidence/restore-result.json) · [Qualification plan](plan.md)

## Verification

- The diff from the independently exercised test revision `8fc5f5b5d341b4b0ad4792bb7d4fc87c78b7a170` changes only the suite receipt, focused review and result notes. Application, Alembic, Compose, gated shell, driver and probe bytes are identical. I read the changed files, the active dev/prod overlays, the build wrapper and the guarded application connection path. No behavior-preserving reorganization is warranted for the previously exercised paths. The first two findings require targeted corrections to admission behavior and affected verification.
- The existing suite receipt and independent run `u6-78daf4ee51bb/suite-result.json` agree after excluding the two pytest durations. The raw independent receipt SHA-256 is `05932d035326a0acfddd46cb5c8cea569997f5b86b00095ad2b0bec0adbb3e92`. It records one head, clean pre-import parity across 13 tables, six passing safety tests and 50 passing backend tests. The PG12/PG19 HTTP and wire captures matched byte for byte at `e2d55932e1621b19ff58bad0a71620f327050e03803656eab84005fe2c7a18d9` and `0544db1508d2c42bf4098fa60f53283f4df95ebee56cb27971b56b224a9ef`. [Published suite receipt](evidence/suite-result.json)
- I recomputed all six private backup component hashes and matched both independent manifests in `u6-8cd1e0a7a317` to the published bytes. They cover 15 full rows, 117 columns, 16 constraints, 34 indexes, 11 sequences and 154 ACL entries. The independent data receipt SHA-256 is `dd9690fe02a0df719540b07b22de8ade6416b5ce5d383772e4aa1f01189b9948`. It records successful admitted API access, preserved grants and journal slots, quarantine of the truncated restore, recovery on native PG12, and three spent slots after reconciled recovery. I traced the second fence, sequence repair and complete comparison through to reopened PG12 CRUD. The final cutoff comparison was performed inside the previously exercised driver. [Published manifest](evidence/restore-manifest.json) · [Focused reviewer’s executions](focused-tests-review.md)
- Default Git whitespace checking reports inherited CRLF on changed lines in four existing files. `git -c core.whitespace=cr-at-eol diff --check` passed. This review reused the independent runtime executions on identical code. It did not run a database, start an application or test operational RPO/RTO. The normal-service timer includes negative startup cases and a final comparison. [Measurement boundaries](result.md)

## Reviewed input digests

SHA-256 of the sorted raw SHA-256 and path listing below is `9317cd0133f31aff65f66801469d8c20af5426ffd461acc65499d0134a2110d9`. The local issue-source digest is `4610a0e16bc308f43e1d73e8a141dee205e71c13be589ee0c0cd86874c8427f1`. The total specification and phase plan digests are `5d8bfe4289828a52e6eaae331cf4df0450e9a8aa844c9c032ae59b7c39f60dfa` and `85b56e29f6cdc4ec4dd0bbd090f48895a2352e195bb4dcb67409291854cfc3ac`.

| Changed file | SHA-256 |
| --- | --- |
| `backend/alembic.ini` | `fae60016e00403eefc577df779f4e3d8524d2d7af7039b53a509f05598613ca4` |
| `backend/app/alembic.ini` | `7d36e99dc276f7ccac61605da11ac3bf04449b4014023ec62378a34c0639f7d5` |
| `backend/app/alembic/catalog_u6.py` | `c58a5bfbb3d473a277194ff08e2435b466d36c079b0b7264801475fcf09655dc` |
| `backend/app/alembic/env.py` | `35f69150f4d0777fb9eb32115d836b43468cec5492b00cf40e1d21193a8793e6` |
| `backend/app/alembic/versions/d1f4a9c6e302_u5_application_schema.py` | `a7ec0493b110f175f596aff829d80849cacecaa3dcc22d79bbcd4728cf3a891f` |
| `docker-compose.yml` | `2b23c4348a5234a678f83c3ad234509ffa9ed40b576e41198e1a6b4bae2c8f4e` |
| `docs/features/supero-stack-upgrade-u6/evidence/api.py` | `f8971a8cd33dac614ec8e60f0086bc0effdd1fdc2c24b7e2e5f7681d49844b21` |
| `docs/features/supero-stack-upgrade-u6/evidence/check_schema.py` | `c957b265e9bf6c536840ce482137f2d10c863d2023ebc65f8b4bfc58a71545b7` |
| `docs/features/supero-stack-upgrade-u6/evidence/fixture.sql` | `2baec0336cff2c0cf7e325a80a8e7b48f91a134bc752cd4fa46f6e7205f1dab2` |
| `docs/features/supero-stack-upgrade-u6/evidence/manifest.py` | `402820f00a0d6b094e9d22df14a9d1bce27c5e6522649c799958b906ae90585a` |
| `docs/features/supero-stack-upgrade-u6/evidence/restore-manifest.json` | `f86dc33a6b3a42e8392e2adfa8cc502ac0429196db507c073dd95cac9cd2d731` |
| `docs/features/supero-stack-upgrade-u6/evidence/restore-result.json` | `2e7c30e14e9d4bc7bab99a473e011795638df269fe34bc618e45e1687e22aee0` |
| `docs/features/supero-stack-upgrade-u6/evidence/suite-result.json` | `46eebe13a646c494fed1d3c6610058fe193fd11c7b14e6717fe788eacc1aa800` |
| `docs/features/supero-stack-upgrade-u6/focused-tests-review.md` | `aed7f7b4c49be285b76819816447104e2ab33a899c3dd1cb94f501a3592b5462` |
| `docs/features/supero-stack-upgrade-u6/implementation-review.md` | `9667a37b0d5d5705a80753b762c019468ba61abe100c90b5477c08340cedcb0b` |
| `docs/features/supero-stack-upgrade-u6/plan-validation.yaml` | `e6d4fbb08921d8da512e78fc46e1f0156b525329c1367082e616ed204fce166a` |
| `docs/features/supero-stack-upgrade-u6/plan.md` | `681c4972cc690e68641591fda1e33b54a1cdf56705473b322907325686afdd81` |
| `docs/features/supero-stack-upgrade-u6/recovery.md` | `a334acd670798652bbd2727890feb05aaf096971a370c7eb1d8a52ac82fe71fb` |
| `docs/features/supero-stack-upgrade-u6/result.md` | `fcc6784604d3c9fced801634583f7edea110accf0ba9eec28e74cf1464e2d395` |
| `docs/features/supero-stack-upgrade-u6/spec-validation.yaml` | `bb834ce818273c3aa47e4d2378f77d955a0f797079741ef29184a23590634ce8` |
| `docs/features/supero-stack-upgrade-u6/spec.md` | `5ad5fac79030af0089593e54b80d6e89a2ad52fc975cefd0eb1362d1956fb57a` |
| `postgres/start-verified.sh` | `da85de567a3b892fe409fb338a676888efe6c8298c5dd64c7873b656f257c1f7` |
| `scripts/build.sh` | `dd5d434f7e5d1bfeb3065c9ba941d0591dc3496be6f49d3ee194abf1f2143153` |
| `scripts/u6_rehearsal.py` | `e11dd02e3eba32f8131170dacfc70ae51eac13fb6f5c40ec5ac65715be5fe313` |
