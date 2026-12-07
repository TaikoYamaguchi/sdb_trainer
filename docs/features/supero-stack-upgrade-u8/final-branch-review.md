# U8 final branch review

**Approved for a development draft PR, 99/100. No unresolved implementation blockers.** Reviewer session `/root/plan_review` examined issue #13 and the active PlaySpec `safe_refactor` prompt against branch head `8e9b63a7d4fd545b4f2cb7a4ac7b60719002fc17`, tree `c96e6d796cf611b3ea545204b7abc62f5c0936e3`. The fetched base `origin/master` was the required U7 merge `a677353cb017402283d96114f6e948ed3d7c4a39`, an ancestor of the reviewed head. The binary diff has SHA-256 `c0aa87b64246e43b998e3ed823c4ba3a6b89fef14081a81c3e16e445672c7ada`.

**Low, evidence detail.** Both full rehearsals assert the queue has pending work and that sincedb reached the end of both distinct inputs before killing Logstash. Their JSON receipts retain the outcomes and recovered fields but omit the measured intermediate depth and offset. The result discloses this limit. The independent receipt and code establish the user-visible recovery condition before explicit replay.

## Source, scope and execution evidence

- The branch changes 31 paths, confined to the three root Compose files, Elasticsearch admission code, the two Nginx runtime files and guide, Logstash, six isolated rehearsal modules, and U8 documentation and evidence. Every blob in the 17-entry qualified manifest matched at both product revision `83977710ceef9fb13ad6a6778e3f821ce84715df` and reviewed head. The safe-point change from `54c0c9bb` to `8e9b63a7` added only the handoff section of result.md. The working tree was clean on entry, .playspec/ was ignored, and the CRLF-aware diff check passed.
- The file list and changed contents showed no environment file, runtime directory, credential file, private key, real CSV, notebook or unrelated refactor. I examined the receipt fields and checked the proposed blobs for private-key blocks and common embedded access-token formats. The credential-bearing generated files described in the fixture remain private. The operator's setup and rollback requirements remain in the runbook.
- I decoded the author and independent JSON receipts separately. Their ARM64 project names, snapshot UUIDs and admission identities differ. In each run the three 8.14.3 runtime references point to the original Docker Hub ARM images. The bridge and target use 8.19.26 and 9.5.7 on the frozen Elastic images. Original and bridge snapshots succeeded on 14/14 and 19/19 shards. The three fresh restores succeeded on 14/14, 16/16 and 14/14 selected shards and showed four, five and four Kibana hits. The bridge's additional three snapshot indices belong to tasks and inference_plugin. Each restore's complete log inventory equals its corresponding source, including the empty index, its alias and its long mapping.
- Both receipts show two ready Upgrade Assistant results with zero critical deprecations, a two-document reindex with zero failures, and zero writes under each of the three intentional writer faults. All three recovered writes were visible exactly once. The pre-replay observations separately contain one in-flight request at 00:00:01 UTC and one queued request at 00:00:02 UTC in both Elasticsearch and Kibana. Their IDs, paths, methods, HTTP versions, statuses, addresses and byte counts agree. Both rollback checks retained 14 records after repeated replay. Each of six refused stores exited 1 with an unchanged file-tree digest. The admitted stack reported three healthy services and 15 Kibana events after the new Nginx request.
- The independent runtime receipt records exit 0, 12 preconnection refusals and zero labeled containers, volumes and networks after exit. The author separately reports cleanup for its project. The pinned Logstash focused report covers two invalid calendar dates, one malformed request and three valid leap-day records. Independently rebuilding its stdin/stdout pipeline from the product source yielded the recorded pipeline SHA-256 `e8d275df1f030c74c4a1e3eb38c29d8885153395505f171dbb5949bc74208755`. The real file input, ES writer and deduplication evidence comes from the two full runs.

## Reviewed bytes

| Artifact | SHA-256 |
|---|---|
| spec.md | `eca04a7be0d69c166c46d80f0341a573574eb794ac99d0f8db8df7671406d505` |
| plan.md | `bbf1712d4761ea3003e9f4132d59e24ff75cf9f6ed971400bd8792d9cfbe78b1` |
| result.md | `da587a77a42efdb46c818fa460d5a84f47045436cf506fd2f30d95c24b182336` |
| checked product and fixture manifest | `24bf50db9e0f89c2980febb866b9d6c98c4e5094bf696317b3065e1f3556a9ac` |
| author runtime receipt | `00fc67ebd2d983809c1946fe25060dfa0128cdcf39780a5934dfe6bdae1b67c3` |
| independent runtime receipt | `1990e31ca7363039e0bbb7d1e89c80ee19075127350c5435027226388a3eed20` |
| runtime-review.md | `455ddea806e29dbced963dd7c783fe59f06d82487cde98e2714fc43b95545578` |
| focused-tests-review.md | `3e72d97f051eafe8712f50eca42ae4ed3945f825d7a6bbae6b45181c299ed5af` |

Correctness 30/30 for the two supported hops and preserved search results. Contracts 25/25 for scoped catalog, time, identity, storage admission and authentication. Failure handling 20/20 for the observed restore, rejection and outage paths. Testability 14/15 for the missing intermediate numerical samples. Scope 10/10 for an isolated ELK change and explicit operational handoff.

This final review checked committed sources and recorded evidence without starting another service. The verified runtime covers one-node synthetic Linux ARM64 fixtures, three rendered configurations, the isolated prod-derived ELK entrypoints and authenticated Kibana saved-view searches. Browser UI, AMD64 execution, whole-application cold start within the build wrapper's 240 seconds, production inventory, retention and recovery objectives, and deployment require other evidence. The result discloses the migration-only snapshot repository registration and the need to verify its binding before scheduled backups resume. No further code refactor is warranted on the verified implementation.
