# Independent G4 candidate review

Session /root/clear_candidate reviewed 201a4ebb11976b3f8fdeb006b0b0e30eeff1ea74 against f0ef04e09ab55bbea29f7b6fdc9f76c0957592d1. PASS for scoped CI, 100/100. No blocking, medium or low findings. No deductions. All six file digests matched the product manifest, and the tested projection matched all three Flutter files.

- Correctness 30/30. Account writes use the same platform queue. Each targeted deletion checks the revoked marker. Recovery confirms absence and ownership before success.
- Contracts 25/25. Android, API, keys, storage options and settings remain intact. The UI fixture exercises actual cold restore and retry.
- Failure handling 20/20. Checks cover lost acknowledgements, no-ops, persistent failure, stale generations and activation barriers. The inverse recovered tree b726fa0c4f161e618b2e928462c629a10d1bd382.
- Testability 15/15. Machine logs matched 61 originals and 13 additions without skips plus five fresh processes. The predecessor produced ten failures, two errors and one pass for its existing generation protection. Default analysis exited 1 on both with the same 194 occurrences.
- Scope 10/10. U3 stages exact Git inputs after existing checks. The probe verifies an empty store, seeds generated values, restarts and deletes only its fresh simulator.

Read-only review of code, workflow and observations without independent rerun. The queue is per isolate and cannot protect arbitrary external writers. Supplements were in progress. Hosted, simulator, physical G4, provider and other qualification evidence are separate. No PR or release approval.

| File | SHA-256 |
| --- | --- |
| product.sha256 | 7b0a5ca4c75979f00ea2f06a101fce407a14be5b25905e3051ca8f09fabd50dd |
| candidate/receipt.json | 01a05a417b78072f6bb02c8d5ba89ff65bf03016caeb7ac3931ebf4cbc604a68 |
| candidate/logs/tests | a39012b3b87babb399729aa73d295ad1730e7f49cf0fefba80fd49057f2548ae |
| candidate/logs/cold | 166bb316c2643f05aa977874273eb81e1b436755124e31bccacb8e0142c6c89d |
| candidate/occurrences.json | e779e5bc78d9a3a360416adfe72bc43e964e77845ec5421173b6b840109eceff |
| focus3 | 89fde9cd4190fc3edb2be1b8d947d0e5c4a6feef55f991eedf5aa5d298831c8e |
| backout-tests | 9df490eca8400b95e7051c6c034cdb68b04268bcd24ddddaa3a7bb3de727dc46 |
