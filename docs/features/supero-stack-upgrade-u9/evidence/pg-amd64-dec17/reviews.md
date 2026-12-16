# Independent review record

Author’s record of read-only sessions for job_20261216T161914Z_d784944f2b46, supero-stack-upgrade-u9 Step 7. Parent e1883d8651bff1dca9051993011a7aef31042b7d. AMD64 handoff SHA-256 ef723ab51a1cc09ae5640db60b9710b823cc6879056c4046cb2c2695a1ab7198. See [file digests](results.sha256) for each reviewed input. Each verdict covers only its named scope. No approval for a product change, qualification or release.

## Before execution

- /root/amd_control approved static control integrity, 100/100. Checked the merged plans, 48 previous publication paths, 43 measured files, eight source captures, six Git object IDs, both indexes, AMD64 children, configs and 24 ordered compressed and expanded hashes. No deductions. The previous driver uses ARM64 and an index for the control.
- /root/amd_plan approved [the comparison scope](scope.md), 100/100. No deductions. Highlighted the reference-dependent mount at scripts/u6_rehearsal.py. The probe explicitly sets /var/lib/postgresql for both AMD64 children.
- /root/amd_scan approved [the offline driver](measure.py), 99/100. Verified G0 references, private scratch, the scanner and frozen DB, ordered input, capacity and platform checks. One point deducted because the driver rejects empty reports without requiring both ecosystems. [Separate target checks](commands.md) identified Debian 13.8 and usr/local/bin/gosu in both reports.
- /root/amd_runtime approved [runtime.py](runtime.py), [negative.py](negative.py) and the [binding](scan/bindings.json), 99/100. Independently checked both untagged archives, ordered layers, G0, private networks, ownership, explicit platform, backout and absence checks. One point deducted because U6 Docker subprocesses have no individual timeout. The elapsed startup bound is checked after readiness. A hung command could delay teardown. No timeout or gate change.

These sessions performed static checks and local hashing. They did not operate the daemon, access a database or execute the drivers. No open execution blockers in these reviews.

## Measured results

The [16-file manifest](results.sha256) has SHA-256 8584bb9aa9f2330853373366a0c3ab487f04a5c503434d8f031f7ff109e200f6 at 8c9256a28a3da23970080cab49967d50aa7e449d. Both reviews below approved only the evidence described, 100/100 each with no deductions or blocking findings.

- /root/amd_advisory reviewed the capture against the implementation parent. Verified the binding 85ae1a75f562665e1734d2f50b24a20f0c83683ea8f288c9e1af6d61408a044f, both raw reports and their sanitized copies, scanner log and inputs. Recomputed both target inventories, 12 removed High rows, four affected IDs, zero additions and both residual Critical findings. No applicability verdict.
- /root/amd_results independently checked the measured commit, all manifest entries, G0 controls, eight identity refusals, checker and freeze cases, execution mode, capacity, three distinct owners, isolation and recorded cleanup. Recomputed the two row checksums and compared all four observations with the previous oracles. The new write and sequence 4 survived restore.

Offline reviews could not directly witness transient dumps or teardown. Neither session reran Docker or the scanner. Native performance, operational recovery and overall qualification remain open. Final evidence, inverse, trigger and remote checks are tracked on [issue 14](https://github.com/TaikoYamaguchi/sdb_trainer/issues/14).
