# Published fixture and local evidence

Independent session /root/health_local checked 50b9ddb9749ece7a92850bd51b38a87d91193d6f against f0f9f48e1f58e43b5c111f3147b466f5ce73da85. No evidence defects. PASS for publication and receipt integrity, 100/100 without deductions.

**Release blocker.** [Qualification job 153349487826](https://github.com/TaikoYamaguchi/sdb_trainer/actions/runs/49776824708/job/153349487826) failed. The [receipt](qualification.json) SHA-256 b2c8062b61737a6d017eb594750b7de48f07cf9f7c2946f1341885b9a1b8a58b matches raw log f1f9da167e1dd17f01a9ccdd42aff077b488a95f99f9229f9fbfbe89cd49e7e8, five steps and 21 observations. The two G0 summaries cover 76 refusals. Eleven checker tests passed. All 18 decision lines agree with local and prior results, including G1 and G3 failures and 13 blocked groups.

- Publication 30/30. Remote ref, master ancestry, three commits and seven published blobs match Git, disk and [candidate manifest](candidate.sha256) 00a1adada8d84f2e19f5ceec9c34c89b1b68ce960060455556be2daac6ba2c3f.
- Offline and rollback 30/30. [Offline evidence](offline.json) e2f31c03d0368d6c736fee0cdf5f6d5e56bdb324ccee404d333bb41a0bc5a1f4 matches seven raw receipts, 48 distinct cases and 8/51/9 input hashes. The saved inverse index matches tree 78ea0ea95c7e964b87eb74d46e0e3afa3f899012. The supplemental privacy receipt reported empty stderr.
- CI 25/25 and boundaries 15/15. This review checked recorded evidence and GitHub. No live tests, CI triggers, device access, backend or storage job review. Native outcomes, prior U3 disposal and field qualification remain separate.
