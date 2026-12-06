# U1 runtime and API verification

Issue #6, Novis job `job_20261206T104144Z_115febeada22`, mono-spec task `supero-stack-upgrade-u1`. The runtime and suite revision is `324fd16d0ae7a1262d43bdc6a62ee662b4491158`. The merged baseline is `0568da14efab0c96c48b194e28f2eca9259cf93d`. The raw input hashes are in `evidence/implementation.sha256`. The separate implementation reviewer recorded the successive revisions and findings in `implementation-review.md`.

## Runtime, persistence and authentication

The server image runs Python 3.15.2. Its 26 direct requirements resolve to the same 104 installed distributions as U0, including pip. SQLAlchemy 2.1.10 selects the installed psycopg2 driver for the existing implicit PostgreSQL URL. The 58 negative guard cases reject unsafe input URLs, binds and DBAPI arguments before connecting, collecting tests or touching DDL. The real probe checked the import and fixture create/create/drop binds, restored overrides, and recorded zero credential reads and zero provider calls. Six positive checks passed. The final run used isolated PostgreSQL 12 and Redis 7 on linux/arm64 and verified removal of its three containers, two volumes and network.

The request middleware now owns one session and transaction for both router dependencies and authentication. CRUD flushes writes. A successful serialized response commits and errors roll back before close. Tests cover concurrent independent database connections, handled failures, exceptions, cancellation, serialization failure, commit failure, and a real account deletion whose later cleanup fails after the workout deletion. Fresh reads verified the affected user, relationships and associated workout, exercise and history rows. Notification work receives copied values after commit. Anonymous saves, missing followers, provider failure and failed commit have isolated tests with a recording substitute.

Real form login verified a synthetic hash from the old passlib/bcrypt image and an independently generated new hash. The old backend used the first 72 UTF-8 bytes for bcrypt. The candidate preserves that behavior and checks the entire input for oversized or NUL-containing passwords first. A fixed signed synthetic token has identical SHA-256 on both runtimes and yields the same authorization outcome. The upgraded server preserves the six PostgreSQL JSON declarations and their index state. U6 retains the existing Alembic JSONB drift.

## API comparisons

The generated OpenAPI contains 70 paths, 76 operations and 45 schemas. The nine differences are annotations on existing fields. Five file fields gained the octet-stream contentMediaType annotation and four OAuth form fields gained a password format hint. The multipart transport and form content types, routes, field requirements, permissions, response models and statuses compare equal. The live PNG upload, file readback and real OAuth form exercise those annotations. See `evidence/openapi-diff.json` and both raw schemas.

The original fixture differs at one pointer, the generated workout date. Both values have six fractional digits and no timezone suffix. The paired collector fixes the workout clock, and its exact response matches. Separate model tests cover UTC and offset-aware datetime output. The collector compares all nested values, types, array order and headers and records synthetic bearer digests only. The paired scenarios include a real login, a mixed Unicode/JSON-string workout, structured JSON, upload, a populated 20+2 history page boundary and current/retired account paths.

| Operation | Merged U0 observation | U1 branch result |
|---|---|---|
| Well-formed form signup, new email | HTTP 500, OAuth form attribute lookup raised AttributeError | B1 returns 422 and directs the client to /api/usercreate. Fresh DB read shows no insert. |
| Same form with duplicate email | HTTP 500 before the duplicate lookup | B1 returns 409 with Account already exists and the Bearer challenge. |
| JSON signup, duplicate email with different nickname | HTTP 500, the old handler referenced nonexistent HTTP_403_NOT_FOUND | B1 specifies 403 and 이메일이 중복 됐습니다. This is an actual 500→403 repair. Duplicate nickname still takes precedence at 404. |
| Retired GET /api/v1/users/me and GET/PUT/DELETE by ID | HTTP 404 | B2 preserves 404 across all roles and existing/missing IDs, with unchanged rows. |

See `evidence/wire-diff.json`, `responses-diff.json`, and their complete before/after JSON files. The form, JSON duplicate and retired-route decisions are explicit PR design choices for review before merge.

## Original suite coverage

| Legacy assertion or test | Current check |
|---|---|
| test_login, test_wrong_password, test_wrong_login | Actual hash verification, exact bearer fields, rejection for wrong password or unknown subject, and matched 401 challenge. Fixtures no longer bypass password verification. |
| test_signup, test_resignup | The obsolete two-field creation assertion becomes B1 rejection plus real complete-profile registration, fresh DB read and login. Duplicate form still expects 409. |
| test_get_users | The four original fields plus the complete 24-field response, 401/403/200 role behavior and Content-Range. |
| test_delete_user, test_delete_user_not_found | Retired authenticated/anonymous DELETE returns 404. Current self-delete checks persistence, rollback and another account’s survival. |
| test_edit_user, test_edit_user_not_found | Retired PUT returns 404. Current PUT by email persists each supported changed profile field and GET confirms the result. |
| test_get_user, test_user_not_found, test_authenticated_user_me | Retired item/me matrix plus current GET by email. The old first_name/last_name/admin mutation assertion is retired with the old handlers. |
| test_unauthenticated_routes, test_unauthorized_routes | Live list and self-delete denials, combined with role-independent 404s for the retired handlers. |
| test_read_main, test_example_task, five original G0 safety tests | Exact observed root payload, original synchronous task behavior and retained bind/rollback/provider/cleanup assertions on the new factory. |

## Commands and outcomes

The no-cache package-only build used `docker --context colima build --no-cache --progress plain -t supero-u1-pins:115febeada22 - < docs/features/supero-stack-upgrade-u0/evidence/freeze-v3/python-compatible.Dockerfile`. It passed the package installation and pip check. The author run then built the actual runtime Dockerfile through guarded Compose. The same frozen baseline service digests were verified locally after Docker Hub returned HTTP 429 on a repeated tag lookup.

Run from the issue worktree with `python3 scripts/u0_baseline.py prepare`, `python3 scripts/u0_baseline.py run TOKEN`, then `python3 scripts/u0_baseline.py cleanup TOKEN` after captures. Prepare stages allowlisted source with a synthetic JWT key and disabled SMS. Run invokes `python3 scripts/u0_negative.py` before starting services, then `python --version`, `python -m pip freeze`, `python -m pip check`, `python u0_probe.py`, `python -m pytest -v --tb=line app/tests/test_u0_safety.py` and `python -m pytest` from /app, the isolated backend workdir. The original U0 harness used `python -m pytest -v --tb=line` for its full suite.

The final author run `2fc8210a9556` passed **50 tests**, with 22 warnings and no skips. Earlier failed executions and the original 6 passed / 3 failed / 13 setup errors remain in `evidence/candidate-run.json`. Intermediate runs exposed fixture restoration, savepoint teardown and an incorrect exception-class assertion. One negative-only prepare stopped before services when a stub shadowed its input constant. The corrected guard passed all 58 cases. Raw final suite output, pip freeze, command exits and SHA-256 values accompany the run record.

For the two captures, run `docker --context colima exec -i RUNNER python - < docs/features/supero-stack-upgrade-u1/evidence/capture.py` and the same command with `capture_wire.py`. Start each with an empty guarded DB. Between captures the positive fixture suite performs its guarded create/drop lifecycle. The first collector returns both /api and the original fixture. The second returns paired wire responses. From the evidence directory, run `python3 compare.py baseline-openapi.json candidate-openapi.json` and the corresponding `responses` and `wire` pairs. `python3 -m doctest compare.py` verifies nested type and JSON-pointer handling. An isolated old-package FastAPI/WorkoutCreate probe supplied the malformed-JSON, non-object-body and decimal-ID expectations. An image-only `python -m pip list --format=json` confirmed the complete U0 package graph.

## Independent finding during focused tests

The first independent full run reproduced 47 passing tests and the saved schema and wire captures. A separate live endpoint check exposed a difference for invalid non-object bodies on PUT /api/exercise/all. The new framework returned dict_type where the deployed server returned type_error.dict. The handler now emits the original code, and three real endpoint tests cover strings, numbers and malformed lists. A package-only matrix exercised 350 combinations of synthetic bodies and individual fields through five representative model routes. The old and corrected outputs were byte-identical. To reproduce the supplemental check, run `docker --context colima run --rm -i --network none IMAGE python - < docs/features/supero-stack-upgrade-u1/evidence/model_matrix.py` on each sanitized image. It registers the actual validation handler on a small FastAPI app without importing app.main or opening a DB.

## Limits and rollback

The live PyPI recheck on December 6 confirmed that Firebase Admin 7.8.0 pins HTTPX 0.28.1 and HTTPX 0.29.0 remains the latest. U1 uses E-U0-HTTPX-001. U4/U9 retain the published-pair recheck and full-latest gate. The suite reports framework, UTC helper and FCM token deprecations. Real provider delivery, devices, Nginx, broker processing, production data, migrations and deployment belong to other phases and were not exercised. The real initial_data seed was not executed. Its pre-existing create_history argument mismatch is outside this test, which uses a synthetic population function to verify the standalone transaction. There is no applicable npm script in this backend.

Rollback restores the server sources and original dependency pins at the merged U0 revision together. The reference baseline Python image digest is `sha256:9392c19067a0fc7e64ba20f7f35edf14a9002ede2a2b23e121bdba49e3252601`. No database migration accompanies this change.

## Final branch check

Independent focused review reproduced the 50-test pass, all 104 package versions, the negative and positive G0 checks, raw captures and the corrected error envelope on the real route. The reviewer verified the refreshed evidence at `33ce73be` and confirmed resource cleanup. See `focused-tests-review.md`.

The final comparison against fetched origin/master passed the whitespace and ancestry checks. The server, test and harness bytes match the independently exercised `324fd16d` revision. The earlier fixes already addressed the identified transaction, validation and fixture defects. Additional refactoring would expand the reviewed changes without closing a finding. Issue #6’s registered worktree remains on its issue branch, and the primary checkout is on master.

The reviewed changes are available in [Draft PR #17](https://github.com/TaikoYamaguchi/sdb_trainer/pull/17) against master. The branch-specific evidence and existing PlaySpec owner guidance cover this phase. No reusable workflow instruction was added.
