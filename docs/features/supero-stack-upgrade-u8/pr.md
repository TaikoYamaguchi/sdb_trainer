Fixes #13

## Summary

- Upgrade Elasticsearch, Logstash and Kibana together from the original 8.14.3 images through 8.19.26 to 9.5.7. The bridge and target use the U0 multiarchitecture digests.
- Preserve searchable Nginx fields and UTC times across snapshots, Logstash replacement and rollback. The same saved Kibana view found all 14 reconciled events on the target and restored old cluster. A new request raised the final admitted stack to 15.
- Require an independently admitted target volume before starting Elasticsearch. Both clients wait for a TLS-authenticated version and cluster identity check.

## Why this PR

Operators need to investigate errors using logs recorded before, during and after the supported upgrade. U7 is merged on the required master base. U8 qualifies the Elastic path using generated data and records its recovery procedure.

## Problem

The original Compose services used architecture-specific tags and could start against an existing data directory. The reader had no durable input checkpoint. The original reader could index a replay twice. Deduplicating by line contents would lose separate requests whose log lines match. A search count alone could also miss an empty index lost during restore.

## Changed files and behavior

- The three root Compose files pin all three ELK images, configure credentials, TLS and health, retain the Logstash queue and restrict management ports to loopback. `elasticsearch/start-verified.sh` and `elasticsearch/CheckCluster.java` verify the separate control receipt, store identity and committed ES metadata before startup.
- `nginx/nginx.conf`, `nginx/start.sh` and `nginx/CLAUDE.md` retain the legacy access log and add a second log with a generated request ID. `logstash/logstash.conf` uses that ID for replay, indexes by event time, retains the legacy search fields and records parse or permanent document failures.
- `scripts/u8_{fixture,stack,rehearsal,recovery,target,compose}.py` exercise the original images, both upgrades, fresh restores, output failures, recovery and final Compose search on owned resources. `docs/features/supero-stack-upgrade-u8/` contains the specification, plan, runbook, results, independent reviews and sanitized evidence.

## Tests run

- `PYTHONDONTWRITEBYTECODE=1 python3 scripts/u6_rehearsal.py negative` and `python3 -B scripts/u8_rehearsal.py negative` passed 64 and 12 preconnection checks respectively.
- `python3 -B scripts/u8_rehearsal.py run --workspace /Users/chanwook.lee/PJ/.u8-3b0a485a` passed in two independently allocated projects on the final inputs. The source and bridge snapshots succeeded on 14/14 and 19/19 shards. Three fresh restores of the logs and Kibana/security state succeeded on 14/14, 16/16 and 14/14 selected shards and reproduced the complete log-index, alias and mapping inventory, including an empty mapped index. Two Upgrade Assistant checks reported zero critical items. Reindex preserved both fixture documents. Before source replay, Elasticsearch and Kibana each found the distinct in-flight and unread records exactly once.
- `docker compose --env-file /dev/null -p u8_static -f docker-compose.yml config --quiet` passed alone and with each dev/prod overlay. The prod ELK services then started privately with the original entrypoints, health checks and dependencies. The fixture verified six refused stores remained unchanged.
- `sh -n elasticsearch/start-verified.sh`, `sh -n nginx/start.sh`, compilation of all six fixture modules, `ruff check --no-cache --select F scripts/u8_*.py`, `shasum -a 256 -c docs/features/supero-stack-upgrade-u8/evidence/qualified-files.sha256` and `git -c core.whitespace=cr-at-eol diff --check a677353c..HEAD` passed. The result and review files include the exact commands, observed earlier failures and corrective reruns.
- A separate offline run through the production Logstash filter rejected both invalid calendar dates with their raw-line hashes and the date error tag. A malformed control produced the grok error tag. Three valid leap-day controls kept the expected IDs and UTC times. The reproducible command is in `focused-tests-review.md`.
- Backend, mobile, provider and whole-stack cold-start suites were outside U8. The affected paths have no npm scripts manifest.

## Risk notes

Runtime qualification used synthetic traffic on Linux ARM64. The AMD64 manifests were verified. A real cut needs verified source and target stores, retained logs, protected keys, repository registrations and recovery objectives. The second log uses additional storage. Retention policy and operational G5 remain with the owner. The final whole-stack startup time under the existing 240-second build budget has not been measured here.

PlaySpec mono-spec task `supero-stack-upgrade-u8`. Required base `master` includes U7 merge `a677353cb017402283d96114f6e948ed3d7c4a39`.

[Operator runbook](https://github.com/TaikoYamaguchi/sdb_trainer/blob/8ed59707dc5b998647e646add423197e8904170c/docs/features/supero-stack-upgrade-u8/runbook.md) · [Independent runtime review](https://github.com/TaikoYamaguchi/sdb_trainer/blob/8ed59707dc5b998647e646add423197e8904170c/docs/features/supero-stack-upgrade-u8/runtime-review.md) · [Final branch review](https://github.com/TaikoYamaguchi/sdb_trainer/blob/8ed59707dc5b998647e646add423197e8904170c/docs/features/supero-stack-upgrade-u8/final-branch-review.md)
