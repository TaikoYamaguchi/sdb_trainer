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
