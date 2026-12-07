# U7 independent pre-execution G0 review

Session `/root/g0_review` reviewed issue #12 at `148e8a8e712e660931649b4b472552fa9b9925fc`, tree `5e7e21b0a54dcc9f0d25c80bb95f99fa43250dc9`. **Approved for bounded fixture execution.** The approved paths are the isolated pytest runner and the six-service fixture start and owned cleanup, with assertions enabled and the same local endpoint check and fresh `u6.prepare(directory)` used by `u7_stack.main`. The prepared sanitized image is the only allowed backend/worker image. Application probes added after this revision require their own review.

## Findings and limits

No blocking findings on the reviewed execution path. A direct Python caller has to retain the prelude from `main`. The lower-level `Fixture.start` method alone does not run the DSN negatives or check the Colima context. If an initial Compose create or resource-identity check fails partway, preserve the partially allocated resources, retain the generated local model to identify their names, and inspect exact labels and mounts before cleanup.

The backend suite provisions its own fresh PG19 cluster. Its teardown can drop the synthetic application's tables. The service rehearsal uses a different cluster and a separate admission volume. Neither fixture can receive its database URI from the caller's shell environment on this path. The actual endpoints, health results, credential handling, probe code, runtime mounts and successful cleanup under both overlay policies remain to be established by the runtime phase.

## Evidence

- The independent executions of `PYTHONDONTWRITEBYTECODE=1 python3 scripts/u0_negative.py` and `PYTHONDONTWRITEBYTECODE=1 python3 scripts/u6_rehearsal.py negative` passed. All 58 original cases reported zero counters for engine creation, DBAPI connect, create, drop, app.main, credential read and provider access. The six additional U6 checks also passed. The real application and pytest were never imported.
- `docker context inspect colima` reported the expected host-local Unix socket. The G0 runner strips incoming Docker/Compose and application environment overrides and checks the endpoint before operations. `u6.prepare` stages the allowlisted application sources and synthetic key, removes credentials and replaces the SMS backend. The PG bootstrap verifies a fresh isolated network, allowed host/database, pinned image and owned volume before exercising the application DB path.
- I independently rendered base+dev and base+prod with the frozen v5.8.1 plugin and an empty env file. An in-memory invocation of the real `Fixture.render` transformation used a harmless tracked path for the read-only TLS placeholder. I stubbed file writing and the final Compose call so this check allocated no files or resources. Each model had six services, seven distinct run-scoped volume names, one internal network, zero published ports and read-only allowlisted host binds. The dev backend source bind was absent from the executable model. Runtime `compose create` precedes mount/owner/DSN inspection and then service start. The pgAdmin bootstrap uses an owned store, a generated credential file and network mode none. Ordinary cleanup verifies members, labels and volume identities before removal.
- The source checks and renders did not start services, access a database, execute pytest or contact a production endpoint.

| Reviewed input | Raw SHA256 |
| --- | --- |
| scripts/u7_stack.py | 1b3aeb7221c414bfb84605ff9d07ae6291f69aaacf61f489f4881f6ca517bb67 |
| scripts/u6_rehearsal.py | cf46a002d20fdd22c485072af30e467f8de3a862b27596831377da962251a2b3 |
| scripts/u0_baseline.py | 62f3eda77c2cfbeeebf96d4a0b4b4030a565159da05d4ac03281ad5ef634f896 |
| scripts/u0_negative.py | 64e9e8b716de8c240c07f69e9d1baa66084a6fdc6e72a6586e203fa6b7baf1d6 |
| backend/test_safety.py | b6d6fb123e11dd28c62363d29e29a90a3f5efa347ca7b5ae56514e400c439978 |
| backend/conftest.py | e046edc70f87e6e177862524c92ff641fe7f189180fdef4e1cf5c6d8f45f8dac |
| U7 spec.md | 707e4f60378f4fae7afd2d64a1dc319c8ba9729c8cddf24a32fdaf5780a33609 |
| U7 plan.md | 26d4cccbf32ff311deda3abc497580f7b0028d7260da4ce2bf59fed1061612cd |

## Runtime probe review

Session `/root/g0_review` reviewed `9295466dd236216bad0c971b73f2618f60c0df4c`, tree `756c0642fb3256fa6d291c90a41dbc4449d51f1b`. **Approved for the two local synthetic overlay rehearsals, including the new probes and owned cleanup. No G0 ownership blocker.** The same assertions, endpoint, fresh `u6.prepare` and sanitized-image conditions apply.

| Reviewed input | Raw SHA256 |
| --- | --- |
| scripts/u7_stack.py | f6b1464fb1abf1ebaf0959cc3baef5661676d21f090e444a5626e56c22843db3 |
| scripts/u7_checks.py | 77b9899356f4d859c6366b8e09885876f42b63633b5f96d5c15c111a458e75da |
| evidence/client.py | 2772e39aabf652e2e469eed3ef98d8041e912e7c02b0f81e324be3a6f77432f0 |
| evidence/proxy_upstream.py | 4b6ccb4b2c7397849f44476237846c49ce5ecbaaadcabfabb6da7d947f0f6eb9 |

The stack change checks the exact case-sensitive schema table. The new probes start by verifying the owned fixture. SQL executes on the inspected PG container using the generated host and database. Requests use the internal proxy and pgAdmin service names. The client applies the guarded DSN check and disables environment proxies. The registration points at the generated database, and SQL predicates use an integer ID. The changed-address observer attaches only to the project's internal network, publishes no ports, has no mounts and receives its own ID and owner label. Startup refusals run with networking disabled and use read-only fixture storage or tracked configuration. TLS keys and pgAdmin credentials used here are synthetic.

One execution limit matters for failure recovery. Between removal and recreation of the backend, `Fixture.verify()` cannot find all six services. If observer probing fails in this interval, the normal cleanup check will stop and preserve the resources. Inspect the saved isolated model and exact resource identities before any targeted recovery. The pgAdmin HTTP response formats, DNS replacement timing, secret-marker sweep, service startup and behavioral assertions need runtime evidence. This re-review inspected source and hashes only.

## Authenticated image and pgAdmin form probes

Session `/root/g0_review` reviewed commit `1e74920319b2e6a8990c3728afc13c6f61b2284a`, tree `071de368bba531cbef53a4b46148c426707eec73`. **Approved within the existing fixture boundary, with no G0 blockers.** Raw SHA256s are `1df1b1a705f31ba6d17299eec2ff8fbe65b0a182ccf81845adf8e5558e294ad3` for scripts/u7_checks.py and `48624ec9f71887da81cb9a5e3c2fbf41e375cfa48804311a92b3ea2feecb7b58` for evidence/client.py. Stack and observer hashes match the previous review.

The pgAdmin probe verifies the returned form action against its fixed relative login path, then uses the internal origin, generated credentials and current session CSRF token. The image probe creates a run-scoped synthetic user and PNG, obtains a JWT from the isolated backend, then exercises the authenticated upload. The product stores an absolute image reference. The probe extracts its numeric ID and fetches from the fixture Nginx URL, keeping every request inside the internal network. The API routes use the guarded DB session and the admitted image store. Source and raw bytes were checked without running services. Login success, resized dimensions, content hashes and persistence after replacement remain runtime observations.

## Retry and backlog revision

Session `/root/g0_review` reviewed commit `4d1831e83010cd14330bbbf4d1e5261014c69e1c`, tree `0b525fc8627f251f4ecdc2e9ad95f45a1b773201`. **Needs revision. One high-severity G0 finding blocks database execution of this revision.**

The new SQLAlchemy connection listener selects its guarded path by reading `SUPERO_TEST_MODE` on every attempt. If the flag is lost after a test engine has been initialized, the listener switches to the raw DBAPI. The previous test-mode engine installed a permanent guarded listener. I exercised the exact listener body with a counting DBAPI stub and no real database: after validating a synthetic test target and removing the flag, the raw connector was called once. Bind the test-engine connection policy when constructing the engine and apply the full guard on each connection attempt, including retries. Cover a lost-mode call using a zero-effect stub.

`PYTHONDONTWRITEBYTECODE=1 python3 scripts/u6_rehearsal.py negative` passed its 58 plus six cases; these test startup rejection and argument checks, leaving the new listener transition uncovered. The isolated model qualifies the product PGHOST and replaces it with the token-specific service name. Bootstrap checks only its own generated credential in its own container logs. The stock SQLite store is mounted read-only for a stopped snapshot; mutations are confined to a separate copy under the private fixture directory. The U5 backlog producer and hook both require the fixture DSN and inject five synthetic example tasks into the owned broker. The reconfigured worker receives the reviewed hook in its writable container layer and the previously inspected mounts and network. The redirect probe compares Location without sending a request to the returned URL. No other G0 blockers found. Timing, pgAdmin configuration behavior, and restart/error rates require runtime verification after a corrected review.

| Reviewed input | Raw SHA256 |
| --- | --- |
| scripts/u7_stack.py | 0c1c43f7e60cc21959bc8627884d10b5dee0b1196338844c04828c5290bbd70f |
| scripts/u7_checks.py | 2cc20c1bc481ffc639db3dd5597f63f13135544605372e3d0afffda21e3be4a6 |
| evidence/client.py | cb212b8668b82dab1150fa27ebc58a61d44083eb21be04c328eaa75b87d2adcd |
| backend/app/db/session.py | c7113cfe28647f077642820b671d42a7a055377dffd09dceede8f219a0c947b3 |
| U5 evidence/independent/sitecustomize.py | 26915b1c289be3f7f50dd471584d75bfd096e1beebd1a4bbe96a71dc25e37a6f |

## Guard correction and qualification

Session `/root/g0_review` reviewed `ba5bdb199e659c7188d7b3d6af87eb759245a79e`, tree `bc837d7df2d1f48d6c75d1b79907eccaa4957836`. **Approved for the bounded standalone backend suite and both local six-service rehearsals. The lost-mode finding is resolved; no G0 blockers remain.**

I independently executed the reviewed policy assignment and connection-listener body with a counting DBAPI stub. Starting with a valid fixture identity, then clearing the mode, raised `UnsafeTestTarget` with zero raw connector calls. This engine now retains its guarded policy and rechecks the target every time it opens a connection. The new regression test exercises the same behavior on the actual engine in the guarded backend suite. I also ran `PYTHONDONTWRITEBYTECODE=1 python3 scripts/u6_rehearsal.py negative`; all 58 original and six U6 cases passed.

The Docker subprocess change sends immediate EOF for calls without input and passes supplied fixture bytes through intact. The worker probe waits for an additional acknowledgement on the inspected fixture worker. The image probe reads the same internal user's profile and records a digest of its image reference. This review used static inspection and offline sentinel execution only. Runtime recovery, effective service health and request continuity still require the rehearsals.

| Reviewed input | Raw SHA256 |
| --- | --- |
| backend/app/db/session.py | 6e6d91433b5109e2f85dafe742ba4dbf84fa6fb47ca5c93873aa6b99ec7dae51 |
| backend/app/tests/test_u0_safety.py | e627b046f7513a7f44935f12a393f70a396434e85b5ab0bc95cc86e70cdc0b58 |
| scripts/u6_rehearsal.py | d93e0579ce2fbdeb66c9a119eb55b78fd069186174536af62e7621c492d13285 |
| scripts/u7_stack.py | 0c1c43f7e60cc21959bc8627884d10b5dee0b1196338844c04828c5290bbd70f |
| scripts/u7_checks.py | 230acf4b9bac2d1dfecaccf63397897ee020df663f5d9a0ae519eed42085f43d |
| evidence/client.py | 1f609fa445cf303cc603c6077ab88138e44a51087c31616addbb7114b1a8f744 |

## Coordinated restart and admission timeout

Session `/root/g0_review` reviewed `0a115c1b736f3535307f7a5b271023c447ebf413`, tree `bdb1c9d40f281b44d2dfb4b9c14c20050fa772da`. **Approved for the local standalone backend suite and isolated dev/prod rehearsals. No unresolved G0 finding.** The 13-entry raw-source manifest SHA256 is `b5676ff3c61ef657c3bd9a88327811a365d4f6f6caa77afd7a7210af8b52f1c2`. Every entry matched the registered worktree and its Git revision. The additional middleware entrypoint backend/app/main.py matches Git at SHA256 `a6d437b89857681ade541afdff27ae92d63db8928a4f1375ef9e3aa63e3aa6e0`.

| Changed boundary | Raw SHA256 |
| --- | --- |
| backend/app/core/request_drain.py | c7fe26900c42fe7e05927711bd92465a87f4f35a3fea078c18bd0833e0f77cbe |
| docker-compose.yml | 1835ed3f66f94a78e5bf7ec5399026752a7c99b284a84f546fe2b51a85d56e4d |
| scripts/postgres-drain.sh | f52a0b1f854b7c2502897470cb475819c7746a4788cd15b269055df5e2fb1f65 |
| scripts/u7_drain_checks.py | 832d31fdd192def77166370aaede7c665cd5709d5bf66ebb7d9d79baedc800b7 |
| scripts/u7_stack.py | 28720f4237251811a0d0c4baaf5909b826dbc88bc33c2c8dd97a1f4572e0efbe |
| scripts/u7_checks.py | 905e69f76f1090b9d88b465b88bf86002d160eba236a524895f5cee1f7800c1c |

The render checks both project identities and remaps their coordination volume to a fresh token-scoped fixture volume. The backend mounts it read-only. The writer checks the project marker and volume mount, launches the checked PG19 admission script as a direct child and addresses only that child when forwarding the shutdown signal. Readiness SQL uses the earlier qualified, generated PGHOST/database. The request middleware holds an inode lock around ordinary transactional dispatch and performs no independent DB routing. The lock probe verifies its DB target before importing the engine and uses the returned synthetic media row's integer ID. Marker mutation and restoration use the inspected fixture PG container and its owned drain volume. Both HTTP probes target fixture Nginx. The unchanged DB guard continues to apply on each connection attempt.

`PYTHONDONTWRITEBYTECODE=1 python3 scripts/u6_rehearsal.py negative` passed 58 plus six preconnection checks. This review did not start services, collect pytest, import the app, connect to a DB or test the timing windows. A separate compatibility observation was reported to the author. Historical `u6_rehearsal.py data` selects the current Compose entrypoint in check_admission but its manual container assembly currently mounts only the pre-U7 admission executable; the new drain executable and its inputs must be accounted for when reproducing that path.

## Admission wrapper replay and pre-ready controls

Session `/root/g0_review` reviewed commit `7b40fe3efc1ee29ba4d79599ffea4f1b71bfbf0e`, tree `4afe8037f418b59a128f98a4432591f12a9d230d`. **Approved for U6 data and U7 dev, prod and standalone pytest in the qualified local fixtures. No unresolved G0 blocker.** All 14 source files matched manifest SHA256 `bc83351d9626dc44abd9657e3b60fa8670d57abfa35f7f1a87c3798115229e9f`.

| Revised boundary | Raw SHA256 |
| --- | --- |
| scripts/u6_rehearsal.py | f85e515212cf0d9a6ce45ad3c5c51e8af1125bf0e0cef331147656873a02f2bf |
| scripts/postgres-drain.sh | dd76195e03bc152da7cd1e4333eadfff36ee3cf3d57b3d14fc26b2506c33d647 |
| scripts/u7_checks.py | 56a19ab0a496e26cf43dfd933924042df6ce07a540a9272eff0a6bfb0b5533ab |
| scripts/u7_drain_checks.py | 59a7351be80fb92da6de995f661d1d21ffa6b026a64998eb189f04a21d12f68b |

U6 data runs its preconnection checks and prepares its sanitized runner before creating the synthetic source and separate restore/rollback clusters. Its manual candidate container now selects the actual resolved entrypoint, checks both script sources, mounts them read-only, supplies its allocated alias, database and fixture credentials, and provides a separate coordination tmpfs. The existing admitted cluster volume, independent approval volume and owner checks remain in place. Waiting for the authenticated startup marker qualifies the intended path, pending the actual restore replay.

The U7 pre-ready control has network mode none, three fresh tmpfs mount points and a slow synthetic child. Its stop and cleanup target the returned container ID. The crossed-mount controls bind a newly created directory under the private run directory and expect it to remain empty. The supervisor compares the coordination, data and admission directory identities before writing a marker. During pre-ready cancellation it signals the child it launched. I ran `bash -n scripts/postgres-drain.sh` and `PYTHONDONTWRITEBYTECODE=1 python3 scripts/u6_rehearsal.py negative`; shell syntax and all 64 preconnection checks passed. This review executed no DB, container, application or pytest operation. Runtime signal timing, restored data and request continuity remain separate checks.
