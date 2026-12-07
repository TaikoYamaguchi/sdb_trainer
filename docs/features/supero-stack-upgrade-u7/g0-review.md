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
