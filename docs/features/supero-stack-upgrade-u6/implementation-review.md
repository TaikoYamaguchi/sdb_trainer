# Independent U6 implementation review

**Changes required** for candidate `4bc3d0800653828ccdea09e0babec4b2d04e83e9` (tree `dc4db65824a528f463c449e4add9943c0ba750d1`). Independent reviewer session `/root/implementation_review` inspected the 14 changed files and ran the candidate rehearsal commands in the issue #11 worktree. The only review-authored repository file is this report.

## Findings in severity order

1. **High. Cold rollback still depends on the running source.** The archive at `scripts/u6_rehearsal.py:203–207` retains roles and a custom dump. Restore verifies the source server at line 213 and queries its live database at lines 226–253 for its owner, connection limit, database grants/settings and public schema owner. The native rollback at lines 341–349 runs while the source is available. An unavailable PG12 server prevents this procedure from recovering the backup. Capture the mapped metadata with the fenced backup, make restore consume only the backup and an identified fresh destination, and demonstrate a native restore through verified CRUD with the source stopped.
2. **High. The cutoff has no persistent writer fence.** `freeze()` at lines 260–270 accepts one observation of zero other sessions before taking a manifest in a different connection. A later write can be accepted. The controlled internal networks and short-lived clients protected the observed fixture. They do not demonstrate the specified closure of writer admission and second stable cutoff. Constrain intake to a verifier during the fence, drain prior writers, test refusal and retain matching successive cutoff observations until the release decision. The row/sequence repair preconditions at lines 373–382 and 402–411 depend on that exclusivity.
3. **High. Revocation and crossed-receipt probes can pass on a previous error.** `check_admission()` at lines 478–509 reads cumulative logs for a reused container after its initial missing-receipt rejection. One transient unsuccessful readiness probe can occur before a wrongly admitted server has started. Later denial assertions therefore lack current-invocation evidence. Verify a fresh refusal and process exit or restart attempt from each specific start, with no listener during that attempt. The corrupted target at lines 302–309 also needs its own fenced/quarantined-state evidence. Its volume name alone identifies the resource.
4. **High. A database owner's ordinary privileges can change unnoticed.** The database ACL transfer at lines 233–247 omits the owner. `evidence/manifest.py:82–94` drops all object-owner ACL entries from both comparisons. An owner can revoke ordinary privileges from itself. A database whose non-superuser owner relinquished CONNECT or TEMP can regain those permissions on restore while this comparison reports equality. Capture owner deviations from version-specific defaults and preserve them where the database ACL is reconstructed. Prove a non-default owner privilege survives with a suitable fixture.
5. **Medium. Historical downgrades can still mutate a populated predecessor.** `backend/app/alembic/env.py:78–89` admits the validated predecessor and calls the requested operation irrespective of direction. The new revision's `downgrade()` guards a rollback starting at the new head only. From `3de82dbf4ebd`, stepping back one revision runs a no-op legacy downgrade and rewrites the version marker, producing a partial history the next run will refuse. The legacy root also contains table drops. Refuse destructive/history-rewinding downgrade requests uniformly on supported populated states. This finding comes from the command path and migration scripts.
6. **Medium. Native rollback timing omits fresh-volume provisioning.** The recovery clock at `scripts/u6_rehearsal.py:341–347` starts after the new server becomes ready. Measure from the rollback decision through verified service, including allocation, start, restore, comparison and request. Retain component timings as appropriate.

## Independent replay

From the clean candidate worktree, both `python3 scripts/u6_rehearsal.py data` and `python3 scripts/u6_rehearsal.py suite` exited 0. Each printed the successful 58 original and six added preconnection checks. The selected local Colima socket, tokenized resource names, internal networks, isolated volumes, absence of published test ports and sanitized build context were checked in the runner implementation before execution. After completion, Docker label-filtered container (including stopped), network and volume listings were empty for all four data and seven suite allocations. The review did not start Compose services. Runs used the pinned Linux/arm64 PG12 and PG19 qualify-and-inspect paths.

The source had 15 rows across 13 tables and occupied 9,241,455 bytes. The two accounts, nested workout/history, a pending intent and two used attempt slots survived the forward and native restores. Both server majors returned `7s` and `2` for the grantee probe. Source and forward manifest files are byte-identical. The two fixture extension entries were plpgsql 1.0 and uuid-ossp 1.1. Database settings were UTF8, C/C and UTC. After the second write, the fixture contained three used slots. The repair reproduced both changed sequences, including the called flag. The driver recorded 13.296 seconds from its first fence marker through forward CRUD, 13.603 seconds from its acknowledgement marker, 4.985 seconds from native target readiness through CRUD, and 12.758 seconds from the second freeze marker through reconciled CRUD.

The clean Alembic head was `d1f4a9c6e302`. Thirteen model tables passed the PK/FK/unique/nullability checks before application import. CRUD passed on the migrated, populated forward and populated rollback states. Both pairs of U1 capture files were byte-identical and produced an empty comparator diff. The positive G0 probe reported zero provider/credential reads and verified DDL targets. Six focused G0 tests passed, the full backend suite passed 50 tests with 20 warnings, and pip reported no broken dependencies.

## Gate and verification limits

Issue #11, its U6 specification/plan and the upstream G0, G2 and G5 contracts govern this review. Synthetic G2 API parity and successful clean migrations are independently reproduced. The safety and recovery findings above keep implementation acceptance pending. The missing operator-approved RPO, RTO, write window, representative database size and extension inventory independently block G5 and actual U6 completion. A successful synthetic run supplies no operational acceptance or authorization to release. The recorded timings apply to this generated fixture and the boundaries above.

## Input SHA-256

The sorted path/SHA-256 manifest of the 14 changed inputs hashes to `8a92cd269cc5ee2bc953e36bdde7991e5f225804835fe3f72e0660af2d983173`. Values below use exact git blob bytes.

| File | SHA-256 |
| --- | --- |
| `backend/alembic.ini` | `fae60016e00403eefc577df779f4e3d8524d2d7af7039b53a509f05598613ca4` |
| `backend/app/alembic.ini` | `7d36e99dc276f7ccac61605da11ac3bf04449b4014023ec62378a34c0639f7d5` |
| `backend/app/alembic/catalog_u6.py` | `c58a5bfbb3d473a277194ff08e2435b466d36c079b0b7264801475fcf09655dc` |
| `backend/app/alembic/env.py` | `28d43f25a1484a8b9f2638797a56784fcd1c1caf1c9bc155829d04228271a478` |
| `backend/app/alembic/versions/d1f4a9c6e302_u5_application_schema.py` | `a7ec0493b110f175f596aff829d80849cacecaa3dcc22d79bbcd4728cf3a891f` |
| `docker-compose.yml` | `2b23c4348a5234a678f83c3ad234509ffa9ed40b576e41198e1a6b4bae2c8f4e` |
| `docs/features/supero-stack-upgrade-u6/evidence/api.py` | `f8971a8cd33dac614ec8e60f0086bc0effdd1fdc2c24b7e2e5f7681d49844b21` |
| `docs/features/supero-stack-upgrade-u6/evidence/check_schema.py` | `c957b265e9bf6c536840ce482137f2d10c863d2023ebc65f8b4bfc58a71545b7` |
| `docs/features/supero-stack-upgrade-u6/evidence/fixture.sql` | `e4d85a1d4c8c7da860dc780b97896b90c8dc3f55f1c76e22155399e2b2527611` |
| `docs/features/supero-stack-upgrade-u6/evidence/manifest.py` | `376653c5384dbea0d2aea177c7a41d7e42dae3820b1f613466c31d50ef43e86e` |
| `docs/features/supero-stack-upgrade-u6/recovery.md` | `f4b05338674b9473bd66239175052afb8e11eb7dab45ca21deab217fdd6ed525` |
| `postgres/start-verified.sh` | `da85de567a3b892fe409fb338a676888efe6c8298c5dd64c7873b656f257c1f7` |
| `scripts/build.sh` | `dd5d434f7e5d1bfeb3065c9ba941d0591dc3496be6f49d3ee194abf1f2143153` |
| `scripts/u6_rehearsal.py` | `83f8a3e3174d1f270606496da490842386c0bdebb7dcd69ff86f86dca060a04c` |
| `docs/features/supero-stack-upgrade-u6/spec.md` | `5ad5fac79030af0089593e54b80d6e89a2ad52fc975cefd0eb1362d1956fb57a` |
| `docs/features/supero-stack-upgrade-u6/plan.md` | `681c4972cc690e68641591fda1e33b54a1cdf56705473b322907325686afdd81` |
| `docs/features/supero-stack-upgrade/supero-stack-upgrade_total_spec.md` | `5d8bfe4289828a52e6eaae331cf4df0450e9a8aa844c9c032ae59b7c39f60dfa` |
| `docs/features/supero-stack-upgrade/supero-stack-upgrade_phase_plan.md` | `85b56e29f6cdc4ec4dd0bbd090f48895a2352e195bb4dcb67409291854cfc3ac` |

## Raw replay evidence

Local private output directories are `.u0-runtime/u6-98c22fcb2289` for data and `.u0-runtime/u6-4ffe28a18e1d` for the suite. The table identifies retained aggregate evidence in each directory.

| Output | File | SHA-256 |
| --- | --- | --- |
| data | `data-result.json` | `a642309fa5643d7079efe08c94be73da94286e01c8d713d00e738dd41c4fabce` |
| data | `forward.json` | `9f8828256d6f27c569785ef28dbf48ba2329fe79f784d6192f51e5303e1a902d` |
| data | `pg12.log` | `8b4f259150b9a6e9c28510201276d03ae6bb9fbfd2a36ceef864e2b31e5daab9` |
| data | `pg19.log` | `1943d41c2e927a6ea78175676a8cc3e8592683b6ae54d4ad3e23600d5851ac6a` |
| data | `resources.json` | `e0ad3cd1ae27d953f7edd09c765fbac609d144ac3a98d4b23d8a0c218dbd4616` |
| data | `source.json` | `9f8828256d6f27c569785ef28dbf48ba2329fe79f784d6192f51e5303e1a902d` |
| suite | `pg12-capture.py.json` | `e2d55932e1621b19ff58bad0a71620f327050e03803656eab84005fe2c7a18d9` |
| suite | `pg12-capture_wire.py.json` | `0544db1508d2c42bf4098fa60f53283f4df95ebee56cb27971b56b56b224a9ef` |
| suite | `pg12.log` | `8b4f259150b9a6e9c28510201276d03ae6bb9fbfd2a36ceef864e2b31e5daab9` |
| suite | `pg19-capture.py.json` | `e2d55932e1621b19ff58bad0a71620f327050e03803656eab84005fe2c7a18d9` |
| suite | `pg19-capture_wire.py.json` | `0544db1508d2c42bf4098fa60f53283f4df95ebee56cb27971b56b56b224a9ef` |
| suite | `pg19.log` | `1943d41c2e927a6ea78175676a8cc3e8592683b6ae54d4ad3e23600d5851ac6a` |
| suite | `resources.json` | `6ed0cdd77e8a3aaec68cf76ded351408ff5f8f32ab6dfb16982859dc7fde8f37` |
| suite | `suite-result.json` | `1dc6b7ddfa95a6e9f6b05ae5b9f6ab4b29de26a966b9350d0d2374942360c19e` |

The fixture rows and their complete ordered digests verified independently in the source and forward outputs are listed below.

| Table | Rows | Row digest |
| --- | ---: | --- |
| `public.comment` | 1 | `3dc82504379da52128b66a123dcc4a2a37595478ce5253b09de307bd0b5fbfdc` |
| `public.exercises` | 1 | `b9cdd6c81739868b5e6cc5d90e5a186c4cc90720caf6b6141da1f7071ad392f2` |
| `public.famous` | 1 | `417672282179a50d089a7cf0ab3e89df03c58596ce22f786a42b624dabdf18ec` |
| `public.history` | 1 | `fe6ec65b751a0d18c21f841757586c66028a2590f39b5dc6ba3e44f5e667373f` |
| `public.interview` | 1 | `b96935860e70c32eb2061a7f85b07038bfd0b125a54e46f96908042b5f824bd8` |
| `public.notification` | 1 | `be62339f072a750d161467ab28c3c10c4bddd30b39dea938dea1e26e57fcc651` |
| `public.push_attempt` | 2 | `fa00fe13cd74ce7053dc49126a4020b46f2e85c133dc6d4d5f76c866415a9c1c` |
| `public.push_intent` | 1 | `e2e0eb634f150b43bce4d509ba11fcee4344117da5ac726c698c5c7e3f4e64ad` |
| `public.temporaryImage` | 1 | `2dac42d20eebec3f78e79dae3b835f17b6edb78815be4fd375aa04d904b6ed4a` |
| `public.temporaryVideo` | 1 | `4885c2a42f61b00efb7cb54713c6a7ff7864d0198974cd5cc0341d43fbf213f9` |
| `public.user` | 2 | `479fe4701e2b1e900ba55e44cde54898ae60f015229d1193d4c56f01b33b8a4a` |
| `public.version` | 1 | `c09216c1135900ac0156f3d65a107fa93389d8a8b35d6c3e0e9763e43dbf80ab` |
| `public.workout` | 1 | `d7f96dd39d874334b921ef6b59c1d783843abf5797484dde688fdfee411194cb` |
