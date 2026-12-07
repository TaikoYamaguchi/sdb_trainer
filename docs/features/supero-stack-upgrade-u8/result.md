# U8 Elasticsearch, Logstash and Kibana qualification

Issue #13 uses PlaySpec mono-spec task `supero-stack-upgrade-u8`. U7 PR #23 merged at a677353cb017402283d96114f6e948ed3d7c4a39. The total-spec and phase-plan SHA-256 values on that base match the U6 integration handoff. The issue worktree fast-forwarded from its original planning commit.

## Rehearsal outcome

The final author command exited 0 on product and fixture revision `83977710ceef9fb13ad6a6778e3f821ce84715df`. All 17 entries in the qualified file manifest matched SHA-256 manifest `24bf50db9e0f89c2980febb866b9d6c98c4e5094bf696317b3065e1f3556a9ac`. Its fresh ARM64 project was `supero_u8_05f55d666a2e00bb`. A separate post-run inspection found zero labeled containers, volumes and networks. [Author receipt](evidence/author-runtime.json)

| Check | Observed result |
| --- | --- |
| Snapshots and recovery | Snapshots succeeded on 14/14 original and 19/19 bridge shards. Fresh original, bridge and rollback restores recovered 14/14, 16/16 and 14/14 selected shards. Each restored the log indexes and Kibana/security feature states. The bridge snapshot also held one tasks index and two inference_plugin indices outside that restore selection. All original log names, complete mapping hashes, aliases and the empty index's zero count agreed on each restore. |
| Bridge | All three services reported 8.19.26. Before and after a two-document reindex, Upgrade Assistant reported ready with zero critical ES deprecations. The saved Kibana view showed five events after the bridge write. |
| Failures and replay | Real invalid credentials, CA and index privileges yielded zero writes. Each recovered event was searchable once. The fixture read a malformed-line diagnostic and the actual per-document mapping rejection from the DLQ. After replacement, both distinct offline requests appeared once with the expected IDs, fields, daily index and original UTC times in both ES and Kibana before replay. A repeat replay preserved 14 events. |
| Rollback and admission | A fresh original-version cluster restored the original snapshot and replayed the retained segment twice. All 14 IDs, indices, timestamps and search fields matched the target. Six invalid storage combinations exited 1 with unchanged tree hashes. Ordinary Compose started all three 9.5.7 services on the admitted store. The restored Kibana reader saw 15 events after a new Nginx request. |

The independent reviewer reproduced the complete command on `supero_u8_ba721cc61bdcb715` with the same frozen inputs. It exited 0 and returned the same status, counts and metadata comparisons. Cleanup found zero labeled resources. The published independent receipt has SHA-256 `1990e31ca7363039e0bbb7d1e89c80ee19075127350c5435027226388a3eed20`. G6 is qualified for this synthetic Linux ARM64 scope. [Independent runtime review](runtime-review.md) · [Independent receipt](evidence/independent-runtime.json)

## Changes

- The three Compose configurations pin the same 9.5.7 release on the multiarchitecture manifest digests. The clients verify Elasticsearch TLS, and management ports on dev/prod bind to loopback. Normal ES startup checks a separately authorized restored volume and the committed cluster UUID before exposing the node. Authenticated health then verifies live identity. Kibana uses its service account and stable encryption keys. The operator supplies certificates, credentials and storage admission.
- Nginx retains its original access log and writes a second occurrence-identified log. Logstash keeps the historical search fields, logical log path, daily index and UTC event time. A persistent checkpoint and queue plus an ID-addressed ES write allow replay. Parse/date rejects carry a raw-line hash, and the dead-letter queue retains permanent document failures.
- The rehearsal covers the original Docker Hub ARM images at 8.14.3, the frozen 8.19.26 bridge, and the 9.5.7 target. It restores into distinct stores, checks Upgrade Assistant, reindex and search through a saved Kibana data view, injects actual output failures and rehearses rollback. The operator procedure is in [runbook.md](runbook.md).

## Qualification boundaries

The Docker Hub ARM source images and Elastic's same-version source images have different configurations and layers. The earlier Elastic-registry drills informed fixture fixes. The exact original-image run is the acceptance path. U0 supplied the bridge/target index and platform digests. The current public OCI responses matched all six indexes and twelve ARM64/AMD64 descriptors. The release-specific BWC inputs and the three-product support rows are recorded in [support-path.json](evidence/support-path.json) and [registry.json](evidence/registry.json).

Qualification uses generated logs, accounts, CAs and stores on a dedicated Linux ARM64 Colima VM. AMD64 runtime, real index/retention inventory, operational credentials, storage and recovery objectives are outside the run. U6 operational G5 remains with #14. The initial VM setup placed the new profile configuration in Colima's default directory because the specified configuration directory did not exist. That profile was removed before any ELK service ran. The qualification VM was recreated with its profile, disk and shared files under PJ.

## Test commands and observed failures

| Command | Observation |
| --- | --- |
| `PYTHONDONTWRITEBYTECODE=1 python3 scripts/u6_rehearsal.py negative` | Passed all 58 inherited and six U6 preconnection checks. |
| `python3 -B scripts/u8_rehearsal.py negative` | Passed 12 U8 isolation refusals before contacting Docker. |
| `docker compose --env-file /dev/null -p u8_static -f docker-compose.yml config --quiet` | Exit 0. Repeated with `-f docker-compose.dev.yml` and `-f docker-compose.prod.yml`, test-only PG names, an empty environment and the explicit local Docker configuration. The complete rehearsal also checks the resolved models for each overlay. |
| `sh -n elasticsearch/start-verified.sh` and `sh -n nginx/start.sh` | Both exited 0. The Nginx image executes its own `nginx -t` before serving each live fixture request. |
| `python3 -B -c 'from pathlib import Path; [compile(p.read_bytes(), str(p), "exec") for p in Path("scripts").glob("u8_*.py")]'` and `ruff check --no-cache --select F scripts/u8_*.py` | All six Python modules compiled. Ruff reported no errors. |
| `shasum -a 256 -c docs/features/supero-stack-upgrade-u8/evidence/qualified-files.sha256` and `git -c core.whitespace=cr-at-eol diff --check a677353c..HEAD` | All 17 expected source/evidence hashes matched. The diff check passed. |
| `python3 -B scripts/u8_rehearsal.py run --workspace /Users/chanwook.lee/PJ/.u8-3b0a485a` | Runs the supported upgrades, both snapshot restores, repeated rollback replay, client failure and recovery tests, six admission refusals and the final Compose entrypoint. This command uses the checksum-verified Compose v5.8.1 plugin. |

Earlier runs exposed these failures during implementation.

- The original Logstash package rejected two equivalent API listener settings. The 8.x fixture now uses its packaged listener. Missing-snapshot restore on 8.14.3 returned a typed HTTP 500. The fixture checks the error type, reason and status.
- An early outage test used the same ID for the in-flight and unread inputs. Review identified that a single recovered document could hide loss. The revised test verifies the reader checkpoint past two distinct IDs, kills the worker and checks both records in Elasticsearch and Kibana before replaying any input. The test also decodes a real mapping failure from the dead-letter queue.
- Docker's default volume copy populated an empty refused volume. Setting `nocopy` preserved it. The six refusal tests compare the storage tree before and after rejected startup.
- The original-image trial `c9b630f5852381ce` recovered 13 records on target and rollback. Its normal Compose health check rejected the correct UUID and version because Elasticsearch formats its root JSON by default. That command exited 1. Its partial receipt SHA-256 is `26cb98195348f670b9628946021c65fd75babadff19e51a2591a56b318da7673`. The revised health query requests compact JSON. Its source SHA-256 is `5859c9896f130f39f7d31cef898fd0f316f791c68b768e75bc4e26164caabb49`.

The independent compact-health run reached three healthy services but its final poll attempted an ES refresh with the rehearsal bootstrap password, which normal Compose does not provide (HTTP 401). The final probe now uses the restored Kibana reader's search. Review also found that comparing hits alone could miss the empty log index. Both snapshot sources and all three fresh restores now compare complete log-index names, alias definitions and SHA-256 of every index mapping. The fixture checks the empty index's zero count, named alias and long source.address type explicitly.

The affected paths have no npm scripts manifest. Backend pytest, Flutter, devices, providers and deployment were outside the ELK rehearsal. The ELK-only Compose rehearsal uses a 270-second wait. The existing whole-stack build wrapper allows 240 seconds. Cold startup of all services within that limit was outside this run. The admitted fixture also logged an unavailable migration-only snapshot repository at /mnt/bridge. The original repository remained on its separate volume and the rollback read it successfully. Operators must verify the intended repository registrations before resuming scheduled backups. The second Nginx log adds storage demand. Keep both logs through the recovery cut and obtain a separate policy decision before changing retention.

## Focused tests

A separate reviewer ran pinned Logstash 9.5.7 offline with the unchanged production filter and reject output. April 31 and February 29 in a non-leap year produced only the expected raw-line hash and date rejection tag. The malformed control produced its hash and grok rejection tag. Three valid leap-day requests kept their supplied IDs, including a repeated ID, and converted +09:00 to the expected UTC timestamp. The test used stdin and an accepted-event stdout sink. The end-to-end rehearsal exercised the real file and Elasticsearch output. Source hashes, shell and Python syntax, lint, and the isolated preconnection checks also passed in the focused phase. [Reproduction and limits](focused-tests-review.md)

## Branch review and handoff

The branch diff against the fetched U7 merge contains the three ELK service definitions, their Nginx/Logstash and Elasticsearch entrypoints, the isolated fixture, and the associated documentation and evidence. The rehearsal modules separate transport, service startup, upgrades, target checks and ordinary Compose. No further local refactor was justified after the two complete runs and the focused parser checks. The manifest still identifies the exact 17 qualified files. The raw numerical queue depth and input offset at forced termination were asserted in both executions but are absent from the saved receipts.

The U8 runbook and Nginx directory guide contain the reusable instructions for subsequent work. The existing registered issue worktree retains its branch. Merge and any operational cutover require separate authorization.

[Draft PR #24](https://github.com/TaikoYamaguchi/sdb_trainer/pull/24) targets `master` from `agent/issue-13-supero-u8` and references issue #13. After the focused test, the dedicated engine had zero containers or volumes and only the three built-in networks. The job removed its private Colima profile and runtime disk. Host-side synthetic receipts and fixture files remain in the private PJ workspace outside Git.
