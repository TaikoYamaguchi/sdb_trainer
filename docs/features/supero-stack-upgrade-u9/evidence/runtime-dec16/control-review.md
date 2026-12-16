# Independent runtime control

Reviewer /root/runtime_control, commit 4fa31a824d049307d304b7ce2183d8f7a8145516. PASS for isolated comparison only. No control blocker.

- Medium. The raw Compose context includes a tracked backend/.venv. The projected tar has no /app/.venv. Do not infer an unrestricted build from the projection.
- Low. The 76 observations include one successful Firebase sentinel among 58 U0 cases, plus six U6 and 12 U8 refusals. All seven U0 counters and both parent attempts were zero.
- Retain sh, cat, media markers, Uvicorn reload, Celery children, /proc/1/stat, writable /tmp, Alembic CLI and configuration, libpq and libc. U6 dump and restore use separate database images. PG17 tools alone do not verify PG19 backup.

Archive 40/40. All 57 members, 12 layer digests and decompressed DiffIDs matched. 324 rows across 105 IDs include 319 High and five Critical. The -dev subset has 113 High and three Critical. All 323 Debian rows matched dpkg. One Python finding lists bundled setuptools 70.3.0. Source and ABI 20/20 for 104 METADATA hashes (103 plus pip 26.3) and psycopg2 binary. G0 20/20 for six bound inputs. Caller boundaries 19/20, one point deducted for raw context disparity. Total 99/100.

| Input | SHA-256 |
| --- | --- |
| g7-dec16 advisory.tar.gz | f2e67d5881051a9a1f77ba1dc1482a43f226f983daa74a42c50628b9c877c63e |
| advisory-members.json | 07339f3635dd13660df5faa56364db45907f2ed1a1c46eb873b847880f564b40 |
| python-freeze.json | ced90b5b944c3ae2c69ca2ff4fb1260076f2af25c95c7b2256dc858c746c8a2f |
| ARM64 archive | 8e84997d6e04743358c88f8d5434e43d26f5bcd5c47ffa651f996c46f70db30d |
| Manifest | 948a485f5030250266a66ca374c7d2616b27ada6bcc070d09e78364b135f42f9 |
| Config | 7a3b02b12f12f4af1943f4e69330c02b349b0ca4a431e6c8e93245be4a59962e |
| Report | 08fc885ee0f8bcb2bc0d6abc53e208c3c813febb1807bb0a5540296d19341d6e |
| Scanner | eb265d494ade6a6a90dbd0af98b3443e4c8787bd3e2b6f2c7863d73b253a84b2 |
| DB | 67f734782ff74ce9279c93ef3e65d550eb8b2b1f6afbc48c8e072d20d6ddf261 |
| Observer | 5fa63b14da5256bda4dd6e7eadc79033a2011340c6fc5a68ca528f8d9729ac8c |
| Observations | 69263104ff6235ca2d7aa4a4b9e6709d15840fb6215c2469ef2fc2b1f4c24442 |

Read-only Git, shell and Python checks. No independent Docker, scanner, application, DB or live execution. Dynamic use, plan, candidate and release gates remain open.
