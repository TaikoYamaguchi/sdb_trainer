# Independent review of isolated backout observations

Session /root/clear_correction reviewed 13cf69c828e6764ba9d7c60ec8072013ff1de45c against 694ba8f3a9f865b833fd3266c1a2309936cb77d0. PASS for the correction only. Score 100/100. No findings, deductions or scoped blockers.

- Integrity 40/40. All four changed files, 56 isolated members and 81 candidate members matched the manifests and scratch files. Verified intended account sources and identical tests, lock and lint inputs in both projections.
- Behavior 40/40. The combined predecessor failures at lines 129 and 146 differ from the isolated expiry failure at 150, where retry incorrectly returned null. Candidate recovery passed. All 26 processes gave exactly one visible, unskipped outcome. Candidate passed 13. Predecessor had ten assertion failures, two errors and one pass.
- Limits 20/20. The correction preserves failure history and distinguishes synthetic from physical G4. Read-only Git, projection, archive and event review without another Flutter run, hosted review, device or provider access. U9 remains withheld.

| Artifact | SHA-256 |
| --- | --- |
| correction.sha256 | 91b6db6e045c19c698b0656aef894481d98e2144c7d056b8cbc217b28b8455f7 |
| isolated.tar.gz | 2fa9fe0810f122e2f0a81833ac747f2356635cfa208a1872373e8e8835cb9bbc |
| isolated-members.json | 60cad60bcc3e9534d0677ff83c17ff3a6cc94d94697830e40da8f03477dfd2ca |
| control5 | 1bd188f5d554d5f023a283af881a43fcc97fdefbfe86c6bdcf4df917df818a7c |
| candidate5 | b5823f533f5001e5b3ab98a94941f4c97f57f30b93c604809ca5092aeead14d3 |
