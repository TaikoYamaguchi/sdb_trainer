# Independent U7 final branch review

**Approved for draft PR preparation.** Independent session `/root/branch_review` reviewed issue #12 at `bb6bc2011c73075b087933664691c7da270abac8`, tree `494364c43fabab726e3de825f59c8f359bcb5e43`. GitHub confirmed U6 PR #22 merged to master at `4aa8afd20351362ce2c3f636977f9c01d5471cc8`. That revision is the current origin/master base and an ancestor of the reviewed head. I read the phase 9 safe_refactor prompt and compared the full branch against that base. No open U7 development finding requires a code change. The phase specifies no numeric score.

## Findings in severity order

1. **Previous high-severity HTTP 500 resolved within the qualified planned-stop window.** The PostgreSQL supervisor owns the accepting marker and the backend holds a shared file lock through transaction cleanup. The supervisor withdraws admission, drains existing holders and signals fast shutdown. It reopens admission after an authenticated TCP query. The middleware waits before creating a session. Both independently captured overlays returned 206 for the in-flight and queued requests, changed postmaster identity and committed exactly two view increments. Dev and prod drained in 12.55s and 12.49s respectively. On deliberate extended closure, the external clients received 503 at 50.04s and 50.09s. Each run recorded an unchanged counter, an available exclusive lock and zero idle-in-transaction sessions before and after. [Runtime evidence](evidence/independent-runtime-7b40fe3e.json)
2. **Startup, storage and access checks passed.** The supervisor establishes distinct storage identities before writing, stops a pre-ready child, and runs the actual U6 verified guard. A delayed startup child exited 143, and both deliberately crossed directories remained empty. Both raw U6 receipts record the verified dev and prod application reads and committed writes, refused restore cases and a successful native rollback. Nginx resolves the current backend address and retains the original request URI, public redirects and body ceiling. The corrected raw service runs transferred 51,380,224 bytes, rejected the oversized request with 413 and compared the uploaded bytes after backend replacement. pgAdmin requires its admitted store, limits published access to loopback, and accepted the authenticated test-database connection again after container replacement. The probes checked actual browser endpoints and rejected anonymous and incorrect-password management requests. [U6 evidence review](u6-regression-review.md)
3. **Scope and verification limits.** Phase 9 changed only result.md since the last PlaySpec safe point. The product and fixture sources exactly match the tested revision `7b40fe3efc1ee29ba4d79599ffea4f1b71bfbf0e`. Their service boundaries and ownership checks already correspond to the approved plan. Further source refactoring has no identified correctness or maintenance benefit for this gate. Verification covers synthetic local Linux ARM64 services and ordinary bounded Compose restarts. Production CPU, data, credentials, recovery objectives, long or forced outages and end-to-end ELK ingestion remain outside this qualification. Operational G5 is tracked in #14. The published head and target branch still require their own PR review.

## Verification and exact inputs

I rechecked all fourteen G0 manifest entries, the product diff from the tested revision, shell syntax of the changed service startup scripts and build wrapper, and the branch diff with its existing CRLF convention. The corrected dev/prod result and observations files matched their retained digests. I also checked both raw U6 admission receipts and the phase 8 suite transcript. The recorded suite passed 51 tests with 20 warnings. This branch review reused those executions on identical code. I started no container and accessed no operational environment. The ignored PlaySpec and private fixture directories have no tracked entries.

| Reviewed input | SHA256 |
| --- | --- |
| Full Git binary diff against origin/master | 2f852f4c8c9e6387f0849c0b15bbe2403fbc1b3fc97593b15ea536a9836318a0 |
| Specification | 926d1058ab4b4994b30c8f801c8b99bf88820a35af6f5707b11b3fc7dd5d5722 |
| Plan | ed75862b91261983d73beb974bcd9bbc39fd205def19c728d8a008c77c963073 |
| Result | 8c8227b9d0ae9b1a3b7b41be5ec141e8af894c349fc98e1ff2c2029d78d6cd41 |
| Corrected runtime evidence | 529a54f7a355c56c2d199ac2cda13d06e0441d00d60a2f9a0ca87500373f22e8 |
| Raw dev and prod results, respectively | 8877f36b8679324bfd87bec9fe6c02158b381ddb5d9ac5172c2520dda3ee2e80 / 5a16ce7df37cc77283d3f544e49e55de948e9efbccabc8b7bed693c98b7ab443 |
| Independent and author U6 receipts, respectively | ec4734b8c3b92b00801c309aeedad34e9ad4af82938120942419d8d9bd426791 / cd44b7944f79aab3178c7a2a22b0f17f0735055de69a80e356b66ca1d33e1e3a |
| G0 manifest | bc83351d9626dc44abd9657e3b60fa8670d57abfa35f7f1a87c3798115229e9f |
| Full phase 8 suite transcript | e8f0f7045fcb7e107947bc81f601f714c934156aacf81ef57a06e19259c112fd |
| Independent focused review | 8d91f8abad691dbd74e88cc13448f5845fa411985d16d40a9634879b7f48c305 |
