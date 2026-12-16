# Clean Flutter lock resolution on December 17 KST

**The clean online command exited 0. Overall U9 qualification remains blocked.** This measures one previously missing value in [the prior comparison](../native-resolution-dec16/result.md) at revision fb0a849b1b944fce8d9f264033e4891c9ab85d54. The original qualification, review, comparisons and failures remain unchanged.

| Observation | Direct result | Evidence |
| --- | --- | --- |
| G1/resolution, locked-dart-graph, index 0 | Integer `resolution.exit = 0`, equal to the [original predicate](../mobile-current/receipt-3bef523e.json) | [Empty cache and exits](measurement.json) · [Online stdout](online.stdout) |
| Offline enforcement after online success | Exit 0 with outbound TCP denied | [Offline stdout](offline.stdout) |
| Ordered package array | Driver exit 1 after both commands and captures | [Original assertion](driver.txt) |
| Offline comparison by package name | 240 distinct records identical, 84 positions changed | [Comparison](comparison.txt) · [Replay](reconcile.py) |

## What the clean run establishes

All four G0 outputs matched the [matrix controls](../matrix-dec16/refusals.json) before execution. The parent observer recorded zero socket and Docker attempts. The host had 29,220,290,560 bytes free. The [driver](measure.py) used a private copy of [Flutter 3.50.3 and Dart 3.14.3](sdk.json), checked six tool hashes and moved 201 bundled preloads out of the SDK. It ran version setup with a separate cache and no external network. The explicit measured PUB_CACHE was absent until setup completed. Its initial directory listing was empty. Both gets used that same directory.

The U3 allowlist projected 625 tracked paths with synthetic configuration. All 628 input hashes matched before each command and after restoring the projected analysis_options.yaml. Flutter rewrote that file during each get. The tracked lint file was untouched. The manifest and lock were identical before and after both commands. The lock SHA-256 was `44747b0db4a1a98459c0e122ffc9412d056b91902634ada8620e76a1ee206ae6`.

The online sandbox allowed TCP only to the local relay. It opened 475 TLS tunnels to pub.dev:443 and refused zero requests. This count does not measure archives. Both captures verified all 233 Pub checksum receipts against the lock, the five SDK roots, local flutter_secure_storage and all 239 locked versions plus sdb_trainer 1.5.9+121. These are Pub's archive checksums. No second archive download or independent archive scan was performed.

## Why the driver failed

The last assertion compared ordered arrays. The [online](online.json.gz) and [offline](offline.json.gz) captures have different raw graph hashes. The offline graph matches [the earlier projection](../native-resolution-dec16/plugins.json). The separate comparator reproduced both original hashes in their original order. It then indexed only the top-level package array by unique name. Every field, nested list in its original order, dependency edge, checksum and relative package root matched. Duplicate and altered-edge controls failed as intended. The original driver failure remains recorded. No solve was repeated.

## Remaining decision

[Official PyPI metadata](pypi.json) still identifies [Firebase Admin 7.8.0](https://pypi.org/pypi/firebase-admin/7.8.0/json) with `httpx[http2]==0.28.1` and [HTTPX 0.29.0](https://pypi.org/pypi/httpx/json) as the latest HTTPX release at capture. Both engineering wheel digests match the runtime lock. Retain Admin 7.8.0 with HTTPX 0.28.1 for engineering. The strict pair remains incompatible. Pub also reported seven constrained updates.

The [11 checker cases](checker.txt), [six freeze cases](freeze.txt) and [driver controls](negative.txt) passed. The [actual gate](../matrix-dec16/gate.txt) returned 1 with all 18 lines unchanged. Product fingerprint remains `d2f9d9ea947231d82228c839180148b4a56cc651d0b979ff4616bdfc4eedfa7f`. The historical matrix is stale and independent qualification is pending. Keep all five native verdicts withheld, the three earlier [missing observations](../isolated-receipts-dec16/result.md), strict G1 and G3 analyzer failures, [13 blocked groups](../matrix-dec16/result.md#two-failures-and-thirteen-blocked-groups), U3 refusal and unknown earlier disposal. No release or PR.

[Commands and inverse](commands.md) · [Independent reviews](reviews.md)
