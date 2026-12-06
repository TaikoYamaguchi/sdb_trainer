# U0 bootstrap repaired-baseline independent runtime verification

Reviewer/executor `/root/playspec_independent_review`; author/editor `/root`. Target runtime source revision from manifest: `e73e81573708d71a6a5794750fcb3cfb18a1a064`. Observed verification HEAD: `e73e81573708d71a6a5794750fcb3cfb18a1a064`; backend/safety runner/negative/Compose have no differences from independently reviewed model patch commit `f48368e3b2240518f26ccc583e5c7d75b9c8b539`. Model SHA256 remains `4637f84b59482215ff997dd1c7557bb83d429f43ade46d3c219abd29330de99d`.

## Severity-ordered findings

1. **Existing backend baseline failure, not repaired by U0:** unchanged fixtures `backend/conftest.py:71–104` omit mandatory User.username. Independent full pytest produced 13 setup errors, all PostgreSQL NotNullViolation/SQLAlchemy IntegrityError for username. AST comparison confirms test_user/test_superuser fixture functions are unchanged from starting revision ee6e6869d031b11dfc5d9ef20dfc5cbb108e1020. The six-index repair leaves this field unchanged.
2. **Existing application/test contract mismatches:** signup uses OAuth2PasswordRequestForm.nickname, which does not exist (`backend/app/api/api_v1/routers/auth.py:78`); unauthenticated users/me test expects 401 but gets 404 (`.../routers/tests/test_users.py:95`); root response differs from Hello World (`backend/app/tests/test_main.py:4`). These are three actual test failures. Compared relevant auth/router tests/root test against starting revision: unchanged. They were previously masked by import-time JSON-index DDL failure; no claim is made that old fresh-baseline execution reached them.

No new disposable-safety or six-index-patch blocker found. **Verdict: positive G0 safety/import/DDL verification PASS at these bytes; repaired backend baseline FAIL (3 failed, 6 passed, 13 errors, exit 1).** This approves the bounded repaired-bootstrap evidence only. U0/freeze/final/PR completion is not approved; no PlaySpec phase was completed. Preserve earlier original import-DDL failure separately from this repaired-baseline result.

## Independent checks before execution

Loaded unchanged runner helpers with runpy without invoking main. Compared every current manifest source SHA256 and staged-context SHA256, exact token/project identity, explicit host-local Colima endpoint, Compose config and actual live resource identities using endpoint(), validate_config() and resource_check(token, require_runner=True). Every executed test/probe command was preceded by that full actual resource check and followed by a final resource check. Runner uses explicit `docker --context colima`; runtime network is the project internal isolated network, no published ports or host data mounts, only expected newly owned named volumes/containers. Sanitized actual resource evidence is saved separately; no full environment was copied.

Token `ca78730adefe`; project `supero_u0_ca78730adefe`; exact containers `_db`, `_redis`, `_runner`; named volumes `_db`, `_redis`; network `_isolated` under that project prefix. No production Compose overlay, production endpoint or real data resource was used.

## Actual independent commands and exits

| Command (container exec always through reviewed helper after resource check) | Exit | Actual result |
|---|---:|---|
| python3 scripts/u0_negative.py | 0 | 44 cases, all engine/connect/create/drop/app_main/credential_read/provider counters zero |
| docker --context colima exec supero_u0_ca78730adefe_runner python u0_probe.py | 0 | passed=true; real import create_all, fixture create_all/drop_all; all three DDL binds verified; credential_read=0, provider=0; synthetic JWT verified; 3 provider callables disabled; dependency overrides restored |
| docker --context colima exec supero_u0_ca78730adefe_runner python -m pytest -v --tb=line app/tests/test_u0_safety.py | 0 | 5 passed: real engine/SessionLocal/get_db/test_db binds; middleware bind while override active; exception cleanup; outer transaction rollback; Firebase send disabled |
| docker --context colima exec supero_u0_ca78730adefe_runner python -m pytest -v --tb=line | 1 | 3 failed, 6 passed, 13 setup errors; safety tests also passed in full collection |
| python3 scripts/u0_baseline.py cleanup ca78730adefe | 0 | Full reviewed identity checks passed before exact-owned removal |

Probe DDL sequence is exactly `[create_all, create_all, drop_all]`, all targets verified. Negative and positive probe counters describe their instrumented executions; full baseline was not wrapped with global provider/file/DDL counters, so its global counter totals are not asserted. Existing guard/isolated-context constraints remained active. Warnings include Python 3.11 Google support horizon, SQLAlchemy declarative_base, crypt and Starlette/anyio deprecations; they did not cause these failures.

## Cleanup and evidence

After capturing independent raw logs/results/resource evidence, revalidated endpoint and all live resources, invoked the unchanged guarded cleanup with exact token, then independently inspected all three expected containers, both volumes and the network. **All six expected resources are absent.** Local evidence, staging and built image are retained. No other project/resource cleanup, prune, service restart, source modification, test modification, PR action or gate advancement was performed.

Raw evidence paths are below `.u0-runtime/ca78730adefe/` and remain ignored repository-local artifacts:

| File | SHA256 |
|---|---|
| manifest.json | 14c69613537760ed5cf103e97464c54ffc80a727114817679674ce67edb76bbf |
| independent-resource-check.json | e3588aa9216faaa9af29fdd4e885e4f7805d2e6d53659b3519eb457539edaca0 |
| independent-results.json | 35f94ed38f6b99b1405d235c0d822214195d742546dc5a94ab6728a6e9273cde |
| independent-negative.log | deb35ecaf4efa471abffb6b7204b633a6a2bf2650765e1aa7a4dd185facad7b3 |
| independent-probe.log | b6e349c1a3ad76a04f2c9414a15d8b842ab470c0463fd50801b197715f66c3a2 |
| independent-positive.log | a0728c5d8ed8711020ded5c3fd93f19f960770360eb1076e8cc1c951f4ebb975 |
| independent-baseline.log | 71dfa7128b09564095ac17240ffe3863e4f616034b16d6dd5a18ef32ad8c9343 |
| independent-cleanup.log | 68b3d5228e5df21c2e99f37177b896961763d7e412b1cf146310029ac844a36f |
| independent-cleanup-confirmation.json | 8f6fc2f961987037f654d07e0885b328e080464f53e846d37df9b2b057320c5b |

## Verification limits

The disposable project/image was originally prepared and built by the author; reviewer independently verified manifest source/context hashes, actual runtime ownership/isolation, and executed the current probe/safety/full baseline commands. Did not rebuild independently, rerun dependency freeze, qualify latest runtime/native/editor replacements, inspect real credential files or CSV contents, execute notebooks, access production DB/providers, merge or deploy. Evidence supports this explicit isolated baseline only and does not establish production migration/index safety. Engine/provider identities are not independently authenticated by a session-label claim. Later changed source bytes require renewed independent review.
