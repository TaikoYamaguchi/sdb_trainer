# Independent HTTPX published-release compatibility evidence review

Reviewer `/root/playspec_independent_review`, separate from author/editor `/root`. Fixed input commit `b37cf171c14078750ee4814692e66e4db9c01e90` in `/Users/chanwook.lee/PJ/sdb_trainer-issue-5`. Review is evidence/readiness only; no implementation or spec/plan exception adoption. An active worker continues to own U0. No repository/task/queue artifact was edited.

## Verdict and severity-ordered findings

1. **BLOCKED strict all-latest graph:** published Firebase Admin 7.8.0 declares the unconditional requirement `httpx[http2]==0.28.1`; direct latest HTTPX 0.29.0 cannot satisfy it. Independent fresh official metadata and wheel metadata establish this contradiction. The committed strict pip build fails ResolutionImpossible at exactly this pair. This review did not rebuild or rerun that failed install, and does not relabel it a pass.
2. **Qualification limit:** HTTPX 0.28.1 is a published, non-yanked, non-prerelease version accepted by Requires-Python >=3.8 and required by the latest published Firebase SDK. Its PyPI classifiers stop at Python 3.12 and show Development Status 4/Beta; no Python 3.15 vendor test/support commitment or LTS promise is established. Independent Python 3.15.2 installation-metadata/pip-check evidence establishes dependency compatibility on the observed linux/arm64 image, not HTTP/API/runtime qualification.

**APPROVED as sufficient dependency-compatibility evidence for an explicit, bounded U0/U1 published-release choice of HTTPX 0.28.1 with Firebase Admin 7.8.0 and the other 25 latest direct pins.** This is readiness for the author to propose and independently review formal exception/spec/plan artifacts, not owner approval, a new owner-only permission requirement, adoption of an exception, an all-latest success, G1/API success, U0 completion or final/PR approval. The existing baseline already pins/resolves HTTPX 0.28.1, so this candidate retains that version rather than silently claiming HTTPX was upgraded. Keep latest 0.29.0 explicitly blocked; the strict U9 whole-latest objective remains blocked/pending until supported published dependencies can satisfy it. Upstream SDK HEAD is diagnostic evidence only and must not enter the published-release choice.

## Official availability, hashes and package provenance

Fresh independent PyPI JSON requests completed at 2026-12-06T08:22:12Z. All 26 direct target versions from the strict Dockerfile match current PyPI latest and are non-yanked. The compatible image preserves 25 of them exactly and resolves HTTPX 0.28.1 for the SDK pin. Official exact-version raw metadata hashes match the committed package-audit entries for both HTTPX versions:

| Official metadata | SHA256 | Observation |
|---|---|---|
| https://pypi.org/pypi/httpx/0.28.1/json | d0094038aa98955687867227cf32fc640f2ea0644a505d7741a1e1b77b751038 | non-yanked, >=3.8, BSD-3-Clause, PyPI vulnerabilities empty |
| https://pypi.org/pypi/httpx/0.29.0/json | 46de13fee15f4b35077382828b8a1f4eda038946f703ee0b4615679f3ce197ef | latest, non-yanked, >=3.10, BSD-3-Clause, vulnerabilities empty |
| https://pypi.org/pypi/firebase-admin/7.8.0/json | b60c408300d2c97d36aa2130f6185a04a36f34554dc5c5dbc23b2975eb4fceed | latest, >=3.10, exact HTTPX HTTP/2 pin, Apache-2.0, vulnerabilities empty |

Downloaded only the public HTTPX 0.28.1 and Firebase Admin 7.8.0 wheels, verified complete archive SHA256 against official PyPI metadata, and inspected ZIP metadata/license entries without installing or executing them:

| Wheel | Archive SHA256 | METADATA SHA256 |
|---|---|---|
| httpx-0.28.1-py3-none-any.whl | d909fcccc110f8c7faf814ca82a9a4d816bc5a6dbfea25d6591d6985b8ba59ad | febb9b0f8f3e80d57c8199c304f35c4336e8581d1d18d7983c92766b82793b25 |
| firebase_admin-7.8.0-py3-none-any.whl | 1cb353371ad14c3233a2ddf86c85b665341123b6c5df73b3cb84e7def45397dc | b7d3e8a0fd201a85d3cc120b7e5449d012e2cd8eb105debba75354dcc8694476 |

HTTPX license entry SHA256 `4ec59d544f12b5f539a3a716fd321ac58ccd8030b465221f2c880200cdf28d8d`; Firebase license entry SHA256 `c71d239df91726fc519c6eb72d318ec65820627232b2f796219e87dcf35d0ab4`. These are provenance/license observations, not legal entitlement clearance.

## Independently identified image and isolated execution

Explicit Colima context inspection resolved the reviewed host-local Unix socket. Diagnostic build log exports manifest list `sha256:1c7176c84d950ecb41cad590b91ec8287a3c46c0ad96d9bbfa7610177497dbeb`, platform manifest `sha256:e237ebe196f58af803c6f0a0113432b13cc3425c80e35ab645593213121bb1f4`, config `sha256:0f0e1a7319c1cc06ff7da57b8bd47b7ed65d1b069738fcc8574be9b7fe1c2505`. Independently inspected the live manifest-list image and history; linux/arm64, PYTHON_VERSION=3.15.2, and exact diagnostic install/history steps match the fixed committed Dockerfile. Dockerfiles also match scratch originals. Image config declares no volumes; history has package installation only, no app COPY. The base is pinned to python:3.15.2@sha256:05b4c03bc012030c217aa4bcdb7bcb67f24e99701bb3ec73b365d0dd0e1f4d2d.

Executed one fresh container with:

`docker --context colima run --rm --pull never --network none --read-only --cap-drop ALL --security-opt no-new-privileges --entrypoint python sha256:1c7176c84d950ecb41cad590b91ec8287a3c46c0ad96d9bbfa7610177497dbeb -c <stdlib importlib.metadata inspection + subprocess pip check>`

Exit 0. No host mounts, published ports, forwarded credential environment, app source or DB access. It reports Python 3.15.2, 104 installed distributions and `pip check` exit 0 / `No broken requirements found.` The full installed name/version set exactly equals the 104-package committed python-diagnostic audit graph. Independently compared all direct pins: the other 25 remain exact latest versions. HTTPX 0.28.1 -> httpcore 1.0.9 -> h11 0.16.0; HTTPX's other installed dependencies include anyio 4.16.0, certifi 2026.11.20, idna 3.21; SDK's HTTP/2 extra is represented by h2 4.4.1, hpack 4.2.0, hyperframe 6.1.0. This confirms resolved metadata consistency, not imports or HTTP behavior. Author's prior build log records actual successful installation and pip-check; reviewer independently rechecked the resulting identified image without rebuilding.

## Advisory verification

The committed graph audit has no OSV IDs or PyPI advisories for the diagnostic graph. Independently submitted exact names/versions for all 104 installed PyPI distributions to https://api.osv.dev/v1/querybatch in two batches: all 104 returned no matching vulnerability records. Fresh exact HTTPX/Firebase PyPI records also have empty vulnerabilities lists. This is a time-bound database query result, not proof of no vulnerabilities or future safety. No broader security certification is asserted.

## Fixed committed evidence hashes

| Committed artifact | Raw SHA256 |
|---|---|
| python.Dockerfile | 82dd94ab465a205f273a828a04fef5d2d49da50cdbdfda93de7f702074bf43a7 |
| python-build.txt | 0d9e8f38a1dd4f0024f4a3242eec3e9699f026b9eeb576baf4fb66abec06362c |
| python-diagnostic.Dockerfile | ef5a7c964aea33282dbabe6928dfa25a2440056c5422ac2049a0e55a72102169 |
| python-diagnostic-build.txt | 58191a436066e4cdf80bd26b98b2b6e2d3b385f2955b10e3c572019ee87e180e |
| python-upstream.Dockerfile | e1557dd268711bbceec6d99dbf846cef56731ac5e62e2fae88bfeab9ca9d434a |
| python-upstream-build.txt | a07dfb6ba5cf6ac9598e4e7dd96ba1f72c0f9283da4089005ea7f4171004cf53 |
| package-audit.json | d6d98e292cd3bb18379df4d7cd6ad16299af5e526c5c65be888de2d6c1af8162 |

## Independent evidence outputs and verification limits

All new files are under `/tmp`, not repository artifacts:

| File | SHA256 |
|---|---|
| /tmp/supero-u0-httpx-official-metadata.json | 517267aa6ac8647010f13ad5e2567d6ee640d2a44599bfdbc69d2ec1eeaffb75 |
| /tmp/supero-u0-httpx-independent-image.jsonl | 296096872759a24f2c16f9ef7fffbe143e65e6d60c4eca1e113f83ec1b535651 |
| /tmp/supero-u0-httpx-osv-query.json | 9e839513d808e13713652fc6173a211e99e0a5b30d92fbeb64268cbfc8c92aa7 |
| /tmp/supero-u0-httpx-wheel-httpx.json | ae35607bd70f4abe758bcc3cb5196d1188742f1b38290917d51759f38443b6af |
| /tmp/supero-u0-httpx-wheel-firebase-admin.json | 1d546cff6ba3c80adcb5937c7446b66958fe3a566aadc0a2a98d7a4ad3d4b2fc |

Raw exact-version PyPI metadata additionally remains at `/tmp/supero-u0-httpx-httpx-0.28.1.json`, `...-httpx-0.29.0.json` and `...-firebase-admin-7.8.0.json`. The metadata summary records all 26 latest lookup URLs/hashes and public wheel URLs/hashes; image output records the complete 104-dist Requires-Dist graph. These outputs are review evidence only.

No package rebuild/install on host, app import, DB/container restart, provider/credential read, production traffic, CSV/notebook access, code/spec/plan change, queue action, gate completion, merge or deployment. Existing DB resources were not used. No independent pip-install rerun and no HTTPX API/integration/native/G1 smoke or Python 3.15 behavioral test was performed. No claim is made that unreleased upstream SDK HEAD is an acceptable published release. Formal exception artifact/spec/plan review and later phase regression/whole-latest exit conditions remain required.
