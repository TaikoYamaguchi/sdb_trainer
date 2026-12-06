# U0 independent G0 pre-execution re-review

Reviewer session: `/root/u0_spec_review`; author/editor: `/root`. Reviewed commit `b48b2132ec3d340107d6a40093ba484a5f85fb17`. Evaluated inputs remained read-only; only this report was written. No PlaySpec phase completed.

## Findings (severity order)

No unresolved pre-execution safety findings remain in the reviewed current bytes.

1. Prior JWT-key blocker resolved: `stage()` replaces exactly one module-level SECRET_KEY assignment before copying security source into the build context. A changed assignment count fails closed. The positive probe requires the explicit synthetic key; original value is not printed or used to sign test tokens. SMS source and known credential/data filenames remain excluded.
2. Prior runner-inspection blocker resolved: runner now starts detached with inert `sleep infinity`; `resource_check(require_runner=True)` validates its actual network, mounts, ports and project identity before any `docker exec` test/probe command. Each subsequent exec repeats that check. Cleanup still requires complete recognized resources and never prunes unknown resources.
3. Prior positive-evidence implementation blocker resolved: `u0_probe.py` installs provider sentinels/file auditing and wraps MetaData create/drop before importing app.main, verifies import create_all and the real fixture create/drop sequence against assert_test_engine, exercises fixture override restoration, checks synthetic JWT selection and all three disabled Firebase/SMS send callables. Unused direct Firebase credential imports were removed from CRUD files. This is executable proof infrastructure, not a claim it has already passed in a container.

## Evidence and checks

Read current safety implementation against the user G0/synthetic-credential/resource requirements and the approved spec/plan. Checked stdlib guard ordering, exact DSN comparison, DBAPI do_connect validation, shared engine/fixture bind checks, middleware exception cleanup, guarded Firebase adapter, staged context filtering, standalone internal Compose, endpoint selection, absence preflight, actual resource inspections, cleanup scope, negative harness and positive probe/tests. Normal production provider semantics were checked statically only and remain unexecuted.

Reran only `python3 scripts/u0_negative.py` after confirming its invalid-input entry paths reject before third-party/app imports and its positive adapter/fake-bind cases cannot reach DB or provider credentials. Exit 0; passed=true; 44 cases; all engine/connect/create/drop/app_main/credential_read/provider counters zero. Captured stdout in memory (no scratch file); raw stdout SHA256 `deb35ecaf4efa471abffb6b7204b633a6a2bf2650765e1aa7a4dd185facad7b3`. Rejection cases and helper-adapter tests are supplemental negative evidence. They do not prove the yet-unrun positive disposable probe or test suite.

## Verdict and verification limits

**APPROVED for guarded pre-execution prepare/run only at these source bytes.** No remaining pre-execution code blocker found. The reviewed runner must still enforce its runtime endpoint/config/resource gates; any mismatch preserves resources and blocks execution. Cleanup is permitted only when the runner's full identity checks pass for resources it created. This verdict is not a completed G0/U0 gate, freeze approval or production/provider validation.

NOT RUN by reviewer: Docker endpoint/service/build/run/cleanup operations, app import, pytest collection, DB access, positive import probe, positive safety suite, backend baseline, candidate dependency resolution, SDK/native/image freeze, real Firebase/SMS, credential files, CSV contents or notebook execution. Mandatory freeze and later independent execution/final reviews remain pending. Distinct spawned reviewer session is recorded without claiming automatically certified provider independence. Prior findings/review remain preserved in git history; current approval binds only the hashes below.

## Exact raw input hashes

| File | SHA256 |
|---|---|
| `.gitignore` | `18d0ad38f6dade32138d40ba6c8e11b63039ff5480440cd949562794ef29c692` |
| `backend/Dockerfile.u0-test` | `3a1c011d82b0ce2e5636b51a59253d9c0f159b6ddfa2233762ea0d197463cda8` |
| `backend/app/core/config.py` | `36553f3c1ac1a9cb3a4785516383615c35b90adf062f4edd82b32b733c90b568` |
| `backend/app/core/firebase.py` | `d7deedc7de88e03f403c544ba846189feaa333a6c84bf09c6aa8294ad13dc819` |
| `backend/app/db/crud_comment.py` | `5ffc7006bec12ec2cac8bf1843b40c8a950b9b4b630d38e21f035621aeb2010e` |
| `backend/app/db/crud_history.py` | `84077b5e8781b48677e92618f1a5822692d845efaeaed7280eefd7b6837555b8` |
| `backend/app/db/session.py` | `0e756452f2cbccaf3d4bc24b392ec66cf7e31b150d46ef9774ec73f52c5b7f8d` |
| `backend/app/main.py` | `ecbdb3d4dc37fccb2ccce64193d5e536c5fb755779751d82a4a0d2c1cd5318df` |
| `backend/app/tests/test_u0_safety.py` | `8b0d53c56ca810b16910be16842382314fdf5c162770b3734bb5321ce92a7131` |
| `backend/conftest.py` | `9c45326f4b8c2424965c0944066a39cdbe9293f2a2bb7390a50602d25a94e2e5` |
| `backend/test_safety.py` | `5fafba535b228142e1a74a9b6e73fc6341ee85404941e0131cac4a55bf504e54` |
| `backend/u0_probe.py` | `c9efc7a554233343d999347b48b6d5ecc8fd419a886d697124bc893c2403a430` |
| `compose.u0-test.yml` | `c01250098e743ba5da6e174757268e1c0aace6161e854e92c7ee4c056f72dc4c` |
| `scripts/u0_baseline.py` | `59dbbcadeb8190012fc29451acb263af1baa910ee346f55041b7300075e61160` |
| `scripts/u0_negative.py` | `adad3b3aace8453f08465e8e9394bfde203e42b0de3a6e0581e40b32c66c3e47` |
| `backend/requirements.txt` | `ec25bd7dbb280c3e1a4b811a6341176b62ecba638e5a69f5ca143aa24339289f` |
| `backend/app/core/security.py` | `b1410cfeef29b049dd60bfd4ab4979492f87623b3bd1b71e34fe0fbc32addf96` |
| `docs/features/supero-stack-upgrade-u0/spec.md` | `7ee5bec6540a843fac051c76273e4f8da8c0b6277cfe018822a9b243db1b2180` |
| `docs/features/supero-stack-upgrade-u0/plan.md` | `7550e2ca7ce66299bbe40fde955c6eeedaf5e9239bcf4f97b8953ed6534fc4d4` |
