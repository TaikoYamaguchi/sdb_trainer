# Independent product review

Session /root/builder_product compared 13a9cc81b45411d12b58b2e7cc293e1b79a0b81d and product ad1c20579772b15b1830334ee8832552a624a09d with 74ab01fdb2d30dd737eb2e22d6125f9155b0eef6. Scoped PASS. Score: 100/100 (pins 30, guards 25, images 25, behavior and limits 20). No scoped defects or deductions.

Critical findings CVE-2026-143060 and CVE-2026-145924 remain against the header package. No named fixes in this database. The running kernel is unassessed. Keep the bundled setuptools 70.3.0 declaration separate from 84.2.1. Strict HTTPX 0.29.0 failed resolution.

The reviewer independently checked five ARM64 archives, manifests, configs and 53 compressed and expanded layer bindings. Original, vendor-updated and slim builders have 6/486, 5/319 and 2/86 Critical/High rows respectively. Of 442 displaced tuples, 237 correspond to absent binaries, 167 reached a named version and 38 remain at a different version. Both runtimes retain 61 High and zero Critical. All 105 Debian records and both architectures matched. AMD64 evidence covers availability only.

All three prefixes have 103 distributions and 11946 hashed files. The slim export matches the runtime. Independent extraction localized the changed psycopg2 binary to debug sections and the build ID. Its RECORD changed. All 138 loads, Tcl, procps, Pillow, libpq and tool observations agreed. Both PG12/19 receipts showed 52 identities on each revision. Six freeze tests and six network-free refusals passed. Both FROM mutations are independent. Explicit builder export reused layers of the no-cache build.

| Verified input | SHA-256 |
| --- | --- |
| product.sha256 | a6ed05d1f876710b54ab4eb9f7b01b1e36258bcaca5a40f84269472d3de1aeba |
| python-freeze.json | e327a48b3489c820ac8c2f4d2d0e64da74835adef682d56c7f5263a5020c638c |
| metrics.json | 3e6876d2020e1563ac3654b30d5be1cb88fb9bef1c2dd670c28bd0563ac4b39f |
| scan-bindings.json | 342c36be0642800fa666dd33732fb05b2055e7e051e88bf912019b4e5475bcef |
| row-delta.json | a5921042a6a9a331f41d6b6feb0c8f39583456b83aecef0307c9008a03dc4561 |
| prefix-builder.json | 485be1d0505a33bb26a4486b60045fae981239889be924d8ca877e3e42d6f4b9 |

Read-only Git and artifact review. No service, DB, application, scanner, hosted or field execution. The joined failure, remaining regression, publication and release gates were outside this verdict.
