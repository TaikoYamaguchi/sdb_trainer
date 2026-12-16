# Independent review of the image and package candidate

Session /root/g7_candidate reviewed 010c509c4f981a8ab4b0ee0de245a98b54c5df28 and runtime 467fa18ce45b7154d13f50827826038b4e1f396e against 06020eed06c9e633e5d791fd62816ffca0fc4cc0. Scoped PASS 99/100 (correctness 30, contracts 25, failure handling 20, testability 14, scope 10). No unresolved product blocker in this scope.

1. Critical and High release blockers remain. All five remaining Critical rows are open in Debian. Linux headers cannot establish host kernel status. Both pip vendor lists still reference setuptools 70.3.0. Missing package_index.py in the partial distribution does not establish closure. The pip 26.3.1 trial retains the same version.
2. High, inherited. Both nanopb notices are open against the 3.30910.0 encode/decode lock and upstream b7e1104502eca3a213b46303391ca4d3bc8ddec1. Flags and version ranges cannot establish schema or callback reachability. Strict HTTPX 0.29.0 conflicts with Admin 7.8.0. G3 and field requirements remain open.
3. Low, testability −1. APT index and package download receipts agree for 18 checks across 15 archives, including both PostgreSQL dependencies. Live suites may rotate these pins. Preserve the known-good image and hashes for backout.

The reviewer recomputed tuples, source mappings, blob and layer hashes, embedded requirements, pip copies and scanner inputs. All 38 new exact tuples are surviving header findings at the new version. The 168 fixed Debian rows and four changed pip rows match the vendor thresholds. The 103 solved application distributions match. Only pip changed. The two sets of 76 guard checks recorded zero parent attempts. Four runs retained all 52 cases including seven safety cases. Both Uvicorn transitions recorded Python 3.15.2 → 3.15.3 → 3.15.2, eleven SQL snapshots, six final rows and cleanup. Five freeze tests and six refusals were recorded.

Read-only Git, shell, JSON and archive inspection. No independent live scanner, network, package download, container, DB, worker, integration, load, device, provider or CI run. No publication or release approval.

| Reviewed input | SHA-256 |
|---|---|
| backend/Dockerfile | 512ab239d6666bff779c56f5c24d5cdb6b57fad037187f3bdf462216e7828597 |
| scripts/u0_baseline.py | 0e2dd695a649aaa5818ca34dcae24a7c9869da6d89f2b2e324e825ba7e32ae66 |
| scripts/u9_freeze.py | ea702681fbc88c5cc3f2a0e3a068fafaa986b386807b39118531f9ab8f6fe6ca |
| scripts/tests/test_u9_freeze.py | 23b0ba6afcda957a68b4941fc59c886098c6d3649e443ecd759376b01565c3e1 |
| python-freeze.json | ced90b5b944c3ae2c69ca2ff4fb1260076f2af25c95c7b2256dc858c746c8a2f |
| findings.json | 1beb0f34ad192dcdc3b78eea2d1a1e32671746d3cf2d9ccfb7d3b10e56ea12fc |
| comparison.json | 14397e0ba81f8323b3f6c6f067c54d4c67984b97850566a409204389e2dbb1ba |
| fresh-bindings.json | 41b10df3749f03a0bbdf6dae7126292159a971a22c1a92c57acaaeb7d9c21853 |
| after-inventory.json | 871f94f1f16b2d5be53b5a1f40b26b12f9f817652478a526ddabd11c4c6fe61f |
| Candidate archive | 8e84997d6e04743358c88f8d5434e43d26f5bcd5c47ffa651f996c46f70db30d |
| Candidate report | 08fc885ee0f8bcb2bc0d6abc53e208c3c813febb1807bb0a5540296d19341d6e |
| PG suites before | 2eae85611263ac7002c14735f4ad2ff0b74133bd819d26b999cea8382c0d2721 |
| PG suites after | f7ab238b0ea00ae12fab03343e076dcdd463c3344a31c8c046bb588024098129 |
| PG12 transition | 54cb221ef1bac3e41c22842d337163313eb0f60e432fb8197605b47a6dd53612 |
| PG19 transition | 0c5318f2ec6305134bfbebebac9a680f004d9c1142e6dce7488c29dd7a47535e |
