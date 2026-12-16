# PostgreSQL, API, client and backout checks

[Regression evidence](regression.tar.gz) · [Member digests](regression-members.json) · [Product review](product-review.md)

Each allowlisted projection from 74ab01fd and ad1c2057 passed 58 U0 cases plus six U6 and twelve U8 refusals. The observer recorded no parent socket or Docker attempts. Positive probes on both PostgreSQL versions confirmed DDL targets, zero credential reads and zero provider calls.

Both clean images collected and passed the same 52 identities on PostgreSQL 12 and 19 with pip check passing. The separate entry, U6 suite and data runs passed on both revisions. The U6 checks cover fixture safety, migration layouts, schema, CRUD and wire contracts. Four captures per contract matched byte for byte. The API SHA-256 is e2d55932e1621b19ff58bad0a71620f327050e03803656eab84005fe2c7a18d9 and wire SHA-256 is 0544db1508d2c42bf4098fa60f53283f4df95ebee56cb27971b56b56b224a9ef. Offline Twilio transport and ten route cases matched, including the existing userFindVerify pending HTTP 500 and refusal and timeout errors. No live SMS.

All control runs match the clean control layers. The candidate entry matches the clean candidate layers. Candidate suite and data builds differ in layer positions 5, 7 and 8, counted from zero. They have their own IDs. Their staged context matches 23db02890dd38ca2e8cb3d2b3e4295325f2e598d9dacf9c1ae506abbacf5d0fb. Separate rebuild probes matched all 133 Debian records, vendor observations, installed Python metadata and RECORD hashes, psycopg2 ELF sections and native results including 138 loads. No identical image claim for these rebuilds.

The transition ran once with the prior client binary and again with a freshly compiled current client at ad1c2057. SHA-256 c92aed8e72a88522242eb6a27b53bf6e952809efaa56a63333076d8359a93c06 matched. Each PG engine exercised historical CBC, GCM and current clients through the two measured Uvicorn images in old/new/old order. Each run reconciled 28 operations across 11 cutoffs and six final rows. These Dart clients use synthetic platform and storage adapters.

Both restore rehearsals kept the source offline during the two restores, fenced ordinary writers at three boundaries and found no unreconciled rows. These local times cannot establish operational recovery targets.

| Synthetic observation in seconds | Control | Candidate |
| --- | ---: | ---: |
| Snapshot recovery | 5.700 | 5.764 |
| Last acknowledgement to verified PG19 | 13.970 | 14.947 |
| Write fence to verified CRUD | 13.915 | 14.901 |
| PG12 recovery through CRUD | 6.683 | 6.913 |
