# U0 independent runtime validation attempt

Reviewer/executor session `/root/u0_spec_review`; author/editor `/root`. Target revision `3ca2b7c08751c376700bc96d3ccc03997d0db203`. Inputs remained read-only. No PlaySpec completion or U0 approval.

## Findings and verdict

1. **BLOCKER for positive G0: pre-existing fresh-database schema DDL fails at app import.** `backend/app/db/models.py:36` declares `body_stats = Column(JSON, index=True, nullable=True)`. SQLAlchemy emits `CREATE INDEX ix_user_body_stats ON "user" (body_stats)` using the default btree access method. PostgreSQL 12 rejects plain JSON because no default btree operator class exists. The identical declaration is present in required starting revision `ee6e6869`; analogous JSON/index=True declarations exist at lines 43, 50, 67, 108 and 135. This is an existing schema initialization defect, not an upgrade regression or unsafe-target failure. No model edits, schema workarounds, assertion weakening or DDL bypass were applied. Author must decide an in-scope correction or retain a concrete blocker; changed artifacts require independent re-review.

Verdict: **G0 positive BLOCKED; baseline FAIL at import-time DDL.** Backend pytest was initially NOT RUN; the independently executed supplemental full baseline below subsequently exited 4 during conftest/app import. Negative gate passes for its defined rejection cases. New target guards did constrain the observed DDL call to the disposable target; this partial observation cannot establish full engine/get_db/middleware/fixture lifecycle success.

## Independent pre-execution check

Re-reviewed `__test__ = False` addition in backend/test_safety.py against prior reviewed b48b2132 safety bytes. It prevents infrastructure helper collection and adds no safety bypass. No other safety implementation changes were present. Existing pre-execution approval was retained for this guarded attempt only. Stdlib negative harness independently reran: exit 0, 44 cases, all engine/connect/create/drop/app_main/credential_read/provider counters zero; stdout SHA256 `deb35ecaf4efa471abffb6b7204b633a6a2bf2650765e1aa7a4dd185facad7b3` (captured in memory). Prepare/run also saved their own raw negative outputs inside the run folder.

## Commands and actual results

| Command | Exit | Result |
|---|---:|---|
| `python3 scripts/u0_negative.py` | 0 | 44 rejection/adapter cases, all counters zero |
| `python3 scripts/u0_baseline.py prepare` | 0 | Fresh identity absent preflight, staged synthetic JWT/SMS context, pinned public images, config checks and image build succeeded |
| `python3 scripts/u0_baseline.py run 61d8b4ac01a4` | 1 | Negative recheck and runtime resource gates passed; runtime/pip checks passed; import probe failed at pre-existing DDL; further tests stopped |
| `python --version` inside inspected runner | 0 | Python 3.11.18 |
| `python -m pip freeze` inside runner | 0 | Exact resolution preserved in pip-freeze.log |
| `python -m pip check` inside runner | 0 | No broken requirements found |
| `python u0_probe.py` inside runner | 1 | Failed at guarded import create_all; raw SQLAlchemy/PostgreSQL traceback preserved |
| `python3 scripts/u0_baseline.py cleanup 61d8b4ac01a4` | 0 | Revalidated exact resources then removed owned containers/network/volumes; local evidence/image retained |

Project `supero_u0_61d8b4ac01a4`; database `supero_upgrade_test_61d8b4ac01a4`; host `supero-test-db-61d8b4ac01a4`; only synthetic DB identity. Containers: `supero_u0_61d8b4ac01a4_db`, `_redis`, `_runner`; named volumes `_db`, `_redis`; internal network `supero_u0_61d8b4ac01a4_isolated`. Endpoint selected explicitly as reviewed host-local Colima Unix socket, Engine29.2.1/API1.53 linux/arm64. Runner was started inert and resource_check(require_runner=True) passed before exec. Every exec repeated actual network/mount/ports/project checks. Raw inspect JSON was not separately persisted by the runner; successful guarded progression is the execution evidence for those checks.

GitHub checkpoints posted at start and failed outcome: issue comments 7453248341 and 7453281024.

## First-attempt verification limits (supplemental baseline below updates command status)

Positive safety pytest and full backend pytest were NOT RUN because the import probe failed first and the runner intentionally stopped. Cleanup had completed before the follow-up request to capture expected pytest collection failure, so no resources remained for that supplemental command. Full provider/credential counter summary and fixture create/drop completion were NOT reached; absence of a sentinel traceback is not a completed zero-effect positive proof. Root response assertion mismatch remains predicted/unconfirmed; legacy frontend path is statically invalid; Flutter tests absent/NOT RUN. No real provider, production DB, credential files, real CSV or notebook execution, merge or deployment was performed. Freeze is separate and pending. No G1/G2/G3/G7 or U0 completion is claimed.

## Exact run evidence hashes

All evidence below is workspace-local under `.u0-runtime/61d8b4ac01a4/` and ignored by git. Preserve raw files for reproduction; this report is the reviewable repository artifact.

| Artifact | SHA256 |
|---|---|
| `build.log` | `7c66340accb07e129eea67b06a76be9832351b9a3edd594c8a22c432e2b6d4f3` |
| `compose-config.json` | `2d7a9e579dc464df3575bd4f42c82a01814b5e23ad8ee5d60fc5a8e346d130d1` |
| `g0-import-probe.log` | `86a6837ef34638b0e93a02176d5232964130e40b9367d3c0ca261b71f292edeb` |
| `manifest.json` | `f1dbe087f18c1f46f46c73fc6a33822b4ae406f39df700f0bc2f1cc01ed64375` |
| `negative-before-start.json` | `deb35ecaf4efa471abffb6b7204b633a6a2bf2650765e1aa7a4dd185facad7b3` |
| `negative.json` | `deb35ecaf4efa471abffb6b7204b633a6a2bf2650765e1aa7a4dd185facad7b3` |
| `pip-check.log` | `9261363b733079a641c2e4cc9bc46ffa1d8336945a87f807b6cf68847dbc9b09` |
| `pip-freeze.log` | `52f49989add8946396d99c9a17dc8806475c2f975bd8a4cf7c8fc14ce80e79e0` |
| `postgres-manifest.json` | `3dfa054d014fff6d1d1713dffcef4914f7658a1ed9bfe52b6a73c4b15e61dac7` |
| `python-manifest.json` | `b78f72fe438b18191d2577d4353bfd2c773a73b6ed0caeb9543d866c4e78ef6d` |
| `redis-manifest.json` | `c2d0f48500638c7a1d1a482eef92e6181300e4a85d448940a7a62a6b96212184` |
| `results.json` | `626ee32ef5c2559f1b936c5780a7399b6332cf87621f9fd87473e93d39fcbb33` |
| `runner-start.log` | `79184f867f3c256d8e909f15af9294a5fc29a494acb7196570e9f549aecb3929` |
| `runtime.log` | `8dab88328537f15c219ff04f4c55b0150f9867347067f4b5868ed8b0769249af` |
| `startup.log` | `065dc50ecd3b8c8fbf904cc4e21d6c46110b3c8b699b59d0f18ef958ab3682e2` |

## Exact reviewed source hashes

| File | SHA256 |
|---|---|
| `backend/Dockerfile.u0-test` | `3a1c011d82b0ce2e5636b51a59253d9c0f159b6ddfa2233762ea0d197463cda8` |
| `backend/app/__init__.py` | `e3b0c44298fc1c149afbf4c8996fb92427ae41e4649b934ca495991b7852b855` |
| `backend/app/alembic/__init__.py` | `e3b0c44298fc1c149afbf4c8996fb92427ae41e4649b934ca495991b7852b855` |
| `backend/app/alembic/env.py` | `ab0604e8aeee099fa4051b746abf1f2e8053f9eefd0c9b80b03472bbd084770d` |
| `backend/app/alembic/versions/0620ce90fc8c_favor_exercise.py` | `757d9f1bead2af9b7265d1849d6b947ffb566187ff4d8a1244d5dcc0699a84c4` |
| `backend/app/alembic/versions/0b63fa5ef490_famous_fix.py` | `7b93a162b8604798a46c2c6f9850c4f5d36de7c72d4177661d90c9c871e95c4c` |
| `backend/app/alembic/versions/1a2d1b08a456_version.py` | `27dac87633fee13c21dfb2f4f4610dfceacaf09ce448177ee9ee1a9c1748353d` |
| `backend/app/alembic/versions/2c2d1560dc31_workout_update.py` | `389dd5fff9a7bd7c70f2318639f34c35d414926a5da65eecc3110cafe63f65bb` |
| `backend/app/alembic/versions/3de82dbf4ebd_create_notification_table.py` | `7538c420ede604ea4578f2212c0920057295ce42650169818cbca694508485fb` |
| `backend/app/alembic/versions/5527ccd0ca75_history_nickname.py` | `15d6cc813d8052c4ea1b16c59bc919e33645bc1b03fc9ca474227cb6c13ad2d4` |
| `backend/app/alembic/versions/7437a45e7ba7_user_like_added.py` | `c9c704c027e7de51b79ed6a7d9cd926a1686ea8ce455ccc8b2c7f00178c657fa` |
| `backend/app/alembic/versions/756849a7d396_famous_fix.py` | `85002f35cc82ff55cce0e9edb175dfc630827d2e5bd173f4d7de12d1ac92c012` |
| `backend/app/alembic/versions/75c98ce9a86f_famous_column_add.py` | `a39493197df0bf0d6c5b9d371d08a3015d588ba3c1f2735d5dc1dae8c65f0c05` |
| `backend/app/alembic/versions/843af8054732_user_claim_table.py` | `b82e9d6469bd55cf65c04eed3315c552b6947d8f236158557d90174b7b35c4e2` |
| `backend/app/alembic/versions/88f971406917_user_date_weight.py` | `30be4d24ab280b57872b7160537663ca91c133486a0085e942f8b4e1ddfba286` |
| `backend/app/alembic/versions/8c7ea9b88a28_comment_image_video.py` | `e27def717de790e6c167ecf9f5e4c55d16f8d50ab692c5f05f62f05e8d444607` |
| `backend/app/alembic/versions/91979b40eb38_create_users_table.py` | `a9fbf5d606b9576b7ec1da7005b5b3c0c2a10a295a58b96d0d525508e868258f` |
| `backend/app/alembic/versions/acbb1ca8c773_workout_update2.py` | `b36d96ce47e603b72cf80ed1b0c880111bd6a35d65e6fb74e0dd6ca576247af7` |
| `backend/app/alembic/versions/bd64108238db_famous.py` | `489aa26bb64eb8b2c2f885c8f8e8756f53e01abb15212cfb8a96c6974abcc492` |
| `backend/app/alembic/versions/bdb32e0fab7e_usr_fmc.py` | `74707f7630d99eb046ab16776a3960d17707673cd5d454aef82c33a2f5cfba43` |
| `backend/app/alembic/versions/c15a5d6c04f6_like.py` | `1adb6b4ff5912c14dab26796806980b59e151514f2273701ab2648ccb795e242` |
| `backend/app/alembic/versions/d6670fe01a23_famous_column_alter.py` | `8311e6fc9bd6b4a0d8e24fb10a62db551c4439aebe371e792c7843f8cefe6ad4` |
| `backend/app/alembic/versions/d791b564e557_famous_column_add2.py` | `5e82d4bfd3139506ff0be38f7ba084fb04649ec6f3ef96ae3f319c4ac88fd9eb` |
| `backend/app/alembic/versions/ee85ef9960c7_famous_fix2.py` | `141b3d2169c223c13496fd74c854b09f2e8eb5874047606957ccfc75e079e505` |
| `backend/app/alembic/versions/ef82ee932943_isman.py` | `eb6676f5f27907050288963556c160521d13f14b92ba4281f6fc9cce62aba68f` |
| `backend/app/api/__init__.py` | `e3b0c44298fc1c149afbf4c8996fb92427ae41e4649b934ca495991b7852b855` |
| `backend/app/api/api_v1/__init__.py` | `e3b0c44298fc1c149afbf4c8996fb92427ae41e4649b934ca495991b7852b855` |
| `backend/app/api/api_v1/routers/__init__.py` | `e3b0c44298fc1c149afbf4c8996fb92427ae41e4649b934ca495991b7852b855` |
| `backend/app/api/api_v1/routers/auth.py` | `d0d74582f46c1ec1ff76c038835a13db91d5c0dc3641408f81c55423b666fce8` |
| `backend/app/api/api_v1/routers/comment.py` | `def6dfd3a5b94ca849929381b88434ad942745aafc3d335a2128f4ff7002970b` |
| `backend/app/api/api_v1/routers/exercise.py` | `275af0d78f049c645e3b71a04221672678fec0ecf80dc91cdd7c6823a706e7e0` |
| `backend/app/api/api_v1/routers/famous.py` | `3220094305ba0c69a63b3eb5f40cd33007f541b9d150b908c08a5d9d92997231` |
| `backend/app/api/api_v1/routers/history.py` | `ab695c9b52b37ae26b552a7e9b02a8da85920560fc461ff2bcc92fd1336bb84e` |
| `backend/app/api/api_v1/routers/images.py` | `9072be741366bb330129de3d97eefa6e200c98c5ed91417d47ac36128f28fccd` |
| `backend/app/api/api_v1/routers/interview.py` | `2bac6c0bde92fa250bad9dfc214b43701ca98000cb0c621bb948f76c3c4dc0f2` |
| `backend/app/api/api_v1/routers/notification.py` | `43e294f0518e73f6f40a2068483aee7ea59b178177f39e1e37ec51be7fec02e4` |
| `backend/app/api/api_v1/routers/tests/__init__.py` | `e3b0c44298fc1c149afbf4c8996fb92427ae41e4649b934ca495991b7852b855` |
| `backend/app/api/api_v1/routers/tests/test_auth.py` | `dd552857321ed9ff507c503023e964b4d1981d7099c576c85332b21bf75a8788` |
| `backend/app/api/api_v1/routers/tests/test_users.py` | `df47351abaebc962ffea0eda89f570af3f9f24e76cd5c13c7e2d91db819eeba5` |
| `backend/app/api/api_v1/routers/users.py` | `34c8c8b5f703ab4632c024f37685b254d0b27751d4a8504e89ec2ddd9d98dbb6` |
| `backend/app/api/api_v1/routers/version.py` | `00acf01624da9a8591e8169d624a7cac7fc6ef2b33868067846d6eb8ce514a37` |
| `backend/app/api/api_v1/routers/videos.py` | `fe0bb6902120035b160557ecdc668a957a5eb33c3814ae9ddc9664e2119d0d69` |
| `backend/app/api/api_v1/routers/workout.py` | `20d82ddad35622f13f84baed7530b8f01f73b92f14c59d0fd8f3d3118e938c74` |
| `backend/app/api/dependencies/__init__.py` | `e3b0c44298fc1c149afbf4c8996fb92427ae41e4649b934ca495991b7852b855` |
| `backend/app/core/__init__.py` | `e3b0c44298fc1c149afbf4c8996fb92427ae41e4649b934ca495991b7852b855` |
| `backend/app/core/auth.py` | `ea27d11855309a05e50ed7e5a1684fca869e771184c0fe2bffd930b4d8661da9` |
| `backend/app/core/celery_app.py` | `87413c52bc20dc8c168349b075fa87294322ace78a74e79fbe1db679bcbc24b2` |
| `backend/app/core/config.py` | `36553f3c1ac1a9cb3a4785516383615c35b90adf062f4edd82b32b733c90b568` |
| `backend/app/core/firebase.py` | `d7deedc7de88e03f403c544ba846189feaa333a6c84bf09c6aa8294ad13dc819` |
| `backend/app/core/image_resize.py` | `ffa9be6e8c72013072c2d4473c8eb5cf5379109f81524c0848b2d10cb0a08de2` |
| `backend/app/core/security.py` | `b1410cfeef29b049dd60bfd4ab4979492f87623b3bd1b71e34fe0fbc32addf96` |
| `backend/app/db/__init__.py` | `e3b0c44298fc1c149afbf4c8996fb92427ae41e4649b934ca495991b7852b855` |
| `backend/app/db/crud.py` | `a7022e0e4152e332b31caa2e706fd8f241cb9ffa44af02651aedd9bec2898668` |
| `backend/app/db/crud_comment.py` | `5ffc7006bec12ec2cac8bf1843b40c8a950b9b4b630d38e21f035621aeb2010e` |
| `backend/app/db/crud_exercise.py` | `d319d20633d19d4de8e72ece089a3843b5148986d3d04ad32868fa6e583d0889` |
| `backend/app/db/crud_famous.py` | `96bdc3b5b6a0eadf45be1c3e09f83b6b83aa10829472bcb5cd2a8e706e910ad0` |
| `backend/app/db/crud_history.py` | `84077b5e8781b48677e92618f1a5822692d845efaeaed7280eefd7b6837555b8` |
| `backend/app/db/crud_image.py` | `3de356f24973d999c1f93f83ad331508e968bb681bd6e15de0a06f50989be6a2` |
| `backend/app/db/crud_interview.py` | `2e734f928cbc5a10b60a594046ed8e651d9f830806a327fedfe01ad4e9b1e095` |
| `backend/app/db/crud_notification.py` | `d2de1251c17f489386cfd9040a619b39e10688f5e008b91093a41823ee56552f` |
| `backend/app/db/crud_reply.py` | `b931755eaf16ae0b2a87d3f903bac18ec6aa6c3cdf09584a9326f60c00e41945` |
| `backend/app/db/crud_version.py` | `18d982c535dc45b24ce7b4c3a09a6e8ff71d1828f5ddbcfc1a09a1cc88312545` |
| `backend/app/db/crud_video.py` | `d40f82281362799f18350c89a76014535ed4827e21ace3ae6c1e2ab81f0c6424` |
| `backend/app/db/crud_workout.py` | `23203b6016f0c4b6ac9a6d82793a5d2db8efb0e3c65e2b95e9b0831643795150` |
| `backend/app/db/models.py` | `a568930f537e3a7f7d2f80dbb511674b88a0c1058e268db1703cfacec1d81940` |
| `backend/app/db/schemas.py` | `afd77a1964f6dfe9ee8d4aba7cf302b6b9b7c4ef4718dbfa3744fc66cb82e463` |
| `backend/app/db/session.py` | `0e756452f2cbccaf3d4bc24b392ec66cf7e31b150d46ef9774ec73f52c5b7f8d` |
| `backend/app/db/sqlal_mutable_array.py` | `621318d0c0b719169e9ef17970230778fecde52f0fdd2756368bce241f71a12f` |
| `backend/app/initial_data.py` | `727eabf5d047d944cf89415eb1e0c2bcf2ef6ebe9bd6fcd8fd4d83a3e41e361b` |
| `backend/app/main.py` | `ecbdb3d4dc37fccb2ccce64193d5e536c5fb755779751d82a4a0d2c1cd5318df` |
| `backend/app/tasks.py` | `c255aeafc36c7c32e71cc514b6ef69f9773795bd43f176233c260a37f81e93fe` |
| `backend/app/tests/__init__.py` | `e3b0c44298fc1c149afbf4c8996fb92427ae41e4649b934ca495991b7852b855` |
| `backend/app/tests/test_main.py` | `36b5f11eb584561996f16963e325f9a3e5e2c48203726bdecc48784cbd53f602` |
| `backend/app/tests/test_tasks.py` | `f8ca87ac33b4875a0033b87e0336bdbbcfddc0acc8309f6bfd989fe7aca2b9e4` |
| `backend/app/tests/test_u0_safety.py` | `8b0d53c56ca810b16910be16842382314fdf5c162770b3734bb5321ce92a7131` |
| `backend/conftest.py` | `9c45326f4b8c2424965c0944066a39cdbe9293f2a2bb7390a50602d25a94e2e5` |
| `backend/requirements.txt` | `ec25bd7dbb280c3e1a4b811a6341176b62ecba638e5a69f5ca143aa24339289f` |
| `backend/test_safety.py` | `5799cfaa41619f63fb9c3ae8890d27c7e3bedfe22970da8482f3f1189862f42e` |
| `backend/u0_probe.py` | `c9efc7a554233343d999347b48b6d5ecc8fd419a886d697124bc893c2403a430` |
| `compose.u0-test.yml` | `c01250098e743ba5da6e174757268e1c0aace6161e854e92c7ee4c056f72dc4c` |
| `scripts/u0_baseline.py` | `59dbbcadeb8190012fc29451acb263af1baa910ee346f55041b7300075e61160` |
| `scripts/u0_negative.py` | `adad3b3aace8453f08465e8e9394bfde203e42b0de3a6e0581e40b32c66c3e47` |

Staged-context raw hashes (including sanitized security source and SMS test stub) are recorded in manifest.json; source hashes above identify original repository inputs without exposing credential values. Compose config and public image-manifest evidence identify the pinned image digests/architecture.

## Supplemental independent full-baseline attempt

To execute the explicitly required backend baseline command without suppressing the observed defect, created a second fresh disposable project from the same reviewed source revision `3ca2b7c08751c376700bc96d3ccc03997d0db203`. This is a failing baseline observation, not a G0-positive approval or DDL bypass.

| Command | Exit | Result |
|---|---:|---|
| `python3 scripts/u0_baseline.py prepare` | 0 | New token eecad71389c4, cached image build, fresh-resource absence checks |
| `python3 scripts/u0_baseline.py run eecad71389c4` | 1 | Negative 44/all-zero, inspected inert runner, pip check PASS; import probe reproduced known JSON index failure |
| Safe `runpy.run_path('scripts/u0_baseline.py')` helper load; endpoint/source-hash/negative/resource_check(require_runner=True) | 0 | No main/prepare/run side effect from helper load; current source hashes, local endpoint and exact actual runner resources revalidated before the following exec |
| `docker --context colima exec supero_u0_eecad71389c4_runner python -m pytest -v --tb=line` | 4 | Actual unchanged full backend pytest attempted; conftest/app import fails at ix_user_body_stats JSON btree DDL; no assertions executed |
| `python3 scripts/u0_baseline.py cleanup eecad71389c4` | 0 | Exact known containers/network/volumes revalidated and removed |

Preserved sanitized actual container IDs, project labels, network attachments, mount identities/destinations and port bindings in `independent-resource-check.json`; no full environment/secret values were copied. Independent execution wrapper result/command is in `baseline-independent-result.json`, raw pytest traceback in `baseline-independent.log`. Source hashes and guarded staging/provider barriers were unchanged. The failed import probe was not relabeled a pass. No schema suppression, skip, mock-DDL or model change was introduced.

Current final classification: **backend baseline FAIL (pytest exit4 at conftest/app import); positive G0 BLOCKED; test_main assertion behavior NOT RUN/predicted only; positive safety suite NOT RUN.** Root cause is the unchanged models.py plain JSON default btree indexing described above. Fixture lifecycle and successful app/middleware execution remain unverified. Whole G1/G2/G3/G7, freeze, U0 and PR approval remain pending. Both disposable attempts were guarded-cleaned; local source staging, logs and built images remain as evidence. GitHub supplemental test-start/failure checkpoints: 7453305564, 7453309304.

### Supplemental raw evidence hashes

Workspace-local `.u0-runtime/eecad71389c4/`:

| Artifact | SHA256 |
|---|---|
| `baseline-independent-result.json` | `68ef886dcafb7bc7a74b13a5b01dc1ea2ef2842b715f6ef56250769784eca713` |
| `baseline-independent.log` | `0cbb244fd65553544abedd83b66c73b944c1314aeae10cd44500172bd2d50049` |
| `build.log` | `560a8ec29aae8e239b0adcc6f8508897fb214a9f891e5759f076f4a11c4bcdc1` |
| `compose-config.json` | `e357525ec2ff3e7cd8f1145e6b2aa0a28fab89bd9d2e9c9ae61fa1d2f5c1d236` |
| `g0-import-probe.log` | `86a6837ef34638b0e93a02176d5232964130e40b9367d3c0ca261b71f292edeb` |
| `independent-resource-check.json` | `1119de38d6f06f0de5d4146f25a136aae6160930e2268ff6dd0e025dc0c3ea9f` |
| `manifest.json` | `564be681658f36a9730412275e295170f2fa379597ffed3d7524f78dbeca5ed2` |
| `negative-before-start.json` | `deb35ecaf4efa471abffb6b7204b633a6a2bf2650765e1aa7a4dd185facad7b3` |
| `negative.json` | `deb35ecaf4efa471abffb6b7204b633a6a2bf2650765e1aa7a4dd185facad7b3` |
| `pip-check.log` | `9261363b733079a641c2e4cc9bc46ffa1d8336945a87f807b6cf68847dbc9b09` |
| `pip-freeze.log` | `52f49989add8946396d99c9a17dc8806475c2f975bd8a4cf7c8fc14ce80e79e0` |
| `postgres-manifest.json` | `3dfa054d014fff6d1d1713dffcef4914f7658a1ed9bfe52b6a73c4b15e61dac7` |
| `python-manifest.json` | `b78f72fe438b18191d2577d4353bfd2c773a73b6ed0caeb9543d866c4e78ef6d` |
| `redis-manifest.json` | `c2d0f48500638c7a1d1a482eef92e6181300e4a85d448940a7a62a6b96212184` |
| `results.json` | `626ee32ef5c2559f1b936c5780a7399b6332cf87621f9fd87473e93d39fcbb33` |
| `runner-start.log` | `02e4d24937774dd1c69b8ec347f17c9f179e0292b55b567cc2df4d778de0bd2d` |
| `runtime.log` | `8dab88328537f15c219ff04f4c55b0150f9867347067f4b5868ed8b0769249af` |
| `startup.log` | `212e75095ec0856f221e221cc964f5de5686056a7977d58914937acae7f1cb77` |
