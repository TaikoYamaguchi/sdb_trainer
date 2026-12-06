# Supero U0 bootstrap repair: independent pre-runtime review

Reviewer session: `/root/playspec_independent_review`; author/editor: `/root`. Reviewer did not edit evaluated artifacts.

Target patch commit: `f48368e3b2240518f26ccc583e5c7d75b9c8b539`. Observed current HEAD: `9b90d92ed50d6793230faf76c13ba06418fb18fa`; backend, guarded runner, negative harness and Compose have no differences from the target patch commit. Later documentation/scratch solver work is outside this safety review.

## Findings and verdict

No unresolved pre-runtime code or safety findings found. **APPROVED for a fresh, guarded disposable prepare/run attempt only at the reviewed source bytes.** This is not positive G0, repaired-baseline success, U0 completion, freeze approval, production qualification, PR approval or authorization to bypass the runner gates. Runtime endpoint/config/resource checks remain mandatory and actual execution requires separate independent verification.

1. Exact binary comparison against the patch parent proves precisely six replacements of `Column(JSON, index=True,` with `Column(JSON,`. All other model bytes, including CRLF line endings, are preserved. Fields are User.body_stats, Workout.routinedatas, History.exercises, Exercises.exercises, Famous.routinedata and Notification.content. Types/nullability/defaults/keys/scalar indexes are untouched. No migration execution, existing DB index drop, JSONB conversion, test weakening or stage-time metadata suppression was added. The repair matches the amended spec's bounded scope and addresses the PostgreSQL plain-JSON default-btree DDL failure documented in the prior runtime review. Successful fresh DDL remains unverified until runtime.
2. Confirmed amended spec SHA256 `8e8db8ad7c8943e56754e60923ca3d067752bd0dc7da4f3c28ecdb2aaffe7f28` and plan SHA256 `cf83726b90ae33958d7cd56eb9ac529b91a3cae52b5537fbd2f7f2c8a9e7b373` match current raw bytes. Previous scores were not used as code-approval evidence.
3. Read the guarded runner, stdlib negative harness, DSN/engine guards, early conftest/config/session ordering and Firebase test boundary. The prior runtime review's source-hash table has 79 distinct current source matches, including runner, negative harness, Compose and guard/probe infrastructure. The model differs exactly as authorized. Two other files, crud_comment.py and crud_history.py, differ in raw hashes from the old review solely because LF became CRLF; independent normalized-byte comparison proves no content/behavior change. They are not claimed byte-identical to that old report. No new safety weakening was found. Prior guarded-execution constraints remain applicable to this bounded attempt, with current hashes recorded here.

## Independent verification

Executed only `python3 scripts/u0_negative.py` with `PYTHONDONTWRITEBYTECODE=1` after reviewing its import sentinels and rejection paths. Exit 0; passed=true; 44 cases. Every reported engine/connect/create/drop/app_main/credential_read/provider counter is zero. Raw stdout SHA256: `deb35ecaf4efa471abffb6b7204b633a6a2bf2650765e1aa7a4dd185facad7b3`. Output was captured in memory. The harness rejects invalid targets before third-party/app initialization; its valid Firebase/fake-bind adapter cases do not execute a real DB or provider. This evidence does not establish positive runtime safety.

## Current raw SHA256

| Artifact | SHA256 |
|---|---|
| backend/app/db/models.py | 4637f84b59482215ff997dd1c7557bb83d429f43ade46d3c219abd29330de99d |
| scripts/u0_baseline.py | 59dbbcadeb8190012fc29451acb263af1baa910ee346f55041b7300075e61160 |
| scripts/u0_negative.py | adad3b3aace8453f08465e8e9394bfde203e42b0de3a6e0581e40b32c66c3e47 |
| backend/test_safety.py | 5799cfaa41619f63fb9c3ae8890d27c7e3bedfe22970da8482f3f1189862f42e |
| compose.u0-test.yml | c01250098e743ba5da6e174757268e1c0aace6161e854e92c7ee4c056f72dc4c |

## Verification limits and remaining gates

Did not execute Docker/Colima operations, prepare/run/cleanup, pytest collection, app initialization, metadata DDL, real DB access, provider calls, SDK/package resolution or notebook code. Did not read credential files or real CSV contents. Prior runtime-review evidence was examined as historical evidence; its old failing baseline is preserved and is not relabeled a pass. Fresh actual resource inspection, positive import/probe/safety tests, unchanged full pytest and guarded cleanup remain to execute and independently verify. Existing model JSON/Alembic JSONB drift remains U1/U6 scope. Mandatory freeze and later final/PR gates remain pending. Engine/provider independence is not cryptographically authenticated by this session reference.

Only this requested `/tmp` report was written; repository artifacts and task/PR state were not modified by the reviewer.
