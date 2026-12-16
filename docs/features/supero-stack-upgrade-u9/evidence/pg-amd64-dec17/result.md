# PostgreSQL 19 on emulated Linux AMD64

**Keep the current pin.** The rebuild removed 12 High findings from the matched AMD64 scans and preserved a new write through logical backout. Two Critical findings remain. This isolated comparison leaves G5 operations, G7 and U9 qualification open.

## Image and scanner evidence

The [scope](scope.md) starts from e1883d8651bff1dca9051993011a7aef31042b7d. The [binding](scan/bindings.json) records both immutable index → child → config chains, ordered layer IDs, archive and raw report hashes, source revisions, scanner inputs and per-run capacity. The AMD64 child changed from 3fb624f6 to daf0de86. Both reconstructions matched the prior [full normalized inventories](../pg19-dec17/out/) and [source captures](../pg19-dec17/source/inputs.sha256). Each had 12 layers, 10,470 entries, 148 installed packages and 47 extension controls. Nine Debian packages changed. Neither the version tag nor the registry was queried again.

The same offline Trivy executable and December 16 01:11 UTC database scanned both archives. The [scanner log](scan/run.txt) retains its cross-vendor severity warning.

| Linux AMD64 | Critical | High | Distinct IDs | Debian 13.8 rows | gosu rows |
| --- | ---: | ---: | ---: | ---: | ---: |
| [Control](scan/old.json.gz) | 2 | 104 | 51 | 80 | 26 |
| [Rebuild](scan/new.json.gz) | 2 | 92 | 47 | 68 | 26 |

The comparison counts repeated rows by ecosystem, ID, severity, package, installed version and fixed version. Zero additions. Each removed row matches the installed replacement version on AMD64. The four glibc, six OpenSSL and two zstd rows match the [previous Debian comparison](../pg19-dec17/result.md#installed-packages-and-advisories) for CVE-2026-136270, CVE-2026-107494, CVE-2026-124709 and CVE-2026-124851. Both scans still report CVE-2026-6653 in libxml2 and CVE-2025-68121 in the Go standard library v1.24.6 inside gosu. This cutoff and severity filter cannot establish present-day advisory coverage or exploitability.

## Synthetic restore and backout

Colima reported Linux aarch64 with the x86_64 QEMU handler enabled. All three servers reported x86_64-pc-linux-gnu, Debian amd64 and PostgreSQL 19.0-2.pgdg13+1. These are emulated observations. Readiness includes verification overhead and cannot estimate native latency or RTO.

| Fresh owned cluster | Ready in seconds | Outcome |
| --- | ---: | --- |
| [Control](db/control.json) | 6.571 | Created three rows and a zstd custom dump. Identity 3 and ICU order 1,3,2. |
| [Rebuild](db/rebuild.json) | 6.522 | Restored the initial state, inserted ID 4 and read the committed values. Dumped the new state. |
| [Original image](db/backout.json) | 6.510 | Restored all four rows with the [same checksum](db/run.txt), sequence 4 and ICU order 4,1,3,2. |

Each observation matched the corresponding earlier ARM64 state, including UTF8, C collation and ctype, ICU 153.128, archive mode off, pgcrypto 1.4, hstore 1.8, pg_trgm 1.6 and plpgsql 1.0. The reader could select and lacked INSERT privilege. Each fixture had one internal network member, zero published ports and a distinct labelled volume at /var/lib/postgresql. All three teardown checks confirmed absence. No existing resources were removed.

## What remains

The backout preflight reported 22,299,928 KiB free on the host, below the prior joined profile footprint of 27,488,760 KiB. The [full rehearsal and repin prerequisites](../pg19-dec17/result.md#re-entry) still apply. Use a separately reviewed change plan and a fresh runner with sufficient storage. Operational G5 also requires representative size and workload, extensions, permissions and approved loss, recovery and write-interruption limits. Four generated records do not exercise PG12 migration, power loss, application compatibility or representative recovery.

The [checker](checker.txt) passed 11/11 and [freeze](freeze.txt) 6/6 with no skips. The [unchanged gate](gate.txt) exited 1. Fingerprint d2f9d9ea947231d82228c839180148b4a56cc651d0b979ff4616bdfc4eedfa7f still differs from the historical matrix. Strict G1, G3 analysis, all 13 blocked groups and independent qualification remain unresolved. Preserve Admin 7.8.0 with HTTPX 0.28.1 for engineering, five withheld native verdicts, U3 refusal and unknown earlier simulator disposal. No qualification, waiver or PR.

[Commands and inverse](commands.md) · [Measured hashes](results.sha256) · [Independent reviews](reviews.md)
