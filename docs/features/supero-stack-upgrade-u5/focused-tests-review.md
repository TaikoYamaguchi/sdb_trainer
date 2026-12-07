# U5 independent focused tests

**PASS.** All required isolated checks examined here passed. The fresh run completed 50 backend tests, six positive G0 tests, 58 negative G0 checks and six transport-target checks. A prefork worker directly acknowledged all three test envelopes. No blocker or additional test change was identified.

Reviewer session `/root/u5_spec_validation` reviewed issue #10 and the current `focused_tests` prompt at `c168568fffd7f72a091f9a2e75bf865ebc52bae7`. The product commit is `7968b187460fa6959ec9eeae9076c24b490dd952`. The fresh fixture staged revision `bc0c9d5644f2da234dc81cb35d391d7420890f1e`. The only subsequent change at the review target adds the focused-test paragraph in result.md. All 12 product hashes and the per-scenario driver hashes in the five final candidate receipts checked against the target bytes.

| Reviewed input | SHA-256 |
|---|---|
| Spec | `32ee7b555daf83b0134791cb0d349b34e6ef203a523ebe9311a2aab9f03fa9ff` |
| Plan | `02fc637d11f5a468614ec177f1f95ac632e971abb601885c1941570aaff103a5` |
| Result at review head | `af30c71e19a6584df34dbbce7a779eff7621d984f32836bf481582c70db6c95e` |
| U5 delivery decision | `03b864ff00d956ec5b47da9be85ec9cb988728e2d836af76575215104d6a71ae` |
| Candidate runtime manifest | `c9c2170f9aa366f21859e8713bcc98bc1996d2d4fab87c5e3e7fee1268d7d334` |

## Fresh execution

The following commands exited zero in the registered issue worktree. The fixture used the local Colima endpoint, unique project `supero_u0_0b8fcb9d7350`, disposable storage, a private network and synthetic credentials.

```sh
evidence=docs/features/supero-stack-upgrade-u5/evidence
python3 scripts/u0_negative.py
python3 "$evidence/transport_guard.py"
python3 "$evidence/candidate.py" prepare
python3 "$evidence/candidate.py" run 0b8fcb9d7350
python3 "$evidence/run_product.py" 0b8fcb9d7350 envelopes
python3 "$evidence/candidate.py" cleanup 0b8fcb9d7350
python3 -c 'import sys;sys.path.insert(0,"scripts");import u0_baseline as b;b.endpoint();b.absent("0b8fcb9d7350");print("owned resources absent")'
```

The negative G0 cases recorded zero engine, connect, create, drop, app-import, credential-read and provider events. The transport guard recorded zero transport calls. Inside the fixture, `python --version`, `python -m pip freeze`, `python -m pip check`, `python u0_probe.py`, `python -m pytest -v --tb=line app/tests/test_u0_safety.py` and `python -m pytest` all exited zero. Python was 3.15.2. The import probe verified both create operations and the drop on the test target. The complete suite reported 50 passed and 20 warnings. The positive G0 run reported six passed and one warning. SHA-256 values for the full-suite, positive G0 and import logs respectively were `6dd6c4c113613da244a44d6d8ac21189b333da01d7a76015023e3f7acf7aa4b1`, `ad3df45cd9cd4e393a44c477d4221f1ac3905aa9885ae450b6467d8db63adf83` and `2fd60cab76123f14d0d59040a2912591034175fceb5e0474e05e4fee96b879aa`.

| Fresh envelope | Observed result |
|---|---|
| `6574d854-8141-4604-9c9f-5b5ce21300fa` | Real GET /api/v1/task returned HTTP 200 and the existing success response. JSON on main-queue retained the Hello World argument. Worker returned test task returns Hello World and acknowledged the original delivery tag. |
| `0e333694-d6a3-4c31-aa3a-159a0ff65494` | Expired notification was revoked before a body attempt. The broker trace recorded its ACK. |
| `f9ff9133-38d1-49d0-8ad2-4e4e2096a8ad` | Unsupported notification version produced Invalid notification envelope, task FAILURE and an ACK. |

Ready, unacked and sorted-set index counts finished at 0/0/0. Cleanup succeeded and a separate absence check verified the project containers, network and volumes were gone.

## Candidate receipts checked

- Recomputed the receiver POST/accept pair and terminal state for all 12 intents in `candidate-matrix.json` (`eea3bba5e87e96433a4a35db5587bef144bb198c89d9d39a2d2ee9ce69a87a13`). Slot counts matched every receiver POST. Measured second-to-third delays were 303.41–303.42 seconds. The longer provider delay measured 66.99 seconds. Twenty-four competing envelopes and twelve post-terminal repeats finished with empty indices. The separate credential fixture counted two OAuth requests and one FCM POST.
- Inspected all three producer receive-gap traces in `candidate-producer-boundaries.json` (`937be56b893f8ca11a84db69db5f10fe2686b4f1d1764eb094d7cbb32d8ec6e8`). Each ID disappeared after pop, its replacement received a direct ACK and exactly one POST was accepted. The registration case uses the mobile PATCH route. Source and edge receipts exercise rollback, contended source locks, visibility suppression, pre/post-commit death and unknown followed by permanent rejection.
- All four overlay records had fresh readiness within 2.41 seconds and a terminal result within 61.76 seconds. Each had an ACK on its original ID and final 0/0/0 counts. The development fixtures recorded manual restoration and production projections observed their configured automatic restart.
- The drain fixture began with ready/unacked/index 1/1/1 and an outstanding database retry. All three journaled intents were accepted before the legacy worker consumed and acknowledged control ID `3ba44293-727e-461a-9211-1bfee02d1641`. The legacy handoff receipt preserved the journal checksum. The corrected backout receipt (`8e15531278ece7a861f13c207d70d3f40976bfa27f2b1cc450d8b8f12df0a824`) records exit 1 for both the missing incremental manifest entry and dangling link. Intact storage delivered incremental ID `166ca083-77f7-4797-919f-b9717e18d8ff` and recorded its ACK.

The fresh test covered Linux arm64, the isolated backend, one real prefork worker and the envelope/ACK controls. I checked candidate artifacts for the timed matrix, producer gaps, overlays, credentials and backout without rerunning those suites in this session. Live provider or device behavior, general multiworker load, production environments and non-backend suites remain outside this phase. The independent focused assessment is **99/100**. The one-point deduction reflects dependence on previously captured traces for the longer fault scenarios. PlaySpec defines this phase as ungated. The score records the reviewer’s assessment only.
