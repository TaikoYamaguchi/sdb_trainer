# U0 technical specification

Issue #5; task `supero-stack-upgrade-u0`; workflow `mono-spec`.
Registry phase 1 means U0. Status: proposed U0 implementation contract; independent validation required.

Approved execution source: `5974e0cdfee5eef5cd5549c5333841001a7cfb95`, preserved additively on this branch. Required base ancestry: `ee6e6869d031b11dfc5d9ef20dfc5cbb108e1020`. Read dependency-amendment.md and dependency-amendment-review.md with these sources:

- `../supero-stack-upgrade/supero-stack-upgrade_total_spec.md`, SHA-256 `02e74eaa3e5c71c3ab0a87141aafc1c55b1c6dcbf375f1edab4141de2f35805d`.
- `../supero-stack-upgrade/supero-stack-upgrade_phase_plan.md`, SHA-256 `917fe91db024b7f8e4c4766846b0ecfde21fe380b056c8e7c6cd0fad0172c014`.

The current request authorizes U0 implementation and supersedes those documents' original planning-only restriction. Production access, real CSV/notebook execution, deployment and merge remain prohibited.

## User result and verified current paths

U0 must produce a reproducible, isolated baseline that distinguishes existing defects from upgrade regressions. It must also freeze exact supported candidates without changing the full stack in this stage.

Static inspection only: `backend/conftest.py` imports config, session and `app.main` before any fixture executes. Config reads `DATABASE_URL`; session creates its engine from that value; main imports that engine and runs `metadata.create_all`. Only later does the autouse fixture append `_test`, create another database and drop it at teardown. The dependency override affects `get_db`, while the middleware still creates `SessionLocal`. Therefore the current fixture cannot establish G0 safety. No import, collection, connection or destructive test was attempted.

The per-test fixture opens a connection transaction but binds its sessionmaker to the engine rather than that connection; its rollback isolation is not established. Middleware closes its session only after a successful call. These are observed code paths, not runtime test results.

## Structured and code evidence

| Artifact / key | Literal evidence | Treatment |
|---|---|---|
| `scripts/package-lock.json` / `packages` | `{}`; lockfileVersion `2` | No npm packages inferred; no tracked package.json found |
| `backend/Dockerfile` / FROM | `python:3.11` | Baseline container declaration, not exact patch/digest |
| `backend/pyproject.toml` | Only tool.black line-length `80` | Does not manage auxiliary dependencies |
| `backend/.venv/lib/python3.8` tracked paths | Python 3.8 site-packages | Preserve; do not run as baseline runtime |
| `supero_data_hub/dataparse.ipynb` / metadata.language_info.version | `3.9.6` | Historical notebook metadata only; not proof of current environment |
| same / metadata.kernelspec | name `python3`, display_name `Python 3` | Runner and installed tool versions unknown |
| `parse_history.py` and notebook code cell 0 | pandas, json, pandas.json_normalize imports; read_csv('history.csv'); to_csv('expanded_file3.csv', index=False, encoding='utf-8-sig') | Static code extraction only; no data/output inspection or execution |
| `backend/app/tests/test_main.py` / message | `Hello World` expected | Compare with main's `hello from Backend`; predicted baseline failure, NOT RUN |
| `scripts/test.sh` | backend pytest, frontend test | Legacy frontend command; no frontend service established; NOT RUN |

## Proposed G0 implementation, not yet implemented

Use a standalone test-only Compose definition, never merge production/dev service definitions into the test project. Generate a run identity, dedicated internal network, new PostgreSQL/Redis volumes, and test-only credentials; publish no DB/broker ports and mount no existing data, credential or Docker socket paths. Use only explicitly selected context colima after verifying its host-local Unix socket and Engine identity; never use a NAS socket. Endpoint existence alone does not prove G0. An allowlisted docker command wrapper must reject a nonlocal endpoint before resource operations.

A dependency-free bootstrap must execute before pytest imports/collection, config or session initialization. Parse and validate the explicit test DSN, exact generated service-host allowlist and run-specific `supero_upgrade_test_` database name. Reject missing/malformed values, localhost, external hosts, unexpected credentials/query overrides, or a different run identity. Do not derive test DSNs by suffixing an existing URL. Set DATABASE_URL only from that verified target, before application imports. Engine creation must also reject any mismatched target in test context.

Use that single validated target for import-time create_all, app engine, get_db, middleware SessionLocal and fixture create/drop. Assert their actual bind targets independently, including a request through the middleware with the dependency override active. Bind transactional test sessions to the fixture connection. Restore overrides and close sessions/connections on success and exception. Do not broaden into U1 schema/API upgrades.

Before any app import/collection or live DB operation, execute isolated negative cases with SQLAlchemy/DB operations intercepted and counters for engine/connect/create/drop. Each unsafe DSN must exit nonzero with all counters zero and no app.main import. This is a future executable test obligation; static inspection is not zero-call negative evidence.

A fresh project owns its explicitly recorded resources. Existing or unidentified resources must be preserved and block execution. Revalidate exact run/project/resource ownership before teardown; never perform broad prune or cleanup. Failure leaves unknown targets untouched. Rollback is a U0 commit revert plus confirmed cleanup of this execution's disposable resources only.

## Baseline, freeze and auxiliary obligations

After independent G0 negative review, run backend pytest in the isolated baseline runtime and preserve exit codes and every pre-existing failure classification; keep existing assertions/tests. Classify the root response mismatch and legacy frontend path separately. Flutter tests are NOT RUN because no project suite was established; a missing suite is not PASS.

Recheck official registries at implementation time and record fetch timestamps/raw responses. Existing snapshot candidates are historical evidence, not current pins. Freeze all 79 app/server direct declarations plus resolved transitives, Flutter/Dart exact SDK hashes, Python patch, native toolchain/plugin support matrix, image tags/digests/CPU (including ELK's required latest 8.19.x bridge), licenses/advisories. Any unresolved field blocks U0. Registry metadata alone cannot prove supported resolution. No candidate was newly verified by this investigation.

Auxiliary results remain separate from the 79 declarations. `parse_history.py` performs top-level I/O and must not be imported for discovery. Its static path drops comment, parses exercises JSON (JSONDecodeError becomes []), explodes exercises, removes exercise date, explodes sets and writes CSV. Non-string/null input handling and the output schema for malformed/empty exercises need synthetic characterization. Do not change or execute the auxiliary parser in U0 while its execution facts remain unknown. U9 must arrange an explicit input/output callable and synthetic characterization after the owner/environment contract is established: multiple exercises/sets, invalid JSON, empty lists, missing/null fields, deterministic output columns and row counts. Do not open existing CSVs or execute the notebook.

There is no repository evidence identifying the current auxiliary owner, active usage, Python environment, pandas pin, or notebook runner. Notebook metadata alone cannot fill these gaps. Before an exact pandas/transitive/license freeze or notebook tooling inclusion, obtain the owner's active execution contract, or evidence of non-use plus explicit user exclusion approval. Do not invent an owner, treat a newly created environment as the existing environment, or silently exclude the path.

Additional verified bypass: `app.main` → comment router → `crud_comment.py:19–20` reads `./app/core/serviceAccountKey.json` via Certificate and initializes Firebase at import. No credential file was opened during this investigation. Internal network isolation does not prevent filesystem credential reads. Backend pytest also discovers `app/api/api_v1/routers/tests/test_auth.py` and `test_users.py`; preserve and classify every result, including collection failures.

## Concrete implementation boundaries

- Add `backend/test_safety.py` using only the standard library. `SUPERO_TEST_RUN_ID` must be a lowercase hexadecimal run token (12 characters). Derive exact host `supero-test-db-<token>`, project `supero_u0_<token>`, database `supero_upgrade_test_<token>`. Only a PostgreSQL DSN with that host/database, port 5432, synthetic user/password, no query/fragment or alternate authority is accepted. Missing token in pytest is an error, never fallback to DATABASE_URL. Test config checks execute before engine construction; conftest checks execute before any third-party/app imports.
- Add `app/core/firebase.py` as the explicit Firebase initialization/send boundary. In validated test mode, do not import credential initialization helpers or call Certificate, ApplicationDefault, initialize_app, get_app, token lookup or any provider; sending raises a clear test-disabled error. In normal runtime preserve the existing Certificate initialization and messaging behavior. Route both crud_comment and crud_history sends through this boundary, retaining message construction and production semantics. No synthetic credentials file, default credential fallback or production file access. Import-time test-mode validation must happen before this boundary selects its branch.
- The test Dockerfile uses an explicit allowlist of source files generated by the host runner, excluding `.venv`, `.env*`, all serviceAccountKey/key/certificate/credential/signing files and all existing data. Do not use COPY . . or pass the full backend context to the builder. The staged source may contain credential literals already in code; do not execute external provider paths, expose their values in evidence, or treat those literals as sandbox credentials. File inclusion is checked by names/content classification without reading known secret files. Exclude core/sms.py from context and install a test-only stub for its exported callables that raises test-disabled errors; no SMS provider module or credentials are loaded. This source-staging boundary is explicit test infrastructure and recorded in baseline limitations.
- Negative tests install sentinel credential/provider modules and filesystem read hooks and import the validated test Firebase boundary to prove zero credential reads, zero initialization/default-credential/token/provider calls. Positive disposable app import repeats zero credential-read/provider checks. Attempting Firebase or SMS sends must fail closed without provider calls. Actual Firebase/SMS behavior remains NOT RUN and cannot count toward G4.
- Add standalone `compose.u0-test.yml` with DB, Redis and backend test runner, internal network, no published ports, no host mounts, no external resources or production overlays. A test-specific Dockerfile copies only backend source/tests (excluding tracked .venv) and installs existing baseline requirements in Python 3.11. Test values are synthetic. Image resolution/digests and pip versions must be recorded before baseline evidence is called reproducible.
- Add a host runner under `scripts/` to generate the token, verify selected context, preflight that project-specific names do not exist, render/inspect Compose config, then build images without app execution. Run stdlib G0 negative harness before creating/running services or collecting pytest. Require independent review of the exact safety implementation before execution. Only start disposable services after the negative evidence passes.
- Cleanup inspects project labels and exact expected resource names, mounted volume names, internal network, and absence of published ports. Preserve everything and fail on missing/mismatched identity. No broad prune, removal of existing resources, force reset or production compose commands. An interrupted run is reported with token/resource names and explicit cleanup instructions; cleanup must revalidate ownership. Do not claim that labels prove ownership of pre-existing resources: preflight nonexistence is required.
- Replace `_test` DSN derivation/create_database/drop_database with the single pre-created disposable database. Autouse metadata create/drop uses the app engine only after validating actual engine URL. This changes fixture schema lifecycle, not application schema. Import-time create_all is retained on that same validated target. Per-test sessions bind to the open connection using SQLAlchemy 2 savepoint transaction joining. Clear dependency overrides after each test. Middleware session closes in finally. No test assertion changes, deletions or skips.
- Positive G0 integration checks actual engine URL, SessionLocal bind, get_db bind, fixture bind and request.state.db bind while dependency override is active; prove import-time/fixture DDL targeting and cleanup. Cover success and exception cleanup. These new safety tests are reported separately from existing baseline tests.
- Negative harness runs in fresh subprocesses and uses import hooks/counters for app.main import, engine creation/connect and schema/database create/drop. Invalid/missing DSN/token, external/localhost host, production/mismatched database, query/fragment, port and divergent session target must terminate before those effects. Assert zero counters; run before pytest discovery. Pure validation tests alone are insufficient. Positive integration runs only on the disposable internal network.

## Acceptance and handoff

Technical-spec and plan approval require independent review against the current execution source and repository evidence. G0 requires zero-effect negative evidence and independently reviewed positive target/resource/cleanup evidence. Preserve raw command outputs, exact commands/exit codes and artifact SHA256 with reviewed commit and reviewer session ref. Required freeze gaps remain blockers to U0 completion even if safety code passes. Registry candidates that conflict with the approved document are reported explicitly, never silently substituted. Do not claim whole G1/G2/G3/G7 success from U0 results.

The auxiliary owner/use/current environment remain UNKNOWN; targeted static search of tracked backend/app, flutter/lib, scripts and Compose/Docker entry paths found no coupling to parse_history/dataparse/pandas. This is static evidence only, not proof of no external operational use. Auxiliary execution and completion remain BLOCKED; U9 owns obtaining the owner, invocation, actual Python/pandas/notebook versions, exact/transitive/license freeze and synthetic regression, or evidence of non-use plus explicit exclusion approval. This obligation does not block unrelated app/server U0 work.

Rollback: revert baseline code commit; remove only newly created, positively identified test resources. Preserve tracked .venv and unknown resources. No production credentials, DB, real CSV/notebook execution, deployment or merge. Draft PR requires completed in-scope implementation/tests and independent gates; otherwise report needs_human with concrete evidence and resolution conditions.
