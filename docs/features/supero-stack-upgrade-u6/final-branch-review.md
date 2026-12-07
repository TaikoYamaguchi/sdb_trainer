# Independent U6 final branch review

**Approved for synthetic draft PR preparation. Operational G5 remains blocked.** Reviewer session `/root/branch_review` reviewed issue #11 against U5 base `e3d9e6359e4c85d65855813c9720dab8515c78d3`. The reviewed package is `fa8fdb2779a82ff1fc653c59ebaa2ecde86e12a3`, tree `cc5433c974237e0d59bb4fdc745d52e3890f246f`. Both independent runs exercised the product and harness at `53a215c18b40e9daeb18f1e61c424790c4c3c169`, tree `76ac2d65dfb335bec992a427b906e3c642914b93`. Only the result notes and three published receipts changed between these revisions. I re-read the PlaySpec `safe_refactor` prompt, the issue’s local source, U6 scope, approved specification and plan, and branch diff against the U5 merge. No additional refactoring is necessary for this stage.

## Findings in severity order

1. **Operational blocker, open.** The owner’s RPO, RTO, maximum allowed write interruption and representative database size, role and extension inventory and workload remain outstanding. The 9,241,455-byte synthetic fixture establishes measured local recovery only. Operational U6 completion and progression to U7 remain held. The eventual draft PR head and base require their own independent review. [U6 gate](spec.md) · [Recovered workload](evidence/restore-result.json)
2. **High, resolved — independent admission storage.** Compose passes both external names through to the actual entrypoint. Startup now checks the names and the device/inode pair of both mounted directory roots before reading the approval. A data volume containing a matching digest was refused with equal configured names and with distinct configured names on the same backing volume. Independently allocated control storage admitted both resolved overlay configurations. A separately authenticated application peer read the restored nested workout and committed a write. Each overlay refused missing, crossed, wrong-volume, revoked and stale approval, and the partial restore remained quarantined. [Startup check](../../../postgres/start-verified.sh) · [Rehearsal driver](../../../scripts/u6_rehearsal.py)
3. **Medium, resolved — migration durability.** The Alembic gate checks relation persistence on both qualified populated layouts before proceeding. The actual upgrade of a populated predecessor with an unlogged application table failed. The retained application sentinel, predecessor version, unlogged status and complete manifest matched across the refusal. After the test restored normal persistence and repaired the other deliberate fixture conflicts, the upgrade reached the expected head. The restore comparison now includes relation kind and persistence for all 58 generated tables, indexes and sequences. [Catalog guard](../../../backend/app/alembic/catalog_u6.py) · [Manifest collector](evidence/manifest.py)
4. **Measurement limit.** The normal-service interval ends after restart fault injection and a final comparison. The independent interval was 34.076 seconds. The first authenticated response occurred earlier. No unresolved synthetic correctness finding remains. The first review and its exact findings remain at commit `b83a9036015e2a72d8512d164075e108598a27d0`, report SHA-256 `517d8d363e8161385d2380122425b1462d27fa8f327ca15106661c387d8c6143`.

## Independent verification

| Command from the registered issue worktree | Exit | Private synthetic run | Raw result SHA-256 |
| --- | ---: | --- | --- |
| `python3 scripts/u6_rehearsal.py suite` | 0 | `.u0-runtime/u6-6875f32cb73e` | `4f2737b733d12dec518d21c3b20947b281bc49ab8f7cf691ab32cf933e753289` |
| `python3 scripts/u6_rehearsal.py data` | 0 | `.u0-runtime/u6-e1e3e547c374` | `d797eba958d3f5be08f7757af6ee772544568a80a5f467cb05c2cf60f8e408a3` |

- Both runs passed the 58 baseline and six U6 preconnection checks on the guarded local Colima path. Both staged application contexts contained the exact corrected catalog guard. The positive probe verified all three DDL targets and counted zero provider calls and credential reads. The six focused safety tests and 50 backend tests passed with one and 20 warnings, respectively. Dependency checking passed.
- Clean PG19 migration reached its single head `d1f4a9c6e302`, matched the 13-table schema before FastAPI import, repeated cleanly and completed cross-request CRUD. The independently captured PG12/PG19 HTTP and wire files matched byte for byte at `e2d55932e1621b19ff58bad0a71620f327050e03803656eab84005fe2c7a18d9` and `0544db1508d2c42bf4098fa60f53283f4df95ebee56cb27971b56b56b224a9ef`. The independent suite receipt matched the author’s published receipt after accounting for the two pytest durations. [Suite receipt](evidence/suite-result.json)
- I matched all six sealed backup component hashes to the independent backup inventory. Its SHA-256 was `2a2b576fdfff518d3528bc65e7520bbb001527853da0fa6bc3503e8069ecc775`. Independent source and forward manifests matched the published file byte for byte, including 15 rows, 13 tables, 117 columns, 16 constraints, 34 indexes, 11 sequences and 154 ACL entries. All 58 relation persistence values were permanent. The two restored servers retained the 7-second grantee setting and both original spent slots. The stable fields in the author and reviewer data receipts matched. Only timing, private backup hashes and the generated quarantine identifier differed. [Published manifest](evidence/restore-manifest.json) · [Published data receipt](evidence/restore-result.json)
- The original PG12 source remained offline during forward and native restores. The second write fence rejected ordinary peers. A conflicting preimage, interrupted transaction, omitted reservation and partially restored sequences held recovery. The driver compared full PG12 state to the final PG19 cutoff before reopening synthetic PG12 writes with all three spent slots. Initial fence to PG19 CRUD took 15.740 seconds, native recovery allocation to PG12 CRUD took 6.945 seconds and second fence to reconciled PG12 CRUD took 16.922 seconds. These intervals include the fault exercises within their boundaries. Final cutoff equality was checked inside the driver. The retained full manifests cover source and forward state.
- After both processes exited, label-filtered inspection on the verified local endpoint returned zero containers, networks and volumes for all eleven run allocations. Shell syntax, Python parsing and the Git diff check with the repository’s existing CRLF files treated as CRLF passed. Tests cover local Linux/arm64, PostgreSQL 12.22 and 19.0, UTF8, C/C, UTC and the fixture’s plpgsql 1.0 and uuid-ossp 1.1 extensions. No production or NAS resource participated. [Recovery procedure](recovery.md)

## Exact reviewed inputs

The sorted raw SHA-256 and path listing for the 25 changed files at the reviewed package has SHA-256 `a3ed0982a0e0facd7769caee69616c45bb8f2d2664d0c904ddf804482bca2e60`. The review file listed here is the preserved prior finding report at that revision. The local issue-source digest is `4610a0e16bc308f43e1d73e8a141dee205e71c13be589ee0c0cd86874c8427f1`. The total specification and phase plan digests are `5d8bfe4289828a52e6eaae331cf4df0450e9a8aa844c9c032ae59b7c39f60dfa` and `85b56e29f6cdc4ec4dd0bbd090f48895a2352e195bb4dcb67409291854cfc3ac`.

| Changed file | SHA-256 |
| --- | --- |
| `backend/alembic.ini` | `fae60016e00403eefc577df779f4e3d8524d2d7af7039b53a509f05598613ca4` |
| `backend/app/alembic.ini` | `7d36e99dc276f7ccac61605da11ac3bf04449b4014023ec62378a34c0639f7d5` |
| `backend/app/alembic/catalog_u6.py` | `aaa9482adb06f915897d3cbc54c53187b472e355b61144fb21d1c8bc6c1b1f6a` |
| `backend/app/alembic/env.py` | `35f69150f4d0777fb9eb32115d836b43468cec5492b00cf40e1d21193a8793e6` |
| `backend/app/alembic/versions/d1f4a9c6e302_u5_application_schema.py` | `a7ec0493b110f175f596aff829d80849cacecaa3dcc22d79bbcd4728cf3a891f` |
| `docker-compose.yml` | `724f14cd754842eb8180fc71e1cac4b35f103d6b13744393cdc61eae23ece690` |
| `docs/features/supero-stack-upgrade-u6/evidence/api.py` | `f8971a8cd33dac614ec8e60f0086bc0effdd1fdc2c24b7e2e5f7681d49844b21` |
| `docs/features/supero-stack-upgrade-u6/evidence/check_schema.py` | `c957b265e9bf6c536840ce482137f2d10c863d2023ebc65f8b4bfc58a71545b7` |
| `docs/features/supero-stack-upgrade-u6/evidence/fixture.sql` | `2baec0336cff2c0cf7e325a80a8e7b48f91a134bc752cd4fa46f6e7205f1dab2` |
| `docs/features/supero-stack-upgrade-u6/evidence/manifest.py` | `b07229fe076bcc7dc8b6eade10b002199cd749da8f30797608bd87af362f61a5` |
| `docs/features/supero-stack-upgrade-u6/evidence/restore-manifest.json` | `3eeb63399e727feb773d6f1e8a73997db4b7d147164176abc2388651fd4c05c2` |
| `docs/features/supero-stack-upgrade-u6/evidence/restore-result.json` | `ac989d7ec8356966e4cf713e0e5e4dd5fbe520aff5a3bca2f56ea5c7862d9420` |
| `docs/features/supero-stack-upgrade-u6/evidence/suite-result.json` | `07a4c512ba44636e4b4c834e3bb7e0f565ef882a8e3ec6e50174c8b7753d71e4` |
| `docs/features/supero-stack-upgrade-u6/final-branch-review.md` | `517d8d363e8161385d2380122425b1462d27fa8f327ca15106661c387d8c6143` |
| `docs/features/supero-stack-upgrade-u6/focused-tests-review.md` | `aed7f7b4c49be285b76819816447104e2ab33a899c3dd1cb94f501a3592b5462` |
| `docs/features/supero-stack-upgrade-u6/implementation-review.md` | `9667a37b0d5d5705a80753b762c019468ba61abe100c90b5477c08340cedcb0b` |
| `docs/features/supero-stack-upgrade-u6/plan-validation.yaml` | `e6d4fbb08921d8da512e78fc46e1f0156b525329c1367082e616ed204fce166a` |
| `docs/features/supero-stack-upgrade-u6/plan.md` | `681c4972cc690e68641591fda1e33b54a1cdf56705473b322907325686afdd81` |
| `docs/features/supero-stack-upgrade-u6/recovery.md` | `91239ba0948a8a5f466825c57a9382a45823cff8e2bff1eced6e474053edb381` |
| `docs/features/supero-stack-upgrade-u6/result.md` | `6329a15931e92cc24b512f4754690a3041d17094ccce06ec0d25a1ce112f7f7d` |
| `docs/features/supero-stack-upgrade-u6/spec-validation.yaml` | `bb834ce818273c3aa47e4d2378f77d955a0f797079741ef29184a23590634ce8` |
| `docs/features/supero-stack-upgrade-u6/spec.md` | `5ad5fac79030af0089593e54b80d6e89a2ad52fc975cefd0eb1362d1956fb57a` |
| `postgres/start-verified.sh` | `56974bf778c8a91135ee3066f20942349ac64f4c6665f776760cd704be79bc26` |
| `scripts/build.sh` | `dd5d434f7e5d1bfeb3065c9ba941d0591dc3496be6f49d3ee194abf1f2143153` |
| `scripts/u6_rehearsal.py` | `70404dd434282faa4dcda6d4a452dd22549f0bebf1b25c2d39d4c662c695f394` |
