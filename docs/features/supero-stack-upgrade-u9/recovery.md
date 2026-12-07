# Qualification and rollback handoff

## Reproduce the isolated run

Use an empty issue projection under PJ, Linux ARM64 containers and generated records. Retain the source revision, file hashes, platform and per-command exit code for each run. The app projections replace service configuration and URLs with fixture values. The server projection stages approved Python sources, substitutes test signing material and disables SMS. The test Docker builds access public package registries during installation. Runtime clients and services use run-owned internal networks.

1. Run `python3 -B scripts/u6_rehearsal.py negative` and `python3 -B scripts/u8_rehearsal.py negative` before discovery, app import or DB contact. Check actual endpoint, project, volume and DB name. The positive probe and full suite run through the guarded scripts. For the six-service dev/prod checks provide the verified Compose 5.8.1 plugin via SUPERO_COMPOSE_PLUGIN. [Server commands and cleanup](evidence/server-current/commands.json)
2. Run the current product graph on a fresh synthetic Flutter projection. The mobile report has the exact SDK, command flags, expected test inventory, actual counts and failure-journey fixtures. The native CI builds use the checked-in U2/U3 projection scripts and ephemeral identities. [Build commands, runs and signer limits](evidence/native/review.md) · [Mobile replay](evidence/mobile-current/review.md)
3. Replay the U5 accept/retry and drain cases in new projects. Compare the database slot journal with actual HTTP POSTs and receiver accepts before and after redelivery. [Worker commands and receiver results](evidence/worker/review.md)
4. Create a private Colima profile using the U8 workspace layout below. Keep all profile, socket, CLI config, cache, VM disks and generated files under the new PJ directory. Allocate 4 CPUs, 9 GiB memory and an 85 GiB data disk. Install the digest-verified Compose 5.8.1 plugin in the private CLI directory. Mount only the freshly created share. Verify the engine reports colima-u8/linux/aarch64 at the socket in that workspace. [U8 profile and image acquisition](../supero-stack-upgrade-u8/runbook.md)

   ```sh
   fixture_root="/Users/chanwook.lee/PJ/.u8-$(openssl rand -hex 5)"
   mkdir -m 700 "$fixture_root" "$fixture_root"/{c,l,cli,cache,share}
   (cd "$fixture_root/share" &&
     COLIMA_HOME="$fixture_root/c" LIMA_HOME="$fixture_root/l" \
     DOCKER_CONFIG="$fixture_root/cli" XDG_CACHE_HOME="$fixture_root/cache" \
     colima start u8 --activate=false --ssh-agent=false --ssh-config=false \
       --port-forwarder=none --cpus 4 --memory 9 --disk 85 --mount "$fixture_root/share:w")
   ```

   Pull each public image with the private CLI configuration, explicit host socket and `--platform linux/arm64`. Use the three original ARM images from U8 baseline-images.json and all six bridge/target manifests from U8 registry.json. Use the candidate Python FROM digest, U6's PG12 and PG19 digests, and U7's Nginx, Redis and pgAdmin digests. Run `python3 -B scripts/u9_stack.py "$fixture_root"` from a clean allowlisted projection of the exact candidate revision directly under PJ. It freezes its three probes with git show and records the staged database-query hash. Use the same revision for every copied build input. Preserve the private stage logs for diagnosis and publish only sanitized outcomes. The joined probe uses an existing backend container for HTTP clients and a loopback-only recorder in the worker. The worker observer records only run-generated notification tokens. Compare the ordinary comment collection, the exact per-history thread, and all three receiver effects. The product stack defines TLS, dependencies, health probes, persisted stores and the proxy log shared with Logstash. Both service builds use their own project/service tag and the allowlisted context. A candidate build may reuse the earlier safety-build cache in the same run. Check the PG and full-stage exit codes and elapsed wall-clock budgets. After teardown, inspect container, volume and network labels on this exact socket and retain the sanitized receipt. Stop and delete only the run-owned Colima profile with the same COLIMA_HOME, LIMA_HOME, DOCKER_CONFIG and XDG_CACHE_HOME used to create it.

5. Confirm each component and both architecture descriptors in the image inventory. The container rehearsal executes ARM64. In a disposable issue projection, use `python3 -B scripts/u9_freeze.py` to refresh published direct pins and exact package advisory queries using the independently captured 104-distribution image inventory; compare it with evidence/server-current/python-freeze.json. Compare the actual macOS/iOS/Android toolchains, emitted APK/AAB/archive and signed installation identities before authorizing release.
6. Run `python3 -B scripts/tests/test_u9_gate.py` and `python3 -B scripts/u9_gate.py`. The first command tests gate behavior. The second applies the actual reviewed matrix and returns a nonzero status for incomplete qualification. Preserve the matrix, reviewed test IDs and raw hashes from the independent session before updating a passing row.

## Recovery rehearsal and admission

| Component | Fence, recover and reconcile | Reopen only after |
| --- | --- | --- |
| Mobile and API | Keep the previous compatible API serving existing app versions. Preserve stored session generation, workout data, timer state and notification preference. For an update that cannot be rolled back in place, prepare a same-signer forward fix. Rehearse old and new clients against the recovered API through explicit test accounts. | Both signed platform cohorts demonstrate login, denied/retried actions, restore and logout, settings retention and one intended external effect. [U4 progression and live requirements](../supero-stack-upgrade/u4-progression-decision.md) |
| Worker and Redis | Fence producers, pause claims and drain current consumers. Compare ready/unacknowledged queues and reserved send slots to the journal, retain AOF/RDB snapshot, restore into a fresh predecessor instance. Fence candidate workers before starting predecessor consumers. Never replay a terminal or exhausted intent. | The restored queue, inflight items and per-intent receiver effects reconcile, including prior uncertain acceptance. [Worker backout](evidence/worker/recovery.json) |
| PostgreSQL | Quiesce writers, record the final acknowledged write, seal a native backup and retain the original volume. Restore into a separate verified major-specific target. Compare checksums, sequences, extensions, grants and CRUD. After candidate writes, fence again and restore the native predecessor backup on another new volume. Reconcile post-cut rows, sequence reservations and spent slots. | Both cutoff manifests match the intended state and independent representative measurements meet approved loss, recovery time and write-interruption limits. [U6 recovery procedure](../supero-stack-upgrade-u6/recovery.md) |
| Nginx, pgAdmin and media | Retain role/name-bound stores, TLS input and the two media stores. Stop and drain before switching proxy/backend. Restore the prior configuration with its exact image digest. Check a new client and the committed post-restart read/write count. | Actual TLS/redirects, upload integrity, retained admin registration and restored DB writes pass. [U7 replay](evidence/server-current/overlays.json) |
| Elasticsearch, Logstash and Kibana | Stop writers, pin the input offset, seal segments and preserve checkpoint/queue state. Restore snapshots and security/view state into fresh matching-version stores. Replay post-snapshot segments with the same IDs and original event times, replay once more and compare both ES and Kibana. Require a new independent admission receipt for a different store. | IDs, timestamps, fields, counts and saved view reconcile, and an ordinary new proxied request is searchable. [U8 recovery procedure](../supero-stack-upgrade-u8/runbook.md) |

If ownership or a cutoff cannot be verified, retain the named resources and keep admission closed. Never clear shared volumes to correct a failed rehearsal.

## Evidence required before a deployment decision

| Record | Minimum owner or operator input |
| --- | --- |
| Operational G5 | Representative database bytes and row distribution, peak write rate, required extensions/versions, roles/grants and service topology. Provide approved RPO, RTO and maximum write interruption with units and scope. On a matching synthetic workload, record actual acknowledged loss and both time intervals. Include post-write reconciliation and reviewer sign-off. |
| G4 and signing | Nonsecret references to authorized Android/iOS devices, prior same-signer installations, test signers/provisioning and sandbox OAuth/FCM/APNs accounts. Record real foreground/background/terminated delivery, taps, logout suppression, storage recovery and signed iOS archive. Confirm the two corrected U4 recovery paths on the signed device cohorts and resolve the identity-assurance scope. |
| G7 performance | Comparable staging hosts, request mix, throughput/concurrency, dataset, warmup and duration. Capture error numerator/denominator and nearest-rank p95 for both revisions. Block above +10% p95 or +0.1 percentage points errors. |
| G1/G7 dependencies | Review the currently published HTTPX/Firebase combination, the seven updated picker archives and outstanding update constraints. Record the selected versions, compatibility evidence and any current owner exception. Review exact native/image/package advisory reachability and remediation, including the runtime architecture. |
| Auxiliary | Supply the current consumer, invocation and actual Python/pandas/notebook environment, then freeze it and test generated CSV→JSON rows/schema/errors. Alternatively attach evidence of nonuse and explicit owner exclusion. |
| Final authorization | Resolve every required FAIL/BLOCKED row, review exact candidate bytes in a separate session, then obtain target-specific approval for any later release decision. This issue's operational verdict is recorded in result.md. |


## Evidence commands and unexecuted operations

- The server recorded exact commands, tool exits and SHA-256 digests for G0, the seven positive tests, the full verbose 52-test inventory, the two PostgreSQL versions, restore and both Compose overlays. [Commands](evidence/server-current/commands.json) · [Observed individual pytest outcomes](evidence/server-current/pytest-members.json)
- The isolated worker ran the U5 candidate, crash/restart, credential, redelivery and rollback programs with throwaway HTTP reception. The ordered commands and input projections reproduce each scenario. [Worker replay](evidence/worker/replay.md)
- The exact strict pip command, index, pinned Python image and replacement requirement are recorded with the nonzero resolver outcome. The independent freeze checked the application pip graph and all 233 hosted Dart archive identities. [Strict solver](evidence/python-strict.json) · [Current freeze](evidence/freeze-final-review.md)
- For the corrected server performance baseline and candidate, replay the four ABBA windows with identical scheduled arrivals, warmup, fixture and host allocation. [Exact command, image IDs and timings](evidence/performance/requalification/b40234a6/review.md)
- The image scan used Trivy 0.77.0 with the recorded December 7 vulnerability DB. For each pinned image, run the following against the admitted isolated socket and the verified scanner cache. Repeat for the sanitized backend runtime image and retain package, version, advisory, fixed version, image ID and raw result digest. [Image findings](evidence/image-advisories.json) · [Runtime findings](evidence/runtime-final-advisories.json)

  ```sh
  trivy --cache-dir "$scan_cache" image --timeout 15m --image-src docker \
    --docker-host "$fixture_uri" --scanners vuln --skip-db-update --skip-version-check \
    --parallel 2 --no-progress --severity CRITICAL,HIGH --format json --output "$scan_json" "$image_ref"
  ```

- The eligible checks above used generated records and test identities. No confirmed physical-device project, signed prior iOS installation, authorized live provider project, representative staging load, operational recovery objectives or approved auxiliary contract was supplied. These operations have no measured result. The repository's scripts/package-lock.json has an empty package map and no package.json test script.
