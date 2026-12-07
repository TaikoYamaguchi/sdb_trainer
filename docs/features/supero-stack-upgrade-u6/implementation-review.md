# Independent U6 implementation re-review

**Changes required for synthetic draft validation.** Revision `9f38fdea32745fea2add10f622db968d82b47e33`, tree `e0cd5032e5a5b20a4b8788b3e3078d6b8984ab59`. Separate reviewer session `/root/implementation_review` reproduced the backup, rollback and migration suites. The six prior findings are resolved on the synthetic fixture. Positive forward admission on the ordinary application connection and creation of the target database from template0 remain outstanding. G5 and U6 closure also require owner objectives and representative workload evidence.

## Findings in severity order

1. **High. A valid receipt starts a postmaster that still rejects the ordinary application connection.** The second PG19 fence persists the server-namespace-only HBA rule in PGDATA and explicitly verifies that another client address is rejected (`scripts/u6_rehearsal.py:319–338,463`). The code reopens only the recovered PG12 database (line 517). The admission test then seals that same fenced PG19 volume (lines 448, 530–552). Its positive restart uses `pg_isready` on loopback and `psql` on a local Unix socket (lines 580–590). The result `verified ready` therefore demonstrates a running server and a readable journal inside the container. The ordinary API and worker connection still encounters the HBA rejection. Exercise forward admission independently of the rollback scenario, activate intended application access only after verification, and authenticate from an ordinary client against the exact gated server in both overlays.
2. **Medium. The rehearsed restore takes the default database template.** The approved plan (line 15) and recovery procedure specify template0. The runner instead supplies the destination name as POSTGRES_DB during `Cluster.start()`; restore verifies the resulting locale and changes ownership later. Inspection of both pinned image entrypoints returned `CREATE DATABASE :"db" ;`, which takes template1. The fixed pristine images gave matching manifests, but the claimed template0 procedure has no runtime evidence. Create the newly owned target explicitly from template0 with the required locale/encoding and source ownership.

## Disposition of earlier findings

- **Cold rollback.** The run verified hashes of both three-file backup bundles. PG12 stayed stopped across the forward retry, native rollback, CRUD and reconciliation. The restarted source still matched its initial manifest.
- **Write fence.** Ordinary network clients were denied at the PG12 source, PG19 cutoff and PG12 reconciliation. The verifier checked drained sessions and two equal manifests before each cutoff. Post-repair PG12 and final PG19 manifests matched before the PG12 writer reopened.
- **Negative admission.** The runner used current-start output plus exit code 1 and exited/restarting state for every negative case. Each overlay denied missing, crossed, wrong-volume, revoked and stale evidence. The actual failed restore volume also returned exit 1 when provided a different target's external digest.
- **Owner ACLs.** The source and forward manifests were byte-identical, including the explicit loss of TEMPORARY by PUBLIC and the database owner, and loss of INSERT by the owner of temporaryVideo. Captured ACLs retained the group CONNECT grant with grant option. The only ACL normalization discards the PG19-only intrinsic owner MAINTAIN privilege.
- **Migration direction.** A downgrade attempt from the predecessor was rejected within the transaction. A new connection observed `3de82dbf4ebd` unchanged.
- **Timing.** Native recovery timing now starts before allocating the target and ends after the verified request.

## Independent replay

| Command in the issue worktree | Exit | Evidence |
| --- | ---: | --- |
| `python3 scripts/u6_rehearsal.py data` | 0 | `.u0-runtime/u6-c4f692622af6` |
| `python3 scripts/u6_rehearsal.py suite` | 0 | `.u0-runtime/u6-85b2b0a5f3e5` |

Both runs emitted successful results for the 58 original and six added G0 rejection checks. Verified Linux/arm64 binary versions were 12.22 and 19.0 for postgres, pg_dump and pg_restore. After teardown, label-filtered Docker queries showed zero containers, volumes or networks for all four data allocations and all seven suite allocations. The only image-content probes used the pinned images with networking disabled. No normal Compose stack or production target was started.

The rehearsal covered 15 rows in 13 user tables and 9,241,455 bytes with UTF8, C/C locale, UTC, plpgsql 1.0 and uuid-ossp 1.1. The forward and native custom archives contained 43,876 and 42,481 bytes. Both U1 API and wire comparisons returned empty diffs. Alembic reached `d1f4a9c6e302` through the real historical chain. The positive G0 probe reported verified DDL targets and zero credential/provider reads. Six focused G0 tests passed and the full suite passed 50 tests with 20 warnings. The fixture retained three spent slots after reconciliation. The run measured 13.776 seconds from its initial fence to verified PG19 CRUD, 13.835 seconds from its acknowledgment marker, 5.880 seconds from rollback initiation to verified native PG12 CRUD, and 14.631 seconds for post-cutover reconciliation through verified CRUD.

The database size, extension inventory and timing results are specific to this generated fixture. Operational RPO, RTO, allowed write interruption and representative deployed inventory are outstanding. This review does not certify G5 or authorize operational action. Historical findings and the first replay are preserved in commit `bc43f871`.

## Reviewed inputs

The five changed product paths have combined manifest SHA-256 `b28744797f401b30c52d9749667d0e39b5b3827d159ab6a1e46ea90886f3b77a`. Across the 14 product paths measured from plan commit `b31050b3`, the sorted path/hash manifest SHA-256 is `9872523db03961abe459deb22fd1dbdd27726b0063eae6bc4d590afd1276af53`.

| Path | SHA-256 |
| --- | --- |
| `backend/alembic.ini` | `fae60016e00403eefc577df779f4e3d8524d2d7af7039b53a509f05598613ca4` |
| `backend/app/alembic.ini` | `7d36e99dc276f7ccac61605da11ac3bf04449b4014023ec62378a34c0639f7d5` |
| `backend/app/alembic/catalog_u6.py` | `c58a5bfbb3d473a277194ff08e2435b466d36c079b0b7264801475fcf09655dc` |
| `backend/app/alembic/env.py` | `9355f23624bba74046f851f73a67751ceca632f1e23c49700db5837ff18b7a1e` |
| `backend/app/alembic/versions/d1f4a9c6e302_u5_application_schema.py` | `a7ec0493b110f175f596aff829d80849cacecaa3dcc22d79bbcd4728cf3a891f` |
| `docker-compose.yml` | `2b23c4348a5234a678f83c3ad234509ffa9ed40b576e41198e1a6b4bae2c8f4e` |
| `docs/features/supero-stack-upgrade-u6/evidence/api.py` | `f8971a8cd33dac614ec8e60f0086bc0effdd1fdc2c24b7e2e5f7681d49844b21` |
| `docs/features/supero-stack-upgrade-u6/evidence/check_schema.py` | `c957b265e9bf6c536840ce482137f2d10c863d2023ebc65f8b4bfc58a71545b7` |
| `docs/features/supero-stack-upgrade-u6/evidence/fixture.sql` | `2baec0336cff2c0cf7e325a80a8e7b48f91a134bc752cd4fa46f6e7205f1dab2` |
| `docs/features/supero-stack-upgrade-u6/evidence/manifest.py` | `402820f00a0d6b094e9d22df14a9d1bce27c5e6522649c799958b906ae90585a` |
| `docs/features/supero-stack-upgrade-u6/recovery.md` | `a334acd670798652bbd2727890feb05aaf096971a370c7eb1d8a52ac82fe71fb` |
| `postgres/start-verified.sh` | `da85de567a3b892fe409fb338a676888efe6c8298c5dd64c7873b656f257c1f7` |
| `scripts/build.sh` | `dd5d434f7e5d1bfeb3065c9ba941d0591dc3496be6f49d3ee194abf1f2143153` |
| `scripts/u6_rehearsal.py` | `c631e51900b811eef9907c819dd0665bbff0cfe34ffd61f79d3a51ef3ac42b2a` |
| `docs/features/supero-stack-upgrade-u6/spec.md` | `5ad5fac79030af0089593e54b80d6e89a2ad52fc975cefd0eb1362d1956fb57a` |
| `docs/features/supero-stack-upgrade-u6/plan.md` | `681c4972cc690e68641591fda1e33b54a1cdf56705473b322907325686afdd81` |
| `docs/features/supero-stack-upgrade/supero-stack-upgrade_total_spec.md` | `5d8bfe4289828a52e6eaae331cf4df0450e9a8aa844c9c032ae59b7c39f60dfa` |
| `docs/features/supero-stack-upgrade/supero-stack-upgrade_phase_plan.md` | `85b56e29f6cdc4ec4dd0bbd090f48895a2352e195bb4dcb67409291854cfc3ac` |

## Raw evidence

Output directories are identified in the replay table. The source and forward manifest files retain all ordered table hashes and counts; the recorded backup-hashes file retains the digests of both sets of private backup components.

| Run | File | SHA-256 |
| --- | --- | --- |
| data | `backup-hashes.json` | `3ca3fab90247e8dc628dd8107bfb7c9b99aa7fc182f16b7997f44275c27fcfcb` |
| data | `data-result.json` | `438ff4a4754c40e1ca0c3fc3301b7f9eb344ebd01309734e62520cbe26adfeaa` |
| data | `forward.json` | `f86dc33a6b3a42e8392e2adfa8cc502ac0429196db507c073dd95cac9cd2d731` |
| data | `pg12.log` | `8b4f259150b9a6e9c28510201276d03ae6bb9fbfd2a36ceef864e2b31e5daab9` |
| data | `pg19.log` | `1943d41c2e927a6ea78175676a8cc3e8592683b6ae54d4ad3e23600d5851ac6a` |
| data | `resources.json` | `d63c2e9d73035576fb430bed82f350d1d698020ca92d017d2ad2c35133dac209` |
| data | `source.json` | `f86dc33a6b3a42e8392e2adfa8cc502ac0429196db507c073dd95cac9cd2d731` |
| suite | `pg12-capture.py.json` | `e2d55932e1621b19ff58bad0a71620f327050e03803656eab84005fe2c7a18d9` |
| suite | `pg12-capture_wire.py.json` | `0544db1508d2c42bf4098fa60f53283f4df95ebee56cb27971b56b56b224a9ef` |
| suite | `pg12.log` | `8b4f259150b9a6e9c28510201276d03ae6bb9fbfd2a36ceef864e2b31e5daab9` |
| suite | `pg19-capture.py.json` | `e2d55932e1621b19ff58bad0a71620f327050e03803656eab84005fe2c7a18d9` |
| suite | `pg19-capture_wire.py.json` | `0544db1508d2c42bf4098fa60f53283f4df95ebee56cb27971b56b56b224a9ef` |
| suite | `pg19.log` | `1943d41c2e927a6ea78175676a8cc3e8592683b6ae54d4ad3e23600d5851ac6a` |
| suite | `resources.json` | `7adf36edb6c83fe03f66aa1b9866c80db3111f02bcee583baece8354e0594b42` |
| suite | `suite-result.json` | `883077af5927860fc0f96929edd15b413f0ffd16b5af3b72c19f47761601ddc3` |
