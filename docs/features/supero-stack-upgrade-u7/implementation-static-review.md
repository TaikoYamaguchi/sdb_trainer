# Independent U7 implementation review

Session `/root/plan_review` reviewed issue #12 at `4d1831e83010cd14330bbbf4d1e5261014c69e1c`, tree `0b525fc8627f251f4ecdc2e9ad95f45a1b773201`, against U6 merge `4aa8afd20351362ce2c3f636977f9c01d5471cc8`. The initial review examined `67372ecd5768f49a9b588eb21a5e11ea60934a1c`, tree `5f9294573acac5ecec010f4789298a1621e535e8`. The source changes address both P1 product findings. One P2 verification finding remains. **Changes requested for the restart fixture.** Runtime and PR review remain pending.

## Findings

1. **P2, open.** The fixture captures the worker boot/nonce before submitting the dependency restart. At lines 117–133 of scripts/u7_checks.py a second acknowledgement can arrive between that sample and the dependency stopping. A surviving worker can keep Docker's healthy status through a short Redis restart. In that ordering the second acknowledgement satisfies the code even if the worker never consumes a message after recovery. Snapshot the most recent acknowledgement after the service/worker health barrier and require a later distinct nonce before recording the recovery receipt. On worker restart, also verify the recovered boot differs from the pre-restart boot. The view-count comparison already proves one committed post-readiness mutation through the API.

2. **P1, resolved in source.** The previous normal FastAPI slash redirect could lose TLS and the externally published port. Nginx now supplies the full request authority to the upstream, rewrites same-authority absolute HTTP/HTTPS redirects to relative locations, and preserves a direct-peer forwarding boundary. The real FastAPI root probe checks the un-followed redirect and resolves it against the actual published authority for both HTTP and TLS on each overlay. The separate instrumented upstream still checks forwarding and timeout behavior.

3. **P1, resolved in source.** The worker supervisor now refreshes readiness after a new, recent consumption event for its own boot while the broker and supervised children are live. It still requires a changing event, expires stale readiness, and clears readiness on broker error and supervisor exit. The cold-start control queues the U5 five-task backlog before starting the consumer, uses the actual Compose health check, checks time to health below 60 seconds, checks one boot, all five IDs/results in order, a matched probe and at least 75 seconds of work. Separate controls reject stale and prior-start markers.

4. **P2, resolved in source.** PostgreSQL readiness targets the fixed service hostname. Only the isolated fixture substitutes its checked test alias after validating this setting. A wrong-password negative invokes the same health command. The original backend and pgAdmin logs are swept before those containers are removed. The isolated pgAdmin bootstrap and rejected startup fixtures scan their own output. Both Nginx files are checked. Writable, crossed stores exercise the role markers. A stopped copy of the real fixture admin DB, separately admitted with the right marker and all accounts inactive, exercises the authentication gate. The guard also excludes locked administrators.

The PostgreSQL connection hook retries a short list of connection-opening failures. Existing G0 DSN and engine checks still run on the test path. Statements, transactions and commits sit outside the retry loop. The fixture records observed in-flight statuses and requires every sampled request to succeed, tests byte and row retention through a changed upstream IP and checks the committed view counter, idle sessions and pgAdmin registration persistence.

## Verification limits

This was a read-only source and Git-object review apart from writing this report. The reviewer did not start containers, query databases, load an environment file, run pytest, or measure outage duration. Actual TLS redirects, busy worker timing, read/write recovery, startup diagnostics and cleanup require independent execution evidence. The isolated sample can establish behavior for its measured restart conditions. Operational access, production storage and G5 belong to their respective owners.

## Reviewed artifact SHA256s

The following hashes are computed from raw Git objects at the reviewed revision. The table covers each path changed since the U6 merge.

| Path | SHA256 |
| --- | --- |
| backend/app/db/session.py | `c7113cfe28647f077642820b671d42a7a055377dffd09dceede8f219a0c947b3` |
| backend/app/main.py | `68e87c3ed8f55280bd3fe0ba29387177f00c95c05ef2b1b33fbbec683c407ca2` |
| backend/app/worker.py | `55aabb3f2a1d30dbadfba9b1fc918480b38500a597afdf72807d36cae8ef3222` |
| docker-compose.dev.yml | `799f932e77cc3d0f3d6b602c59a7a544828d2515a60ad47fe782898012d06471` |
| docker-compose.prod.yml | `528dd69c282ea05ff034b958d6cefc9f155d0b0cbdf086203c8ab07032b5f883` |
| docker-compose.yml | `4648795846b9c6e213a2984eb11650a2ade773e7b1ad793a514824d9d546d76a` |
| docs/features/supero-stack-upgrade-u7/evidence/client.py | `cb212b8668b82dab1150fa27ebc58a61d44083eb21be04c328eaa75b87d2adcd` |
| docs/features/supero-stack-upgrade-u7/evidence/proxy_upstream.py | `4b6ccb4b2c7397849f44476237846c49ce5ecbaaadcabfabb6da7d947f0f6eb9` |
| docs/features/supero-stack-upgrade-u7/g0-review.md | `af550cc7a7f0dcf6754ae6af0eff95c44455f7f225869ef4db2b9bb1987d8eed` |
| docs/features/supero-stack-upgrade-u7/plan-validation.yaml | `d83fc777c6bc7aa474fd412dd39886b8a89209b6a967a6143c30b8f4d5f1e0d8` |
| docs/features/supero-stack-upgrade-u7/plan.md | `26d4cccbf32ff311deda3abc497580f7b0028d7260da4ce2bf59fed1061612cd` |
| docs/features/supero-stack-upgrade-u7/runbook.md | `bff7c50a754d400b7ee031fcd63be14b66b5aee1f399bf2be56cf673675a465b` |
| docs/features/supero-stack-upgrade-u7/spec-validation.yaml | `cab7dc609a6ba2f3628a5002192faa17d127b86fb1061f520032be5c30834b65` |
| docs/features/supero-stack-upgrade-u7/spec.md | `707e4f60378f4fae7afd2d64a1dc319c8ba9729c8cddf24a32fdaf5780a33609` |
| nginx/CLAUDE.md | `43ffa1379f4f1f169550a34fcfd8c886e68782c81a4cac3fd78feb0f989fbd6e` |
| nginx/conf.d/default.conf | `a912f423a318611536e85db33b16650325a87c451a03b6052aa0f664891cdb11` |
| nginx/nginx.conf | `1de617b3613c58577c9342367f68705420474763ffa7fe064537062905b53f4b` |
| nginx/start.sh | `84d704e360fc6d6cb91507372e61ce6581ea9cc5280869a93c7cd48ea66e47a2` |
| pgadmin/start.py | `25414ca4a992b7bcd9732a819fb7014ee90085888ecb5d86a76f349d439ffd01` |
| scripts/build.sh | `1522e15511f061d08aadd2d91a6e004934dd5c0c083a08a79d7022c11538280f` |
| scripts/start-media.sh | `e9645cf3c236cf32fc3140b641e2a224dc4ab9085012d069dad3ea85d578074b` |
| scripts/test.sh | `26fde0c8de91dbf51cc7d9a4679d922e66abe2b576f86b7741daba4ae3bb22f8` |
| scripts/test_backend.sh | `98b05b8a5bf303e9a8be88db057bb92d81d3592ad8aa6d08fcdcdcd83ec7d7b1` |
| scripts/u7_checks.py | `2cc20c1bc481ffc639db3dd5597f63f13135544605372e3d0afffda21e3be4a6` |
| scripts/u7_stack.py | `0c1c43f7e60cc21959bc8627884d10b5dee0b1196338844c04828c5290bbd70f` |

## Re-review of the restart fixture and connection guard

**Approved for the static implementation scope. No unresolved static findings.** Session `/root/plan_review` re-reviewed commit `ba5bdb199e659c7188d7b3d6af87eb759245a79e`, tree `bc837d7df2d1f48d6c75d1b79907eccaa4957836`, against the previous reviewed tree and the same U7 contracts.

The outstanding P2 is resolved. After restart, the fixture waits for both the dependency and worker health checks, takes a boot/nonce sample, then waits for a distinct acknowledgement. The worker-restart case also compares the recovered boot with the pre-stop boot. A nonce observed before the restart can no longer satisfy the final comparison. A fresh query checks the exact one-step view increase after the subsequent API read. The observed in-flight HTTP statuses remain part of the fixture acceptance criteria.

A test-mode engine now retains its initial guard choice for every new DBAPI connection, including retry attempts. If the test mode flag disappears, guarded_connect still calls require_test_target and refuses before the DBAPI call. The regression exercises the listener on an already-guarded engine with the environment flag deleted and records zero calls to the supplied dialect. The image test now refetches the same user's profile after replacement and compares the actual persisted image reference hash as well as the returned image bytes. The U6 Docker subprocess helper supplies EOF for commands without input and preserves explicit payloads.

The following five paths changed since the preceding report. Other reviewed input hashes above still apply. Verification used Git objects and source inspection only. Runtime approval still requires independent execution evidence for the qualified revision, including the post-barrier acknowledgement, health and startup checks, upload and profile persistence, and cleanup.

| Changed path | Reviewed SHA256 |
| --- | --- |
| backend/app/db/session.py | `6e6d91433b5109e2f85dafe742ba4dbf84fa6fb47ca5c93873aa6b99ec7dae51` |
| backend/app/tests/test_u0_safety.py | `e627b046f7513a7f44935f12a393f70a396434e85b5ab0bc95cc86e70cdc0b58` |
| docs/features/supero-stack-upgrade-u7/evidence/client.py | `1f609fa445cf303cc603c6077ab88138e44a51087c31616addbb7114b1a8f744` |
| scripts/u6_rehearsal.py | `d93e0579ce2fbdeb66c9a119eb55b78fd069186174536af62e7621c492d13285` |
| scripts/u7_checks.py | `230acf4b9bac2d1dfecaccf63397897ee020df663f5d9a0ae519eed42085f43d` |

## Planned PostgreSQL stop implementation

**Changes requested** at `0a115c1b736f3535307f7a5b271023c447ebf413`, tree `bdb1c9d40f281b44d2dfb4b9c14c20050fa772da`. Reviewer session `/root/plan_review`. The review covers the revised spec and plan, coordinator, request middleware, runtime/fixture configuration, and existing U6 restore replay.

1. **P1, U6 qualification command is broken.** `scripts/u6_rehearsal.py data` calls `check_admission` at line 457. At lines 598–609 it obtains the *current* Compose entrypoint and builds a test container with the existing U6 script and data/control mounts. The new entrypoint attempts to execute /usr/local/bin/supero-postgres-drain, which that container never mounts. The corresponding coordination project, volume and readiness inputs are absent too. Even its first expected U6 refusal cannot produce the intended diagnostic. Adapt this existing caller to test the wrapped Compose path with owned resources or explicitly preserve the standalone U6 guard coverage and test the active wrapped path separately. Retain the existing clean/mismatched/revoked/restart and authenticated read/write cases, then rerun the documented data rehearsal.
2. **P1, an ordinary stop can miss the pre-ready child.** The supervisor starts the admission shell as a background command. A noninteractive shell with job control disabled initially ignores SIGINT in such a child. If TERM arrives while that child is still in the admission/vendor shell, lines 26–35 deliver SIGINT once and disable further TERM/INT handling; lines 61–67 then wait. The child can go on to exec a postmaster after that early signal, leaving Docker to kill it on escalation. A local shell-only control ran a background /bin/sh that signalled itself with SIGINT and continued to normal exit. Correct signal delivery across the guard-to-postmaster transition and exercise a controlled pre-ready stop. Record bounded child exit without escalated kill while admission remains closed.
3. **P2, crossed coordination mount can be modified before refusal.** Lines 11–23 use mountpoint and project-file tests. A second mount of the configured PG data or admission volume is still a mountpoint. On an empty crossed volume the coordinator can write project.lock before the child guard is invoked. Before changing any file, compare the mount root device/inode with both U6 volume roots. Test an owned empty crossed target and verify its inventory is identical after refusal.

For an established healthy server with correctly installed mounts, the shared file descriptor spans creation, middleware commit/rollback and session close. The close-before-exclusive ordering fences a newly arriving HTTP owner until the next authenticated startup. API waits use a monotonic timeout and nonblocking locks with descriptor close on exit. The fixture holds an independent row lock, sends two real proxy requests, checks a changed postmaster identity, two committed increments and signal-stage timestamps, and independently times an admission-only 503. These observations need independent execution at the corrected revision. The existing U6 restore runbook remains an active verification entry point.

**Verification limits.** Inspected committed Git objects and the supplied raw manifest. The shell-only signal control used no PostgreSQL or container. No application import, pytest, service start, database operation or deployment was performed in this review. Runtime recovery, timing, resource cleanup and qualified restart behavior await independent receipts.

The supplied 13-path manifest has SHA256 `b5676ff3c61ef657c3bd9a88327811a365d4f6f6caa77afd7a7210af8b52f1c2`; every listed digest matched its committed bytes. Additional rows cover the amendment and changed implementation artifacts.

| Input | SHA256 |
| --- | --- |
| backend/app/core/request_drain.py | `c7fe26900c42fe7e05927711bd92465a87f4f35a3fea078c18bd0833e0f77cbe` |
| backend/app/db/session.py | `6e6d91433b5109e2f85dafe742ba4dbf84fa6fb47ca5c93873aa6b99ec7dae51` |
| backend/app/main.py | `a6d437b89857681ade541afdff27ae92d63db8928a4f1375ef9e3aa63e3aa6e0` |
| docker-compose.dev.yml | `799f932e77cc3d0f3d6b602c59a7a544828d2515a60ad47fe782898012d06471` |
| docker-compose.prod.yml | `528dd69c282ea05ff034b958d6cefc9f155d0b0cbdf086203c8ab07032b5f883` |
| docker-compose.yml | `1835ed3f66f94a78e5bf7ec5399026752a7c99b284a84f546fe2b51a85d56e4d` |
| docs/features/supero-stack-upgrade-u7/plan-validation.yaml | `55a5596bd7c31fb33eb98c778642c0907a35703558514bc73c0e64be2488ad48` |
| docs/features/supero-stack-upgrade-u7/plan.md | `ed75862b91261983d73beb974bcd9bbc39fd205def19c728d8a008c77c963073` |
| docs/features/supero-stack-upgrade-u7/runbook.md | `e3677c18cbe416a4d126346045304181e0008b00d6261e3e9a89b7fa4ec6cbf9` |
| docs/features/supero-stack-upgrade-u7/spec.md | `926d1058ab4b4994b30c8f801c8b99bf88820a35af6f5707b11b3fc7dd5d5722` |
| postgres/start-verified.sh | `56974bf778c8a91135ee3066f20942349ac64f4c6665f776760cd704be79bc26` |
| scripts/postgres-drain.sh | `f52a0b1f854b7c2502897470cb475819c7746a4788cd15b269055df5e2fb1f65` |
| scripts/u0_baseline.py | `62f3eda77c2cfbeeebf96d4a0b4b4030a565159da05d4ac03281ad5ef634f896` |
| scripts/u0_negative.py | `64e9e8b716de8c240c07f69e9d1baa66084a6fdc6e72a6586e203fa6b7baf1d6` |
| scripts/u6_rehearsal.py | `d93e0579ce2fbdeb66c9a119eb55b78fd069186174536af62e7621c492d13285` |
| scripts/u7_checks.py | `905e69f76f1090b9d88b465b88bf86002d160eba236a524895f5cee1f7800c1c` |
| scripts/u7_drain_checks.py | `832d31fdd192def77166370aaede7c665cd5709d5bf66ebb7d9d79baedc800b7` |
| scripts/u7_stack.py | `28720f4237251811a0d0c4baaf5909b826dbc88bc33c2c8dd97a1f4572e0efbe` |

## Re-review of the corrected PostgreSQL supervisor and rehearsal

**Approved for static implementation review. No outstanding static findings.** Session `/root/plan_review` evaluated `7b40fe3efc1ee29ba4d79599ffea4f1b71bfbf0e`, tree `4afe8037f418b59a128f98a4432591f12a9d230d`, against the U7 contracts and the three preceding findings.

1. The U6 data rehearsal now resolves both reviewed scripts from each overlay, checks the wrapper and project identity, and mounts both scripts into its owned test container. It supplies a distinct private coordination tmpfs, the configured stop signal, and the generated test host, DB and credentials. A valid restart waits for authenticated readiness publication, then exercises a real application transaction and the retired bootstrap-login refusal. The old invalid receipt, crossed identity, revocation and stale digest cases remain. A complete independent U6 data replay on this revision is required for runtime qualification.
2. During pre-ready shutdown the supervisor repeatedly signals the direct child. A guard/entrypoint shell receives TERM and a process that has become postgres receives INT, covering the transition before the postmaster installs its own handler. Once already ready, the coordinator still withdraws acceptance, acquires the exclusive lock, delivers fast shutdown, and reaps the child. The no-network control substitutes a startup shell that ignores INT and announces when it is running; normal Docker stop must finish within its eight-second grace, with the container stopped, a nonzero exit other than 137, and no OOM kill.
3. The supervisor compares device and inode of the coordination directory with both PostgreSQL volume roots before creating or removing anything. Both crossed controls map the same fresh directory to two locations. The test requires the expected startup refusal and verifies the original directory is empty afterward.

The production HTTP admission and transaction-holding middleware are unchanged from the preceding static inspection. This re-review used Git objects, the committed fixture definitions and the raw hash manifest only. It did not run Docker, PostgreSQL, pytest or the startup controls. The actual U6 restore, two U7 overlay controls, exact timings, issued signals, request/row counts and cleanup belong to independent runtime verification.

The 14 entries in the supplied manifest all matched the committed bytes. Manifest SHA256 is `bc83351d9626dc44abd9657e3b60fa8670d57abfa35f7f1a87c3798115229e9f`. Additional rows identify reviewed documentation.

| Input | SHA256 |
| --- | --- |
| backend/app/core/request_drain.py | `c7fe26900c42fe7e05927711bd92465a87f4f35a3fea078c18bd0833e0f77cbe` |
| backend/app/db/session.py | `6e6d91433b5109e2f85dafe742ba4dbf84fa6fb47ca5c93873aa6b99ec7dae51` |
| backend/app/main.py | `a6d437b89857681ade541afdff27ae92d63db8928a4f1375ef9e3aa63e3aa6e0` |
| docker-compose.dev.yml | `799f932e77cc3d0f3d6b602c59a7a544828d2515a60ad47fe782898012d06471` |
| docker-compose.prod.yml | `528dd69c282ea05ff034b958d6cefc9f155d0b0cbdf086203c8ab07032b5f883` |
| docker-compose.yml | `1835ed3f66f94a78e5bf7ec5399026752a7c99b284a84f546fe2b51a85d56e4d` |
| docs/features/supero-stack-upgrade-u7/g0-review.md | `d374220a8025e7ed718732d799cc424ae58c30564dd0564152a88ba2b638407d` |
| docs/features/supero-stack-upgrade-u7/plan.md | `ed75862b91261983d73beb974bcd9bbc39fd205def19c728d8a008c77c963073` |
| docs/features/supero-stack-upgrade-u7/spec.md | `926d1058ab4b4994b30c8f801c8b99bf88820a35af6f5707b11b3fc7dd5d5722` |
| postgres/start-verified.sh | `56974bf778c8a91135ee3066f20942349ac64f4c6665f776760cd704be79bc26` |
| scripts/postgres-drain.sh | `dd76195e03bc152da7cd1e4333eadfff36ee3cf3d57b3d14fc26b2506c33d647` |
| scripts/u0_baseline.py | `62f3eda77c2cfbeeebf96d4a0b4b4030a565159da05d4ac03281ad5ef634f896` |
| scripts/u0_negative.py | `64e9e8b716de8c240c07f69e9d1baa66084a6fdc6e72a6586e203fa6b7baf1d6` |
| scripts/u6_rehearsal.py | `f85e515212cf0d9a6ce45ad3c5c51e8af1125bf0e0cef331147656873a02f2bf` |
| scripts/u7_checks.py | `56a19ab0a496e26cf43dfd933924042df6ce07a540a9272eff0a6bfb0b5533ab` |
| scripts/u7_drain_checks.py | `59a7351be80fb92da6de995f661d1d21ffa6b026a64998eb189f04a21d12f68b` |
| scripts/u7_stack.py | `28720f4237251811a0d0c4baaf5909b826dbc88bc33c2c8dd97a1f4572e0efbe` |
