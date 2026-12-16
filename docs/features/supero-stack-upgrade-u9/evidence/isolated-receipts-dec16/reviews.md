# Independent sessions

Author's record of separate read-only reviews. Scores apply only to the named artifacts. No reviewer approved the current qualification matrix, a release or completion of mono-spec Step 7.

## Control, scope and drivers at e84c61d39f7e69b85f0c7b32e972fe80163bb952

- `/root/control` passed the inventory, 100/100 with no deductions. High severity for interpretation, the old fingerprint is stale and the previous narrative mixed rebuilt and pinned timings. Medium severity, the process receipts directly enumerate only two services and the old comment and multipart tests lack the separate values. Verified 313 historical members, 1,904 predicates and 439 Uvicorn archive members. No runtime or CI execution.
- `/root/scope` approved [the Step 7 scope](scope.md), SHA-256 `eec2b3c0ea331f1c5bf5de3bfaf74907c490edce6936c0be84bc8ea6be9e7f5d`, 100/100 without deductions. Preserve both timing pairs, distinguish journal command inference from a captured exit and withhold private profile deletion. Static review only.
- `/root/backend_drivers` initially requested revision, 94/100. Medium finding, minus six, the PG run might implicitly pull if a local image disappeared after inspection. Initial observer `e98ab9fd9f05e37a6d74733319be90a55b450f6e34adb7b5b4b04a5f09806614` was never executed. The reviewer passed the corrected [observer](observe.py) `6218220f54aaf0fd7e64d6e26abfd6c9a980b407559a5f55ebf931115b8cef28` and [comment probe](comments.py) `b342ca378d8a89df55fee9de320bbc1fefee92a58f01ca4c94a19ec0ec549563`, 100/100. The fix enforces pull refusal and records allocations before startup. No runtime execution.
- `/root/mobile_driver` passed the same corrected observer and [mobile driver](mobile.py) `0681ab601639ffcda1fd205ee7ec8d15baf9738b527ad345f2cdda02539a3660`, 100/100 without deductions. Verified the five additive insertions, original assertions, SDK, runner, sandbox, projection and loopback restriction. Static review only.

## Measured candidate 5abeb1e5830193a42ff6b2fd1f69d5a24f998a14

`/root/candidate` passed the 14-file evidence subtree `cbdb577e3f7e3e7dd36a048324c763ea98813f8f`, 100/100 without deductions. Compared the 24 fresh values against the historical predicates, raw scratch streams and sanitized copies, the 92-entry staged context, G0, checker and freeze outcomes, fixture identity and owned cleanup receipts. No independent runtime, active resource inspection, archive reconciliation or remote review in this verdict. [Source hashes](crosswalk.json) and [mobile raw hashes](mobile.json) identify the inputs.

Final artifact, inverse, trigger and publication decisions are recorded on [issue 14](https://github.com/TaikoYamaguchi/sdb_trainer/issues/14) against exact commits. Overall qualification remains blocked.
