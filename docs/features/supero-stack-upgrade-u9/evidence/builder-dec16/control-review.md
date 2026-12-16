# Independent historical control

Session /root/builder_control reviewed 74ab01fdb2d30dd737eb2e22d6125f9155b0eef6. PASS for the control only. Score: 100/100 (integrity 40, inventory 30, controls 20, limits 10). No control defects or deductions.

Critical exposure remains. Of six Critical and 486 High builder rows (270 IDs), only one Critical names a fix. Two other Linux header rows, libxml2, libxml2-dev and openssh-client remain Critical without a scanner fix. The 168 Debian fix rows comprise 163 Linux header rows, four glibc binaries and libunbound8. The setuptools 70.3.0 declaration in pip and ensurepip is distinct from the locked build tool 84.2.1. Runtime has 61 High rows across 21 IDs and zero Critical.

All 62 runtime-dec16 graph members matched scratch/u9-runtime-6ff6b2-r2. Both ARM64 manifests, configs, 21 compressed and expanded layer bindings, installed versions, nine product hashes and requirements matched. SHA-256 values follow.

| Item | Digest |
| --- | --- |
| graph.tar.gz | 8505137ad346896eaff0a95e077fb712f500b4e65302b7401101e1b5fa462a0d |
| graph-members.json | f2db0346754896b158199820b656b270b9a92d6cf1fcfbadccb88cb7599bff2c |
| builder report | a9a8755a7b5accdd87015747337378c37cc7f5944479f85a0a7f595da92e7c18 |
| builder OCI | a0cc9f5a1091105bdd99d576fbf49934953f0e795e353e9f48e0605c7cb4dbcb |
| runtime report | d11424723807d124015366e926f22ef041f80a75b8548599957bb1f2ac2d0988 |
| runtime OCI | 442855fd875fbbc008c7ab7d453f558f75a964e18756d4560eb49877aac0d522 |
| scanner | eb265d494ade6a6a90dbd0af98b3443e4c8787bd3e2b6f2c7863d73b253a84b2 |
| database | 67f734782ff74ce9279c93ef3e65d550eb8b2b1f6afbc48c8e072d20d6ddf261 |
| control-negatives.json | 445e2e4493273b853a9fbf416a70871d3e274043ed26355bf8a6459a0b0c52d4 |
| negative-control.py | ffa416eea1a98f1f9c4516f68cd6bfabec5ca7f616e1ef4bf4cd751b18ce45d8 |

Six source hashes bound. All 58 U0 cases passed with zero effect counters, including expected Firebase non-rejection, plus six U6 and twelve U8 refusals. Parent audit recorded no socket or Docker attempts. Read-only Git and artifact review. No fresh scanner, registry, Docker, DB, CI or field execution by reviewer. Host had 46 GiB free. Author confirmed 15 GiB free on the local Docker data volume before trials.
