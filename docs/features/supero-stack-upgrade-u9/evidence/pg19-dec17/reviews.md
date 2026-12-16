# Independent reviews of the PG19 comparison

Author's record for issue 14, mono-spec supero-stack-upgrade-u9 Step 7, job_20261216T155045Z_e2ff74e45160. Each named session was separate from the author and read-only. No session approved a product change, qualification or release. The scope handoff u9-pg19-22f513b8.md had SHA-256 d2cdd13d7617381feed846d7b4ae8a7bd4d0db754d99f7c8f7aab855025e7eaa.

## Before measurement

The parent for all pre-execution reviews was 22f513b8dd58b722e63bf57dae4a085bda5131f5. The [SHA-256 list](results.sha256) binds the reviewed scope documents, executable versions and outcomes. The following reviews approved only their named steps with no outstanding execution blockers.

- /root/pg_inventory, 100/100. Confirmed merged predecessor and source hashes, both active pin declarations and old architecture receipts. Flagged automatic acquisition on local miss and U6's reference-dependent mount. No dynamic pull. The probe uses the PG19 mount explicitly.
- /root/pg_scope, 99/100. One point deducted because the plan identified the comparison pair indirectly. collect.py binds both complete indexes. The inspector handles opaque directories, whiteouts, links and bounded reads.
- /root/pg_fetch, 99/100. One point deducted because the collector groups duplicate layer hashes. compare.py checks size and digest on every occurrence. The reviewer also checked the private scratch directory and four G0 reference matches.
- /root/pg_inspect, 98/100 on compare.py c9b3e4071f5301ba2678a1e70754316442109d47e662a7498bbe297062acf79b. One point each for checking only new entries' ancestors and using a narrow dpkg state predicate. Before execution the author added final ancestor checks and counts of every state. The same independent session rechecked edcdf2e1c76b5f56cef4eda577d58fc2d24733983357252b8532a6092e7c2ce2, negative.py and collect.py and approved at 100/100. Verified all 46 compressed layer hashes and sizes.
- /root/pg_runtime_scope, 99/100. Independently found less free host space than the prior profile footprint. Full repin blocked. One point deducted for referring to the scanner by name. archives.py binds the binary, metadata and DB hashes and uses a private offline copy.
- /root/pg_scan, 99/100. One point deducted for the need to compare individual findings and dpkg versions separately. [Commands](commands.md) and the advisory review below cover those comparisons.
- /root/pg_db, 99/100. One point deducted for the need to check the invariant fields around the fourth write and recompute digests independently. Checked archive hashes, identity, G0, mount, ownership, rollback and teardown design. The results review below covers those invariants.

These reviews used static and local artifact inspection. They did not run the reviewed drivers or access a database, registry or Docker engine.

## Results at fd8fe44f839288c0b2baae785f4cca7762aa1d94

Both reviewers confirmed all 43 measured files against results.sha256, digest 00017a67b8b98a300f498596f0b2aeece3bfae39bd078cdb33c645f45460e791. Both reported 100/100 for their scopes with no deductions or blocking evidence findings.

- /root/pg_results reconstructed the four normalized inventories, verified 48 ordered layer identities, source listings, entrypoint and package changes. Checked G0, negative, checker and freeze outputs, the three ownership and cleanup records and capacities. Recomputed both row hashes and compared pre/post locale, ICU, grants, extension and sequence results. No independent live observation of the transient backup bytes or resource removal.
- /root/pg_advisory checked the untagged archives, scanner and DB, ordered layers, raw scans and sanitized parity, 12 removed High rows, zero additions, Debian inventories and four official fixed versions. Two Critical findings persist. Six additional rows versus the older control come from the fresh scan. No reachability decision.

Offline verification only. No DB or container reruns, fresh scans or network calls. No AMD64 execution, representative operational evidence, PG12 or joined qualification. Final publication checks and exact hosted outcomes are recorded on [issue 14](https://github.com/TaikoYamaguchi/sdb_trainer/issues/14). Overall qualification remains withheld.
