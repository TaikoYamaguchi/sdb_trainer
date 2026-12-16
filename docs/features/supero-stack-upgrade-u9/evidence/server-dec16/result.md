# Server package comparison on December 16

The four pins resolved together. The synthetic API comparisons found no new contract differences. Release qualification remains blocked. [Plan](plan.md) · [Preflight](control-review.md) · [Candidate review](candidate-review.md)

## Build and dependency checks

The control is 8f4345c30f2b21a7ddc7b6c9ee688993379da8b1. Product d3ea20b942d97c08b9847e5cb79b41762aed6518 changes four of 26 pins. Reader 9a3a2666d2d863df473817a74e191755ff8f0138 binds the [installed receipt](python-freeze.json) to SHA-256 471be2d6ed450cbc71b693c677f5f50aaf8ef4f8efc09f5a6920ce6d9b60f1b4. The mobile and service declarations are unchanged.

| Distribution | Previous | Applied | License | Explicit Python 3.15 classifier |
|---|---|---|---|---|
| FastAPI | 0.168.0 | 0.168.1 | MIT | Yes |
| Uvicorn | 0.56.0 | 0.57.0 | BSD-3-Clause | Yes |
| redis | 8.2.0 | 8.2.1 | MIT | Yes |
| Twilio | 9.14.0 | 9.14.1 | MIT | No |

The [control archive](control.tar.gz) contains registry.py, solve.py, declarations, logs and raw reports. Both isolated pip solves on Linux ARM64 Python 3.15.2 selected 103 installs. Only these four direct packages differ. Each image includes pip 26.2.2 and passes pip check. Against the cached control, the clean rebuild also advances google-api-core, google-auth, google-cloud-core, google-resumable-media, grpcio, grpcio-status, multidict and urllib3. The strict trial exited 1 with a zero-byte report because Firebase Admin 7.8.0 requires HTTPX 0.28.1. Keep that combination for engineering. G1 all-latest fails.

The [graph records](graph.tar.gz) and [member hashes](graph-members.json) cover 117 versions and 2,192 published archives (3,016,337,089 bytes). All three images matched their installed file digests and 103 selected wheel payloads. psycopg2 2.9.13 used the source archive. The rebuild and installed extensions matched in eight ELF sections, architecture and needed libraries. Full binary hashes differ. The normal reader compared 91 direct entries and returned no advisory match in 340 exact OSV queries. The separate PyPI union query and seven upstream advisory inventories are included. Both published FastAPI ranges end below the versions tested. Both whole images yielded five Critical and 492 High rows using the December 12 database. Applicability and remediation remain open. The first database refresh timed out.

## Behavioral checks

The [regression records](regression.tar.gz) and [member hashes](regression-members.json) retain the drivers, images, checks and raw observations. The control archive supplies the earlier driver inputs. Each arm uses preconnection checks, a projected synthetic JWT, disabled SMS and isolated generated databases. The 76 checks include a disabled Firebase sentinel. Each of the three images passed the same 52 tests on PG12 and PG19, including seven safety cases. The ordinary entry passed 52 per revision with 20 warnings. The four captures per contract match exactly. Both migration suites retained ten refusal cases.

The live previous → candidate → previous transition includes real Uvicorn startup, version checks, historical CBC and GCM workout clients and a current client compiled against the published lock. Each engine retained 28 observations, eleven SQL snapshots and six final rows through edits, backout and subsequent writes. The inverse of the complete patch through the reader, checked with a separate Git index, restored the predecessor tree 4e0fe93dd049d137b0bc43323002069949a3510f. PG19 restore and native PG12 recovery retained the acknowledged marker and all writes. Candidate timings were 19.459 s from write fence to verified CRUD, 43.495 s to normal forward service, 9.261 s through PG12 recovery CRUD and 16.104 s through reconciliation. These synthetic timings leave operational G5 blocked.

The SMS route probe extracted the two route bodies and lookup function, mirrored the two SDK calls with synthetic identifiers, and injected a recorder under network isolation. The original logs and parsed JSON are separate. Missing account returned 401 with no send. Approval returned 200 with one lookup. Pending verification returned **500** with no lookup on all three images. Invalid input at the SDK boundary, refusal and timeout also returned 500. The non-null User response contract remains a separate application issue. A second probe kept Twilio's synchronous transport and recorded the prepared HTTP requests at the requests adapter. Both operations made one attempt each for 201, 400, 429, 503 and timeout on all images, with identical forms and adapter retry count zero. The SDK warned that services is deprecated. No live delivery, web UI or real provider assurance is inferred.

## Commands and limits

Run only inside the synthetic projection described in [the control review](control-review.md), with the reviewed local Colima Unix socket. The archived drivers contain the exact subprocess arguments. The control and candidate have separate directories. The helpers expect the recorded scratch layout under PJ.

- Public sources and graph checks used python3 -B with registry.py, solve.py, official.py, all-archives.py, prior-sources.py, distributions.py, rebuild.py, payload.py, image-advisories.py, scanner-bind.py and checks.py, plus bash inspect.sh. The solve used python -m pip --isolated install --dry-run --ignore-installed --no-cache-dir --disable-pip-version-check --index-url https://pypi.org/simple --report=/tmp/report.json -r /dev/stdin.
- Reader commands were python3 -B scripts/tests/test_u9_freeze.py -v, python3 -B current.py 9a3a2666d2d863df473817a74e191755ff8f0138 and python3 -B refusal.py. The last two exercise python3 -B scripts/u9_freeze.py. Four local tests passed. The real entry rejected six missing, stale or inconsistent cases with exit 1 before remote calls.
- Before database access run python3 -B scripts/u6_rehearsal.py negative and python3 -B scripts/u8_rehearsal.py negative. Also ran python3 -B negative_members.py and python3 -B negative-after.py. Used python3 -B member-suites.py control before, python3 -B clean.py control clean-before, python3 -B member-suites.py candidate after, bash scripts/test.sh -vv --tb=short, python3 -B scripts/u6_rehearsal.py suite and python3 -B scripts/u6_rehearsal.py data. Inventory command was python3 -B freeze-image.py installed-ARM IMAGE REVISION PROJECTION for before, clean and after.
- Client commands used python3 -B client.py WORK DART and python3 -B transition.py PROJECTION SCRATCH d3ea20b942d97c08b9847e5cb79b41762aed6518. SMS commands used bash sms.sh before, bash sms.sh clean after and bash transport.sh before clean after.
- No npm project exists. No mobile rebuild, live SMS, OAuth/FCM, physical-device or signing run, operational DB access, staging traffic, auxiliary data processing, release, merge or deployment. The G3 analyzer still has 194 infos on the unchanged mobile product. Earlier failures and open field requirements stand.
