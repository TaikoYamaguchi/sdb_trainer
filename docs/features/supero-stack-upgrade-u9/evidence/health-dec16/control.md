# Runner control at f0f9f48e1f58e43b5c111f3147b466f5ce73da85

Independent session /root/health_control, 100/100, no deductions or blocking discrepancies. PASS for historical evidence and a distinct prospective test only. No hosted execution approved by this review.

- **High remaining risk.** [Job 153326172389](https://github.com/TaikoYamaguchi/sdb_trainer/actions/runs/49770030630/job/153326172389) attempt one on efd22acc89c63a1583ef9ea5a0f54ac8b7265a80 built the locked shell. The initial inventories took 1.94 and 0.29 seconds. After bootstatus passed in 172.05 seconds, the next inventory timed out at 97.53 seconds against a 90 second bound. Zero installs, launches or Keychain receipts. Cleanup inventory took 19.35 seconds. Shutdown, state, ownership, deletion and absence were confirmed in 52.35 seconds total. [Earlier U3 disposal](../clear-dec16/hosted.md) remains unknown. No access to old resources.
- **Medium evidence limit.** Three CPUs, 7 GiB, one-minute load 84.63 before build and 13.70 with 45,322,276,864 bytes free immediately before simulator setup. The driver recorded one snapshot at that point with no CPU idle or pressure check. Inventory responsiveness varied. No causal diagnosis and no prediction of post-boot health.
- **Reconciliation.** The reviewer compared the raw GitHub log with the fresh local copy, 12 metadata fields, five steps and 32 ordered observations including all 21 probe records with [hosted.json](../isolated-dec16/hosted.json). The fixture and workflow match efd22acc. The prior control binds 16 file hashes. Review covered logs, Git and metadata only. No new CI, device, app or backend execution.

| Input | SHA-256 |
| --- | --- |
| Raw storage log | 2425e34bdecec678d9df66cae6b61514c43c0890d709deacd713d5b2e9d76569 |
| hosted.json | ef466cf35d0ac26dd006cb99c35759884566e3562e42d091ca1193fa399cbedf |
| build.py | b4070f2702b4267932f2df6b5cf99e01934cd342c44d869579dc994c79823cb9 |
| device.py | 8a5b8b3d09efd944e157a89c8505a15c5446eae0beda990cbb6942f69388cc25 |
| supero-u9-storage.yml | 43cdbf3b9719787173b0bb3e850de91752740c41e11d257683d37b2de7d29605 |
| recovery.md | d942730bcb453754d18fdf0c2494231dd990031057e0050d9db002e0cadc150e |
| isolated-dec16/result.md | 76d19f3b12ed99aaffcc899a21545af20e9e196067dc22410e7cea20afa26179 |

The author also checked all 24 files from the previous publication manifest 1551e3b58fbaf0a6d8cf16d9f69b2cba2ce2f2836ebbb19c09ac1b3c970d36fb and the failed [base qualification](https://github.com/TaikoYamaguchi/sdb_trainer/actions/runs/49774193045/job/153340361416) log 4b91375a698d889f2a95734b6b5f2887245ed1e4d951f5ceb098f48ed166ced5. The 18 paths since PlaySpec's 03b1e26b checkpoint are the published shell and its evidence. No local changes or competing branch update observed.
