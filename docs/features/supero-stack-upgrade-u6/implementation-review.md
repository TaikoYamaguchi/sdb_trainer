# Independent U6 implementation review

**Approved for a synthetic implementation draft, 99/100. G5 and U6 completion remain blocked.** Separate reviewer session `/root/implementation_review` verified product commit `3a0135a53489977d5ae58db9e9d01f03dbdf0fff`, tree `df2335eb570cb4f3156ac33b3c23eab9d5da757f`, against issue #11, its U6 spec and plan, the G0/G2/G5 contracts and the revision-preservation follow-up. During replay, the worktree advanced to `ed8e76e54d2370368ad6dd28318ef72bb7b11efa`. Its only change was preservation of the preceding reviewer report. Both staged application contexts contained the exact reviewed Alembic environment. [Issue and execution contract](https://github.com/TaikoYamaguchi/sdb_trainer/issues/11) · [Revision-preservation follow-up](https://github.com/TaikoYamaguchi/sdb_trainer/issues/11#issuecomment-7471209105)

## Findings and gate

- **Operational blocker.** Owner-approved RPO, RTO and maximum write interruption, and representative database size, role/extension inventory and workload remain outstanding. Compliance with these real recovery objectives is unverified. This verdict permits review of the synthetic implementation as a draft. Independent review of the actual PR and its exact head is a separate gate.
- **Low, evidence precision.** The positive authenticated normal-service check passes before the driver samples `forward_normal_service_seconds`. That measurement includes injected negative restart cases and final comparison, giving a conservative upper bound for first authenticated service. This accounts for the one-point deduction on the synthetic draft. Keep that boundary visible when comparing later runs.
- **Synthetic implementation.** No critical, high or medium finding remains for the agreed fixture. Both prior admission/template findings and the follow-up on revision purge are resolved at the exact product revision above.

## Rechecked controls

| Control | Independent evidence |
| --- | --- |
| Forward admission | The verifier seals the fully compared forward PG19 volume before the rollback simulation fences it. In each dev/prod configuration, only the gated server was attached when the driver started a separate network peer. That peer used the guarded DSN, read the persisted nested workout via FastAPI, read the two spent slots, and committed a one-row update. The complete post-test manifest still matched the original. |
| Rejection and revocation | The driver required new refusal output plus process exit code 1 for each missing, crossed, wrong-volume, revoked and stale approval. Both original stopped containers denied restart after approval withdrawal. The quarantined partial restore independently refused the good target's approval. |
| Target database | The runner verified a unique, separately named maintenance database and absence of the destination in each new restore cluster. It created the mapped application database explicitly from template0 with UTF8, C collation and C ctype. Restore checked the captured locale, transferred ownership after importing the roles, and matched the database properties and owner privileges on PG19 and native PG12. |
| Migration history | Before running migration steps, the online environment now refuses a purge request. At populated predecessor `3de82dbf4ebd` and populated head `d1f4a9c6e302`, the actual CLI returned a nonzero exit with the expected refusal. Each original marker and full before/after manifest matched. A predecessor downgrade also failed and the repeated normal upgrade-to-head preserved its manifest. |
| Cold backup and privilege preservation | All six captured backup components matched their recorded hashes. With the source stopped, a truncated restore failed, a fresh PG19 copy recovered, and a fresh native PG12 copy restored through CRUD. Database owner TEMPORARY and table owner INSERT revocations persisted, as did the grant option, grantee timeout and reader access. The restarted original retained its full manifest. |
| Post-cutover write fence and rollback | PG12 source, PG19 final cutoff and PG12 recovery rejected ordinary network clients under the fence. Two successive manifests matched at each cutoff. Transaction interruption, a divergent preimage, a missing used slot and partially reconciled sequence states were exercised. The recovered database matched the final PG19 cutoff with all three spent slots before PG12 accepted a new writer. |

## Guarded runtime replay

| Independent command from the issue worktree | Exit | Private output directory |
| --- | ---: | --- |
| `python3 scripts/u6_rehearsal.py data` | 0 | `.u0-runtime/u6-45f990be3e6d` |
| `python3 scripts/u6_rehearsal.py suite` | 0 | `.u0-runtime/u6-204f7501da53` |

Both commands passed all 58 existing and six added preconnection checks before opening a database. Exact pinned Linux/arm64 server, dump and restore binary versions were 12.22 and 19.0. The positive G0 probe reported verified DDL targets, zero credential reads and zero provider contacts. The migration produced 13 model tables with matching logical keys and nullability before FastAPI import. The two U1 comparisons produced empty diffs. Six focused G0 tests passed with one warning, the full backend suite passed 50 tests with 20 warnings, and pip reported no broken requirements. Independent label-filtered listings after completion found zero remaining containers, networks or volumes for all four data and seven suite allocations.

Source and forward manifests are byte-identical. The fixture contained 15 rows in 13 tables and used 9,241,455 bytes with UTF8, C/C locale and UTC. Its extensions were plpgsql 1.0 and uuid-ossp 1.1. The PG19 forward archive occupied 43,876 bytes and the native PG12 rollback archive occupied 42,481 bytes. The grantee returned `7s` and two original used slots on each restored server. The final reconciled journal contained all three used slots.

| Observed interval on this synthetic run | Seconds |
| --- | ---: |
| Initial fence through forward manifest equality | 13.407 |
| Initial fence through restored API CRUD | 14.566 |
| Last source acknowledgement marker through restored API CRUD | 14.623 |
| Initial fence through normal-service admission checks and final comparison | 29.503 |
| Native rollback decision through full manifest equality, including target provisioning | 4.980 |
| Native rollback decision through verified API CRUD | 6.062 |
| Second cutoff through reconciled PG12 API CRUD | 14.575 |

The timers, unchanged access policy for the mapped fixture, 15 recovered rows and Linux/arm64 observations apply to this local run. No deployment, external service startup, live data access or PR review occurred in this review session. Earlier independent findings and replay records remain available at `bc43f871` and `ed8e76e5`.

## Exact reviewed inputs

The two corrected paths since `9f38fdea` have sorted path/hash manifest SHA-256 `d3b4528720663414ecbac38dc48b50e4479b44450d9540b8c6fe46cf910effa5`. Across all 14 product paths relative to the approved plan at `b31050b3` the same manifest SHA-256 is `53671c05a0e8636c30628d9f096c5d909ff3c8475807b1f7da72eac3dcae160a`.

| File | SHA-256 |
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
| `docs/features/supero-stack-upgrade-u6/recovery.md` | `a334acd670798652bbd2727890feb05aaf096971a370c7eb1d8a52ac82fe71fb` |
| `postgres/start-verified.sh` | `da85de567a3b892fe409fb338a676888efe6c8298c5dd64c7873b656f257c1f7` |
| `scripts/build.sh` | `dd5d434f7e5d1bfeb3065c9ba941d0591dc3496be6f49d3ee194abf1f2143153` |
| `scripts/u6_rehearsal.py` | `f26723b779fcc28a2fb4f3771284058d12a61550e2b7967b742a90f4b505763f` |
| `docs/features/supero-stack-upgrade-u6/spec.md` | `5ad5fac79030af0089593e54b80d6e89a2ad52fc975cefd0eb1362d1956fb57a` |
| `docs/features/supero-stack-upgrade-u6/plan.md` | `681c4972cc690e68641591fda1e33b54a1cdf56705473b322907325686afdd81` |
| `docs/features/supero-stack-upgrade/supero-stack-upgrade_total_spec.md` | `5d8bfe4289828a52e6eaae331cf4df0450e9a8aa844c9c032ae59b7c39f60dfa` |
| `docs/features/supero-stack-upgrade/supero-stack-upgrade_phase_plan.md` | `85b56e29f6cdc4ec4dd0bbd090f48895a2352e195bb4dcb67409291854cfc3ac` |

## Raw independent replay evidence

The files are in the private run directories above. The backup-hashes file identifies all six private dump/role/metadata files. The published row digests capture the complete content of this generated fixture.

| Run | File | SHA-256 |
| --- | --- | --- |
| data | `backup-hashes.json` | `9d74a8b0a2e50c29632cc66daafa5183e5b3391105ad7cc747b63b5e9edac471` |
| data | `data-result.json` | `2e7c30e14e9d4bc7bab99a473e011795638df269fe34bc618e45e1687e22aee0` |
| data | `forward.json` | `f86dc33a6b3a42e8392e2adfa8cc502ac0429196db507c073dd95cac9cd2d731` |
| data | `pg12.log` | `8b4f259150b9a6e9c28510201276d03ae6bb9fbfd2a36ceef864e2b31e5daab9` |
| data | `pg19.log` | `1943d41c2e927a6ea78175676a8cc3e8592683b6ae54d4ad3e23600d5851ac6a` |
| data | `resources.json` | `dda98ab8e472d366e52dcb7f78baa610aaba3fefa6bab50c8254722ea9fd93c4` |
| data | `source.json` | `f86dc33a6b3a42e8392e2adfa8cc502ac0429196db507c073dd95cac9cd2d731` |
| suite | `pg12-capture.py.json` | `e2d55932e1621b19ff58bad0a71620f327050e03803656eab84005fe2c7a18d9` |
| suite | `pg12-capture_wire.py.json` | `0544db1508d2c42bf4098fa60f53283f4df95ebee56cb27971b56b56b224a9ef` |
| suite | `pg12.log` | `8b4f259150b9a6e9c28510201276d03ae6bb9fbfd2a36ceef864e2b31e5daab9` |
| suite | `pg19-capture.py.json` | `e2d55932e1621b19ff58bad0a71620f327050e03803656eab84005fe2c7a18d9` |
| suite | `pg19-capture_wire.py.json` | `0544db1508d2c42bf4098fa60f53283f4df95ebee56cb27971b56b56b224a9ef` |
| suite | `pg19.log` | `1943d41c2e927a6ea78175676a8cc3e8592683b6ae54d4ad3e23600d5851ac6a` |
| suite | `resources.json` | `38a6481787a8763b48031854d3e44f07641b8fe5db4bc8cf724ae9771acb29fb` |
| suite | `suite-result.json` | `aaeaf149ade07a74f87f406e5a9f70934e39f029d48dbe0e3835a5d823c75786` |

| Table | Rows | Complete sorted row SHA-256 |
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
