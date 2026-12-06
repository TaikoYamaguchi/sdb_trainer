# U0 technical specification — incomplete draft

Issue #5; task `supero-stack-upgrade-u0`; workflow `mono-spec`.
Registry phase 1 means U0. Status: BLOCKED, not implementation approval.

Approved sources at `ee6e6869d031b11dfc5d9ef20dfc5cbb108e1020`:

- `../supero-stack-upgrade/supero-stack-upgrade_total_spec.md`, SHA-256 `cf0161534b986113d4732346f952f9b30c55b34a811bb4fd0cc79ff53d65ade9`.
- `../supero-stack-upgrade/supero-stack-upgrade_phase_plan.md`, SHA-256 `525e4c71e6214637b877c58b27d357727c1b839fcefb3a20538d16d073773273`.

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

Use a standalone test-only Compose definition, never merge production/dev service definitions into the test project. Generate a run identity, dedicated internal network, new PostgreSQL/Redis volumes, and test-only credentials; publish no DB/broker ports and mount no existing data, credential or Docker socket paths. No daemon connection is authorized until the local endpoint is identified as a permitted local disposable runtime; never use a NAS socket.

A dependency-free bootstrap must execute before pytest imports/collection, config or session initialization. Parse and validate the explicit test DSN, exact generated service-host allowlist and run-specific `supero_upgrade_test_` database name. Reject missing/malformed values, localhost, external hosts, unexpected credentials/query overrides, or a different run identity. Do not derive test DSNs by suffixing an existing URL. Set DATABASE_URL only from that verified target, before application imports. Engine creation must also reject any mismatched target in test context.

Use that single validated target for import-time create_all, app engine, get_db, middleware SessionLocal and fixture create/drop. Assert their actual bind targets independently, including a request through the middleware with the dependency override active. Bind transactional test sessions to the fixture connection. Restore overrides and close sessions/connections on success and exception. Do not broaden into U1 schema/API upgrades.

Before any app import/collection or live DB operation, execute isolated negative cases with SQLAlchemy/DB operations intercepted and counters for engine/connect/create/drop. Each unsafe DSN must exit nonzero with all counters zero and no app.main import. This is a future executable test obligation; static inspection is not zero-call negative evidence.

A fresh project owns its explicitly recorded resources. Existing or unidentified resources must be preserved and block execution. Revalidate exact run/project/resource ownership before teardown; never perform broad prune or cleanup. Failure leaves unknown targets untouched. Rollback is a U0 commit revert plus confirmed cleanup of this execution's disposable resources only.

## Baseline, freeze and auxiliary obligations

After independent G0 negative review, run backend pytest in the isolated baseline runtime and preserve exit codes and every pre-existing failure classification; keep existing assertions/tests. Classify the root response mismatch and legacy frontend path separately. Flutter tests are NOT RUN because no project suite was established; a missing suite is not PASS.

Recheck official registries at implementation time and record fetch timestamps/raw responses. Existing snapshot candidates are historical evidence, not current pins. Freeze all 79 app/server direct declarations plus resolved transitives, Flutter/Dart exact SDK hashes, Python patch, native toolchain/plugin support matrix, image tags/digests/CPU (including ELK's required latest 8.19.x bridge), licenses/advisories. Any unresolved field blocks U0. Registry metadata alone cannot prove supported resolution. No candidate was newly verified by this investigation.

Auxiliary results remain separate from the 79 declarations. `parse_history.py` performs top-level I/O and must not be imported for discovery. Its static path drops comment, parses exercises JSON (JSONDecodeError becomes []), explodes exercises, removes exercise date, explodes sets and writes CSV. Non-string/null input handling and the output schema for malformed/empty exercises need synthetic characterization. Extract an explicit input/output callable behind a main guard, retain normal conversion semantics, and test generated synthetic rows only: multiple exercises/sets, invalid JSON, empty lists, missing/null fields, deterministic output columns and row counts. Do not open existing CSVs or execute the notebook.

There is no repository evidence identifying the current auxiliary owner, active usage, Python environment, pandas pin, or notebook runner. Notebook metadata alone cannot fill these gaps. Before an exact pandas/transitive/license freeze or notebook tooling inclusion, obtain the owner's active execution contract, or evidence of non-use plus explicit user exclusion approval. Do not invent an owner, treat a newly created environment as the existing environment, or silently exclude the path.

## Blockers and acceptance

The approved auxiliary contract explicitly blocks U0 while execution environment/tools are unknown. The missing facts above require owner input. Continue this draft only after that input; independently validate the exact revised bytes before any gate advancement. No G0/G1 or technical-spec approval is claimed here. Implementation, test execution, candidate freeze and PR remain pending. Separate reviewer must report severity-ordered findings, evidence, score/deductions if applicable, unresolved blockers, verdict and verification limits against this exact revision.
