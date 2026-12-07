# U7 independent runtime and implementation review

**Changes requested for ba5bdb19.** One PostgreSQL restart returned HTTP 500 on the normal video route. The two independent fixture runs passed, as did the backend regression suite. The additional passing samples do not resolve the failed request.

Session `/root/runtime_review` reviewed issue #12 and task `supero-stack-upgrade-u7` at commit `ba5bdb199e659c7188d7b3d6af87eb759245a79e`, tree `bc837d7df2d1f48d6c75d1b79907eccaa4957836`. GitHub recorded the U6 merge to master at `4aa8afd20351362ce2c3f636977f9c01d5471cc8` on December 7 at 06:00:41 UTC. It is an ancestor of the review target. Git comparisons before and after execution matched the application, Compose, Nginx, pgAdmin, runner and client-probe bytes to the target. The reviewer changed only this report and the associated evidence.

## Findings

1. **P1, unresolved.** The author reported an intermittent 500 on the prod-policy PostgreSQL restart. The reviewer independently inspected the original observations and confirmed the sequence 500, 200, followed by successful retrieval and exactly one committed view increment after readiness. Raw SHA256 `a7d66e21296bc3a61a2a807ad0b0a91f866be3cee82a747e69360c7abc65846b`. Recovery of subsequent requests still leaves one failed request against the issue's continuity requirement. The route reads the video metadata and increments a persistent counter. A fix must preserve transaction boundaries and avoid duplicate view increments if a commit's outcome was uncertain. The precise exception in the author run is unknown to this reviewer. Logs from the reviewer's two fixtures contained no corresponding database exception. Retain the failed receipt, diagnose the cause and run both overlays on the corrected bytes.

## Independent execution

Both overlays ran on Linux ARM64 through the host-local Colima socket. The Docker Compose plugin SHA256 was `775ddf9cfad37b21a29dd83707481d3806c2a83ed2139bc5f19543857d341d81`, matching the U0 freeze. The reviewer also compared the current Compose release version and three frozen asset digests with the official release, and compared the pinned and stable/latest Nginx and pgAdmin index, ARM64 and AMD64 descriptors with Docker Hub. The qualified image versions were Nginx 1.30.8 and pgAdmin 9.19. [Frozen release evidence](../supero-stack-upgrade-u0/evidence/freeze-v3/official-targets.json)

| Command | Outcome |
| --- | --- |
| `python3 scripts/u6_rehearsal.py negative` | 58 existing and six U6 preconnection rejection cases passed before fixture DB access and test collection. |
| `scripts/test_backend.sh -q` | Exit 0 with 51 tests passed and 20 warnings. |
| `python3 scripts/u7_stack.py dev` | Exit 0. For PostgreSQL, Redis and worker restarts, respectively, the in-flight sample returned 200, 200 and 200. The cold worker became healthy after 21.21 seconds and drained its five-task backlog in 82.36 seconds. |
| `python3 scripts/u7_stack.py prod` | Exit 0. The sampled responses during PostgreSQL, Redis and worker restarts were 200, 200, and 200/200. The cold worker became healthy after 21.19 seconds and drained the backlog in 82.42 seconds. |
| Frozen pgAdmin vendor entrypoint with two fresh tmpfs stores and `--network none` | An empty password file and a malformed email separately resulted in exit 1 before the service listened. Neither diagnostic included the generated nonempty credential. |

The two stack commands used `SUPERO_COMPOSE_PLUGIN` pointing to the independently hashed binary. Each invoked `docker compose --env-file /dev/null -f docker-compose.yml -f docker-compose.{dev,prod}.yml config --quiet` with its corresponding overlay and generated fixture values. The runner checked the resolved mappings and volumes, then ran six services on a private network without published ports.

- HTTP and verified TLS returned 200, preserved the public scheme and port on the real API slash redirect, and exposed the expected forwarded identity and original query to the instrumented upstream. The dev Nginx log showed the instrumented request at 06:37:27 UTC and the delayed request returning 504 at 06:38:27 UTC.
- The ordinary multipart API accepted 51,380,224 bytes. Retrieval after replacing the backend preserved the video bytes and row, the stored image reference and the image bytes on both overlays. Oversized requests returned 413. The backend address changed and Nginx retained its running instance.
- Anonymous and wrong-password pgAdmin sessions failed to reach server management. A valid session registered the isolated PG19 server and checked that its exact test DB appeared in pgAdmin's database query. Recreating pgAdmin preserved the account and registration.
- The first post-readiness video fetch after each dependency restart committed its view increment exactly once. Later worker probes had changed acknowledgement nonces. Restarting the worker changed its boot identity. Both overlays went from four idle sessions and zero idle-in-transaction sessions to two idle and zero idle-in-transaction.
- Both overlays exercised nine fail-closed controls for worker readiness, TLS, crossed storage, inactive admin and PostgreSQL admission. Rechecking the project and U6/U7 ownership labels after cleanup returned zero containers, networks and volumes for each fixture.

## Score and verification limits

The runtime acceptance score is **80/100**. G0 target rejection and cleanup, Compose and image admission, proxy and media behavior, and pgAdmin and startup authentication each earned 20/20. Dependency continuity earned 0/20 because of the observed 500. This is a blocking result even though the separate worker and post-readiness assertions passed.

Restart samples cover the measured attempts and idle-session snapshots. AMD64 descriptors were inspected remotely. AMD64 execution, native/provider tests, ELK ingestion, representative load, operational G5 and deployment were outside this review. The full backend suite ran through `scripts/test_backend.sh`; the `scripts/test.sh` alias and npm tools were not independently run here.

## Artifact identity

| Input or evidence | SHA256 |
| --- | --- |
| Merged overall specification | `c3f4f16a0b470d5af50511d0b0e6aff677f2af381b0e9f6268c5a47a73897b85` |
| Merged phase plan | `b2f31d3c67573f2d81de49627b67f97a510ae0f22f09efc88f0dc3e4de7cd178` |
| U7 specification | `707e4f60378f4fae7afd2d64a1dc319c8ba9729c8cddf24a32fdaf5780a33609` |
| U7 plan | `26d4cccbf32ff311deda3abc497580f7b0028d7260da4ce2bf59fed1061612cd` |
| G0 review with input hashes | `c829ebaa0dcad25c128033f918093aedce4f0e79b3fbb2fa75b24d20ae43bd2f` |
| Product source review with input hashes | `df320f17d6c7a1693b693585979678009c3935cb32357e7a4fba8dc92c30e5f5` |
| Independent dev result | `352ad0ffb7ec28b37990ae6deb1d296cc407c6dc386b0bcf9efe68d2ae811b78` |
| Independent prod result | `f4204ee38d1493acdf8ec3f1c5ba8c60b266d0db84b5af321163af52faf0a043` |
| [Independent runtime receipts](evidence/independent-runtime-ba5bdb19.json) | `d0d43c41a6b887608b55275ef03a0d2bd814c2597c63fc681e1957935ee2b0a0` |
