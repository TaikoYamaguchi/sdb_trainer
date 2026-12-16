# Independent regression evidence review

Read-only session `/root/runtime_evidence` returned NEEDS CORRECTION on ea65f8bb3775a083c3c2b63ee660581446b9d6f4. The score was 95/100. Evidence integrity scored 22/25, advisory and freeze 25/25, PG and API 25/25, recovery and limits 23/25.

1. Medium. The printed wire digest was truncated to 61 characters. All four captures and runtime-checks.json establish the corrected 64-character value.
2. Low. The nested kill exit 127 was attributed to the overlay. The aggregate exit was 1. The [replay](replay.tar.gz) preserves the original worker log.
3. Low. The client's unchanged inputs supported reuse but the protocol required a fresh compile. The author rebuilt and replayed both engines for re-review.

The reviewer matched all 176 members to scratch and indices, 54 layers and DiffIDs, 61 retained and 263 absent runtime findings, six Critical builder findings, 52 tests per engine, 28 operations, eleven cutoffs, six rows and recovery measurements. No live rerun. Worker, joined, load and publication reviews are separate. No release approval.

| Original file | SHA-256 |
| --- | --- |
| result.md | 70ea3dadce0dc7baa6ec1079ef99285aefb4f9b04d235a6aa0313ea177cd6d5b |
| product-review.md | b073c7235ee40ce9becf90106d8b40b6224992c544f61fcfb54ff50800cd0037 |
| graph.tar.gz | 8505137ad346896eaff0a95e077fb712f500b4e65302b7401101e1b5fa462a0d |
| regression.tar.gz | 3781b57a59d0f37539e71b9f2466ad10818208ffec64d06229497e6bea2299d8 |
| rejected.tar.gz | 5ecd14bdc8a05b7626910aacfd4298c6e6368efed599050a27a0fa89399edaf2 |
