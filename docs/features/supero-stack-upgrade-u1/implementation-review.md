# Independent U1 implementation review

Issue #6, PlaySpec task `supero-stack-upgrade-u1`, implementation phase. Reviewer session `/root/u1_implementation_review` reviewed the edits by `/root`. The reviewer used read-only Git and PlaySpec queries and wrote this report. Both revisions have the same reviewed U1 spec and plan, with SHA-256 `6e8b2f3c50613731e1951b60fcb7381a03439a818d0e4b0bfa4da0748255b9f0` and `cdcc007488120ed3220345790331a206b8dc29b897b5192efe8a87a95a4c5aee` respectively.

## Findings in severity order

The first review requested changes at `3a2c8538b0c1ab19652e38a3243bddf6af2ac6dc`. All three findings were resolved in the implementation and test source at `f0167b9e9e6c3463d016ceafabcdd2c8726b92c6`.

1. **High — integer route parameters.** Direct integer path and query declarations bypassed the model-field compatibility parser. A decimal-form identifier could reach workout deletion after the old parser would have returned 422. The revised routers apply the same integer parser to their typed parameters. The unchanged old-runtime probe recorded a 422 for the decimal identifier. The new real workout test submits the invalid delete and checks the exact path error and surviving row through a fresh session, then exercises valid deletion. Relevant files include `backend/app/api/api_v1/routers/workout.py`, `history.py`, `backend/app/db/schemas.py` and `backend/app/tests/test_u1_transactions.py`.
2. **Medium — validation error payloads.** The initial handler lost the JSON decoder's context and mapped the wrong Pydantic error name for a non-object input. The revised handler preserves the decoder reason, position and fixed empty input placeholder. Model validation now distinguishes the previous ORM and dictionary input behavior. The old-runtime probe records missing user_email and id errors on non-object workout submissions. The candidate regression checks those ordered errors against four non-object inputs and checks the exact malformed-JSON payload.
3. **Medium — non-request transaction ownership.** The first revision lacked the planned standalone caller check. The new test invokes `initial_data.init` with synthetic population code performing a real workout CRUD write and checks commit and rollback through a separate session. The legacy seed has an existing argument mismatch between its two-argument history calls and the callee's required IP. This review did not run the seed or qualify its dataset.

## Duplicate email and scope

The merged server used a nonexistent status constant on JSON registration with a duplicate email and a different nickname. The baseline capture records HTTP 500. B1 explicitly prescribes 403 with the existing Korean message for that exact case, and plan step 7 repeats it. The corrected constant implements the selected draft-branch behavior. Record the actual 500→403 change alongside the two form changes in the PR. The specified draft behavior needs no further owner decision during implementation. Merge remains subject to specific owner authorization.

## Evidence and limits

The reviewer compared the raw SHA-256 entries with Git blobs at each target. The first 32-file manifest has digest `c773c4d95e50663048d95ce245db16204ee25d4e4953a1869ba4a6dddaa01a37`. The revised 39-file manifest has digest `5f29682fd5269d93181f3f40c7ae65c4bd382cfd474b062e38e96a78800d5cf2`. The old-runtime input probe and six-result capture have digests `774bfe87abd1170b600b58d772965a04cee8b8a40fe081c3f6fa98c951165316` and `6241eeb7c2bed73670f3b16a13b649a5e66482803689a66e5bcb036a3ed21372`. The stored baseline wire capture has digest `fbde16ec0d09d3395c259e774923ba05220f1f43b65b6b3b148ff128c667781b`.

Static checks covered the runtime pins, PostgreSQL URL and final DBAPI arguments, single request session ownership, rollback and close paths, nested cleanup error propagation, deferred notification payloads, old-format bcrypt verification and signup, current and retired account routes, generated OpenAPI handling, and both keyset consumers. The pagination queries retain descending ID order and cursor direction and extract the ORM entity from each result row. Test source includes separate session/connection checks, staged cleanup failures, multipart data and rollback after response-model failure.

**Verdict — approved for the reviewed implementation source, zero unresolved static blockers.** The reviewer did not run app imports, database commands, pytest, the clean build or provider calls. Runtime gate results, final comparison evidence and the actual draft PR require their own independent reviews. This review grants no release or merge approval.

## Review of 0b84ac3c

The same independent reviewer checked commit `0b84ac3c99f898c9654f51a1e22536d3fb84bcff`. All 37 files in the supplied implementation and test manifest match the Git blobs at that commit. The manifest SHA-256 is `e7b4a20608a06de65bd80a81e040ecf116ccac60b5456ddc7f79e0e85518ffee`. The paired collector SHA-256 is `a6a39bf15e6ba7a1cbbf2a30a14a451d513571e2659e77478608aa3f40696c7f`. Comparing Python syntax trees confirmed that the collector, schema module, request middleware and session module retained their behavior through formatting edits.

**Medium — HTTP evidence comparison requires revision.** The new `evidence/compare.py` walks dictionaries, then uses Python equality for a whole list. A JSON array containing a boolean can compare equal to one containing an integer, including inside dictionaries nested in an array. This loses the type check that U1 requires inside nested workout payloads and pagination results. Recurse through lists in order, compare shared elements with their own type checks, account for added or removed items, and repeat both raw comparisons on the fixed tool.

The password adapter checks the complete UTF-8 byte sequence for Passlib's size and NUL restrictions before passing bcrypt the first 72 bytes. Both hash generation and verification use it. Test source exercises old-runtime hash verification through form login, rejection of an incorrect prefix, a multibyte code point spanning the truncation point, and both full-input checks. The standalone G0 negative harness now passes each forbidden DBAPI argument set to the actual guard with a counted connection substitute. Fixture teardown closes its session before rolling back the outer transaction, and request sessions retain their own savepoints. The image preparation code checks the exact U0 PostgreSQL and Redis reference digests and ARM64 platform, pulls by digest on a local miss, checks the Python base line against the fixed digest, and requests a no-cache build. No further static implementation finding emerged in these paths.

**Verdict for 0b84ac3c — changes requested for the verification script.** One unresolved evidence blocker. The reviewed application edits have no outstanding static finding. This review checked source, manifests and fixture definitions. It did not execute a build, call providers, access a database or run pytest. It makes no claim about the final candidate captures or PR.

## Review of d17b09d4

Reviewer `/root/u1_implementation_review` checked `d17b09d4d646c49d8f34f473b37c024807e99791` against the previous target. All 37 manifest entries match this commit's Git blobs. The manifest SHA-256 is `251f230751f5d1df8c141e9dc0b0a1e4dda388ab2c2f72cdc5729d8934574671`, comparator SHA-256 is `111e1899a455f2e7e61d934fce995fa7c694ffd882c0486462240398e32439a3`, and collector SHA-256 is `a6a39bf15e6ba7a1cbbf2a30a14a451d513571e2659e77478608aa3f40696c7f`.

The medium-severity evidence finding is resolved in the comparator source. It now descends into each shared array index, checks types at each scalar, reports removals in descending index order, and enumerates appended values. Embedded examples cover a boolean changing to an integer inside an object in an array, an integer changing to a float within a nested list, an escaped JSON Pointer key, and both array length directions.

The previous candidate log at `.u0-runtime/bc731856f998/baseline.log` shows that pytest received the Passlib exception factory `NullPasswordError` as the expected exception type. The revised test expects `PasswordValueError` and checks the NUL-specific diagnostic. It retains the separate oversized-password check. No product source changed between these two targets.

**Verdict for d17b09d4 — approved for the reviewed source, zero unresolved static blockers.** This review inspected the changed source, prior failure log and file hashes. Running the complete candidate suite and regenerating both raw diffs with the corrected tool remain part of independent runtime verification.

## Review of 324fd16d

Reviewer `/root/u1_implementation_review` checked the additional validation-error fix at `324fd16d0ae7a1262d43bdc6a62ee662b4491158`. All 37 implementation-manifest entries match the Git blobs at this target. Manifest SHA-256 is `89c50d498b9526e59d284c77d2de7dd50bcd8c11c01ef49718d34f7921dbb709`. The capture and comparison scripts retain the hashes recorded at d17b09d4.

The focused review identified a legacy 422 error-code difference when an ordinary request model received a non-object body. The actual exercise router uses `ExercisesAll` for PUT /api/exercise/all. Its model validator raises `dict_type` when conversion fails. The exception handler derives the category `dict`, and the added mapping now emits `type_error.dict` with the v1 message. The parameterized HTTP test checks status, the single body location, message and type for a string, an integer and an invalid list. The earlier tests continue to cover the separate ORM-backed workout input behavior.

**Verdict for 324fd16d — approved for the reviewed source, zero unresolved static blockers.** This assessment covers the one-line handler change and the three HTTP test cases. Separate runtime verification must use the current source and evidence. This reviewer did not run the suite or qualify the draft PR.
