# Independent control review

Session /root/cache_control reviewed 0fde616371ffbc6e64ccd42d58d64f3aa0c961d6 read-only. Control PASS, 100/100, no deductions. No build, device, CI, field, product, Step 5 or release approval.

**High, pre-existing publication blocker.** U3 workflow lines 9 and 123–136 reach unconditional creation in clear-dec16/simulator.py. Recovery lines 13 and 19 prohibit it. Require hard failure before creation, preserving builds and all three checks, no environment bypass or isolated trigger. Historical disposal is unknown.

No control defects. Recomputed 628 projection hashes, tracked lint and lock, 74 unique passing identities, 194 infos, G0 64+12 and 11 checker results. Qualification retains G1/G3 failures and 13 blocked groups. Independently fetched both metadata endpoints and all six archives. No retractions, nine library files identical, MIT and SDK constraints unchanged. Only runtime range change was material_ui ^1.3.0 to ^1.2.0, retaining 1.14.0. Confirmed three changes among 239 entries and independently queried both 233-package OSV sets with no matches. Seven constrained versions remain.

| Input | SHA-256 |
| --- | --- |
| control/receipt.json | 482cdb11c088be5942511a1a336d18c0aa643f160151149907a881297495e06b |
| control/occurrences.json | e779e5bc78d9a3a360416adfe72bc43e964e77845ec5421173b6b840109eceff |
| package-archives.json | 671794f64db2cd7f6188aa6a7b4558d5b92db32a58914a157a5abb589f5c9f76 |
| registry.json | a037d8150507edba447dd0ec867cafe1a5dc9aee8f47007511a90b5fee1b339f |
| trial lock | 44747b0db4a1a98459c0e122ffc9412d056b91902634ada8620e76a1ee206ae6 |
