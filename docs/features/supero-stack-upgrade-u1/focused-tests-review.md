# Independent focused test review for issue #6

Reviewer `/root/u1_focused_verification`, author `/root`. The official mono-spec `focused_tests` prompt, U1 requirements and G0–G2 governed this review. The reviewer kept the evaluated artifacts read-only.

## First verification

**Verdict at `abcc0fa83194ff25ee4983c4cdacd1a91303af6b` — changes requested, one G2 blocker.** A malformed plain-model request to PUT /api/exercise/all returns 422 on both runtimes. The actual candidate endpoint emits type `dict_type`. The old pinned FastAPI/ExercisesAll route returns `type_error.dict` for the same string, integer and invalid list bodies. The status, location and message match. The error type is an unapproved wire change. Map the explicit custom dict validation error onto the old code and exercise the route in a regression test. The original fixed-time collector and the 47 passing cases missed this category.

### Evidence

I checked the resolved PlaySpec prompt, the clean target revision, all 37 implementation manifest entries against Git object bytes, the sanitized stage, exact original DSN and derived DBAPI guards, Colima’s local Unix socket, image digest selection, and Compose network, mount and cleanup conditions. I prepared a fresh project with `python3 scripts/u0_baseline.py prepare`. Its unique token was `75697d50a965`. Its manifest contained 82 staged files. The negative checks completed before startup and all 58 cases had zero counted effects.

I ran `python3 scripts/u0_baseline.py run 75697d50a965`. The clean linux/arm64 Python 3.15.2 build succeeded, `python -m pip check` passed, and the independent `python -m pip list --format=json` matched all 104 qualified U0 distribution versions. The real import probe verified create/create/drop on the isolated target and observed zero credential reads and provider calls. The six G0 tests and unfiltered backend `python -m pytest` passed. The full suite collected 47 cases with 22 warnings. Reviewed cases cover old and fresh hashes, expired and malformed tokens, row persistence, multi-table rollback, request cleanup, concurrency, multipart bytes, pagination, UTF-8 strings, ordered JSON, datetime precision and exact authorization responses.

After checking the runner identity and ownership again, I executed both committed collectors using `docker --context colima exec -i supero_u0_75697d50a965_runner python -`. I ran the six positive safety tests between collectors to reset the owned schema. The live OpenAPI and fixed-time capture matched the committed candidate bytes. I recomputed all three baseline comparisons with `compare.py`. The first two diffs matched the submitted diff bytes. The original response fixture had only its generated workout timestamp difference, with six fractional digits and an unspecified timezone on both sides. OpenAPI contained 70 paths, 76 operations and 45 components. The captured signup differences agree with the explicit B1 contract. The independently chosen plain-model error probe above used the actual candidate TestClient route and a network-disabled FastAPI application with the original pinned ExercisesAll model for comparison.

I ran `python3 scripts/u0_baseline.py cleanup 75697d50a965` and then separately called the guarded absence check. All three containers, both volumes and the project network were absent. This run was limited to the disposable backend on linux/arm64. Real credentials, provider delivery, devices, production traffic, broker delivery and deployment were outside it.

| Reviewed artifact | SHA-256 |
|---|---|
| spec.md | 6e8b2f3c50613731e1951b60fcb7381a03439a818d0e4b0bfa4da0748255b9f0 |
| plan.md | cdcc007488120ed3220345790331a206b8dc29b897b5192efe8a87a95a4c5aee |
| result.md | efb6676814f7feace9a650afc2405ee508618170135003308647833d9be9a8b0 |
| evidence/implementation.sha256 | 251f230751f5d1df8c141e9dc0b0a1e4dda388ab2c2f72cdc5729d8934574671 |
| evidence/candidate-run.json | db38172387f8df6ede5df4b6c76707f2804e76c631e2113df62b60a2b3746a76 |
| evidence/wire-diff.json | 9f2ebce599fff02b39982da486b2467f2a438c474c2e323b4bf19f9037443a87 |
| evidence/openapi-diff.json | 7c79d3712043c36aae22e5c2483a1885c2eb4770f87d6a3efea3cb595657026c |
| evidence/responses-diff.json | 158a8cf57f2ddaddf983ac4f53d7371bc934f40c542430943cadf53f567a8f9b |

| Reviewer run artifact in .u0-runtime/75697d50a965 | SHA-256 |
|---|---|
| manifest.json | 27163ccc7cd95131888933d070d341e266f9481e7a3a52d17c42810448504777 |
| negative-before-start.json | f54557c7446352c3d1005f40e06df4a9f69f8d276395edb8e1a16d9b713c236d |
| g0-import-probe.log | 2fd60cab76123f14d0d59040a2912591034175fceb5e0474e05e4fee96b879aa |
| baseline.log | 0a8b05fd228e78b2582d1411e826d0678fea466b9b65901420a9f0659ee280f8 |
| reviewer-object.json | afd655cb741bcd4c9c428c9bf949bfde66c7192d95754f9aeebb9898a8c361b0 |
| reviewer-wire.json | 0544db1508d2c42bf4098fa60f53283f4df95ebee56cb27971b56b56b224a9ef |
| reviewer-openapi.json | e8d2804e468b034205c6450a4038004eae0eedcfc319744080b8ee416707b629 |
| reviewer-cleanup.json | 187d1fe0a9802b553651dd03a5ff043042b202c7a106c47302f3ec570e701db9 |

## Reverification of the corrected source

**Verdict at `324fd16d0ae7a1262d43bdc6a62ee662b4491158` — passed with zero unresolved runtime blockers.** The corrected handler and the three new endpoint cases close the plain-model validation finding. I checked the complete 37-file Git manifest against `89c50d498b9526e59d284c77d2de7dd50bcd8c11c01ef49718d34f7921dbb709`. The spec, plan and capture/comparison scripts retained their reviewed bytes.

I repeated the prepare, run, capture, diff and cleanup sequence above on a second unique project, `f4560e101752`. The 58 pre-start negative cases produced zero effects. The clean install and pip check passed. All 104 installed versions matched U0. The real probe verified import/fixture DDL and no credential reads or provider calls, the 6 G0 tests passed, and the unfiltered suite passed **50 tests with 22 warnings**. My additional live PUT requests used a string, an integer and an invalid list. Each returned the same complete 422 response as the old pinned model, including `type_error.dict`. Both fixed-time wire and generated OpenAPI bytes again matched the committed candidates. The complete original-fixture comparison differed only at the generated workout timestamp with equivalent precision and timezone shape. After cleanup a separate absence check passed for the three containers, two volumes and one network. The platform and downstream-verification limits above still apply.

| Reviewer run artifact in .u0-runtime/f4560e101752 | SHA-256 |
|---|---|
| manifest.json | 52bcf414fe085fff21e78176e1604b312f977b262935c29b03913e6d5f6c819e |
| negative-before-start.json | f54557c7446352c3d1005f40e06df4a9f69f8d276395edb8e1a16d9b713c236d |
| g0-import-probe.log | 2fd60cab76123f14d0d59040a2912591034175fceb5e0474e05e4fee96b879aa |
| g0-positive.log | ad3df45cd9cd4e393a44c477d4221f1ac3905aa9885ae450b6467d8db63adf83 |
| baseline.log | 0d87ee5da418bb81d3d013371302c3a220d3a2d47a2b0d5626112dedae18661c |
| reviewer-object.json | 74a18d5d9b7c5c69297dd2e3a59736f031b7ec513eb46802001793450c1f92fd |
| reviewer-wire.json | 0544db1508d2c42bf4098fa60f53283f4df95ebee56cb27971b56b56b224a9ef |
| reviewer-openapi.json | e8d2804e468b034205c6450a4038004eae0eedcfc319744080b8ee416707b629 |
| reviewer-responses-diff.json | b52101a2feac2e0913ca7e5fa4c76bdff09772efde054d8a40a81aaf83ffaf40 |
| reviewer-cleanup.json | 38fc6d50a3f37ff5b79b23a706ebb920d420eed366005be073350d907a321ad0 |

### Refreshed evidence verification

At evidence commit `33ce73be86492b8e7c13dd72c551ae0751241f42` I verified that the backend and harness bytes still match the independently executed code revision. The refreshed result SHA-256 is `9452c84ad7dca69582f95f59db8955432928a8836958ee86a2ab87966a921e80`, and the candidate run SHA-256 is `1f4f54d1e10720aeb64a3c9695536ac17a34d632cd4b5c1254fca86f37863e93`. Its source revision, suite-log digest, 50 tests, guard counts, package versions and cleanup evidence agree with the submitted artifacts and my reproduction. I ran `model_matrix.py` (SHA-256 `ea5025ed6e1f9898781c61df99355eb772d65a463e6855f3736b6501e0d67dcc`) on the sanitized old image and my corrected candidate image with `docker --context colima run --rm -i --network none IMAGE python -`. Both produced 350 identical outputs with SHA-256 `435555db842b5806b3915b76f0f37daba3dfeec5f18cef0ce1c259a0182f0552`. The fixed source and this evidence pass focused verification with zero outstanding findings. PR review and the later phase gates remain separate.
