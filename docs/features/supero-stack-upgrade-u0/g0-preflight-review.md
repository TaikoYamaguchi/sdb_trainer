# U0 independent G0 pre-execution review

Reviewer session: `/root/u0_spec_review`; author/editor: `/root`. Reviewed commit `1ecc8135aaf2db2dfb7e6bc4c7266ec0e46b1680`. Evaluated inputs remained read-only. Report writing only; no PlaySpec phase completed.

## Findings (severity order)

1. **BLOCKER — existing JWT signing credential is still used by baseline.** `scripts/u0_baseline.py:stage` copies tracked `app/core/security.py` unchanged. That module defines a literal SECRET_KEY and token functions use it; conftest/auth tests exercise those functions. Excluding SMS/key filenames does not make this value a confirmed synthetic credential. The requirement permits only test-only credentials. Smallest patch: stage a test-only synthetic JWT key (or explicit validated test branch) before auth imports, preserve normal runtime behavior, and assert test token paths use that exact synthetic key. Do not print, compare against or copy the original value into evidence.

2. **BLOCKER — runner executes tests before its actual resource inspection.** The run loop calls `resource_check` while runner is absent, then `compose run --rm ... runner python -m pytest`; after completion runner is gone. No inspection ever verifies the runner mount/network/ports before app import/collection. Smallest patch: start an inert runner with no app imports, inspect its exact identity/network/mount/ports, then exec the test commands in that validated container; check again before cleanup. Retain fail-closed behavior if runner cannot be identified.

3. **BLOCKER — required positive G0/credential evidence is not implemented.** `test_u0_safety.py` checks session targets and a send helper, but it has no import-time/fixture DDL instrumentation, no positive app-import file/provider audit, no SMS-send stub test or dependency override restoration assertion. App/fixture create_all already occur before tests, so later assertions cannot prove their target. Also crud_comment/history retain direct Firebase/credentials imports outside the new adapter, bypassing the spec no-credential-helper-import boundary. The stdlib harness only imports the adapter, not the full app. Smallest patch: install audit/DDL target hooks before conftest imports app, record/assert import+fixture create/drop targeting, remove unused credential initialization imports, validate zero credential/provider calls on real app import, exercise disabled SMS/Firebase paths and override cleanup. Keep provider execution NOT RUN.

## Supplemental negative evidence

Statically examined every child entry before execution: invalid conftest/config/session inputs reject in stdlib guard before third-party imports; fake bind uses no DB; valid Firebase adapter uses only test guard and disabled function. Therefore executing only the stdlib negative harness was safe. Ran `python3 scripts/u0_negative.py`: exit 0, 44 cases, passed=true, every recorded engine/connect/create/drop/app_main/credential_read/provider counter zero. This is limited rejection/adapter evidence, not a positive app-import/provider/DDL validation. Raw temporary capture was made at `/tmp/u0-negative-review-1ecc8135.json`; this location was outside the requested workspace and is not a durable repository artifact. No secret data is in that synthetic counter output.

## Verdict and limits

**changes_requested / BLOCKED for Docker prepare/run/cleanup.** Fix all three blockers and request independent current-byte re-review. Negative harness success does not override missing positive safety evidence or credential/resource inspection boundaries. No Docker endpoint/service/cleanup commands, app imports, pytest discovery, actual DB access, credential files, CSV contents or notebook execution were performed. Static reads included code structure only; credential literals were redacted from command output and are not reported here. Mandatory freeze and overall U0 completion remain unreviewed/pending. Distinct spawned reviewer session is recorded; no automatic provider-independence certification is claimed.

## Exact raw artifact hashes

| File | SHA256 |
|---|---|
| `.gitignore` | `18d0ad38f6dade32138d40ba6c8e11b63039ff5480440cd949562794ef29c692` |
| `backend/Dockerfile.u0-test` | `0e0d669b13a013f272e4bfb159b0baf79444571abada049a70200d667f52f207` |
| `backend/app/core/config.py` | `36553f3c1ac1a9cb3a4785516383615c35b90adf062f4edd82b32b733c90b568` |
| `backend/app/core/firebase.py` | `d7deedc7de88e03f403c544ba846189feaa333a6c84bf09c6aa8294ad13dc819` |
| `backend/app/db/crud_comment.py` | `7e669beb6e4bfdfd672db1b77bd40e4f0925e3e2bbcb007c2bbdff4d1ed85987` |
| `backend/app/db/crud_history.py` | `935afe69c3c1fc625090da0fa96a5bebc9a2e5fbfcf7fe91f61aa3c3293f2167` |
| `backend/app/db/session.py` | `0e756452f2cbccaf3d4bc24b392ec66cf7e31b150d46ef9774ec73f52c5b7f8d` |
| `backend/app/main.py` | `ecbdb3d4dc37fccb2ccce64193d5e536c5fb755779751d82a4a0d2c1cd5318df` |
| `backend/app/tests/test_u0_safety.py` | `8b0d53c56ca810b16910be16842382314fdf5c162770b3734bb5321ce92a7131` |
| `backend/conftest.py` | `9c45326f4b8c2424965c0944066a39cdbe9293f2a2bb7390a50602d25a94e2e5` |
| `backend/test_safety.py` | `5fafba535b228142e1a74a9b6e73fc6341ee85404941e0131cac4a55bf504e54` |
| `compose.u0-test.yml` | `c01250098e743ba5da6e174757268e1c0aace6161e854e92c7ee4c056f72dc4c` |
| `docs/features/supero-stack-upgrade-u0/plan-validation.yaml` | `7f017311fabac97d35fa5e15d6dfda5fa1e38a8bb7cbc6da554b095ef93adc6c` |
| `scripts/u0_baseline.py` | `ff0d7b4a92ac542a74976c73814e30173295475cec280299a49d9f7829c23462` |
| `scripts/u0_negative.py` | `adad3b3aace8453f08465e8e9394bfde203e42b0de3a6e0581e40b32c66c3e47` |
| `docs/features/supero-stack-upgrade-u0/spec.md` | `7ee5bec6540a843fac051c76273e4f8da8c0b6277cfe018822a9b243db1b2180` |
| `docs/features/supero-stack-upgrade-u0/plan.md` | `7550e2ca7ce66299bbe40fde955c6eeedaf5e9239bcf4f97b8953ed6534fc4d4` |
