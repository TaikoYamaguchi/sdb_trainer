# Independent worker evidence review

Reviewer `/root/runtime_workers` returned NEEDS CORRECTION on 67b45c882dec9450d4e0bccc6f0638c302005db5 relative to a6618512e732bb47d04f2ad1371a22fd43d9910e. The single low finding was an incorrect basic intent count of 11. The raw matrix has 12, four per producer. Mention 12 recorded kill_yes followed by ok. The 25 requests and 13 accepts were correct. The author corrected the count for re-review.

- Archive and binding 25/25. All 205 worker and 33 driver members matched scratch and indices. Ten live runners matched the measured image, contexts, 103 pins, six checks and cleanup.
- G6 samples and slots 28/30. Two points deducted for the count. All 33 expanded intents, 73 requests, 73 slots, 37 accepts, 99 duplicate acknowledgements and the 363.175782 ms interval were verified. Retry spacing, exhaustion and zero pending counts matched.
- Overlays 25/25. Both process overlays and four crash cases matched recovery, upload, receiver and teardown evidence.
- Rollback and limits 20/20. The inverse paths, original tests, full archive, manifest, Redis backout and legacy handoff matched.

Total 98/100. Read-only Git, shell, Python, archive and scratch inspection without live services, DB or external writes. Joined, performance, publication and operational qualification are separate.

| Input | SHA-256 |
| --- | --- |
| workers.md | e79acd6aac01346f0822d7b505b92146bdae4c22733b09beb1cbb689e734a364 |
| workers.tar.gz | c580de6186fd47583707dafa40c1bfc4095225bed4af48ea3f6152c323d1f829 |
| workers-members.json | dc8ebff009a15aec530e60deb4b29dae27d86b3e707ca425d4ccafc4154a9383 |
| drivers.tar.gz | 79c6bbfe906d5579028f6f508dd2e6ef097d9fd6a243eab5d95a5f4023425112 |
| drivers-members.json | b4060c8788ef49f92e45f3feda374607972c8e5417344c3ba1e4f3f441011000 |
| recovery.md | 69745e83b2b192fa4ccf7b4f23d768a288ad2d58a4d03752ce1b42f68bafd9f2 |
| replay-review.md | 4faaf982578cce1a1bd55c7ad4da8ccd1533aab1e0bdb79f8b4f7c8f182d6261 |
