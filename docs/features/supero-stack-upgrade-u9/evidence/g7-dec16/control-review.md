# Historical image control

Independent session /root/g7_control reviewed 06020eed06c9e633e5d791fd62816ffca0fc4cc0 read-only for issue #14. Scoped PASS 99/100 (30/25/20/14/10). No open input blocker. No plan, candidate, publication or release decision.

- Critical and High, inherited. Identical 496 distinct rows (274 IDs, 6 Critical, 490 High). Of 491 Debian rows, 168 name fixes. Only one Critical does (linux-libc-dev CVE-2026-139281 at 6.12.121-1). Five Python High rows name fixes. Installed pip and its ensurepip wheel both list msgpack 1.1.2, setuptools 70.3.0 and urllib3 2.7.0. The shared layer lacks per-copy attribution. Check both copies without doubling the count.
- High, inherited. Podfile.lock cec9b228be6079458541899004d3fdf0e6a17a989780db1516741d7fa9d3db65 lines 195–199 and 380 still bind nanopb encode and decode. Neither callback nor recursion applicability is established.
- Low, testability −1. Source IDs are linked by recorded inventories and layer identity. The exports contain the ARM64 manifests and configs, without the parent indexes.

The reviewer checked all nine [members](../server-dec16/advisory-members.json) and scratch bytes, compressed blobs and 16 unique uncompressed layers, embedded requirements and unchanged backend since d3ea20b9. No network, live scanner, container, application, DB, CI or device run.

| SHA-256 | Before | After |
|---|---|---|
| Archive | 20a14967df81eb7a5dfb7c29465039691dbb995c661dc4957c1a8bcc14faa7ce | 5d6b4ac1a619963e94ed926ef0211b0b39b5f0fd62bef7a8bd361c99cbfde79a |
| Report | befff6ad00ab88d9a7ec221334c90c6fb7e5c1c8c72cf46428af2956717bab97 | 1e95a2f8313e5e0eeb5ba3fca25c4bbea2b6a3278809b015fc2d3f3151d5a861 |
| Manifest | 18a879d48fb5961084276078578564babdf8f8bacce90c08bb345b2e32c31091 | 60995b907d9b730ec184dea579909f802944873aa117bd218c944883871f1631 |
| Config | 60cf50e7b4a7eb37ce4ca1d76d234cb2243d84322c7bfc34c3b8dd61d42f2867 | 90056ded02fd3dded5b015dcd11f0282ba162bca235b8e432e38542099b6bb0e |

The archive b472c8afb71b53c38ef0e76b843547591aa894f2cfbd79a4ed91936d4d44ee7f and index 31739a5a98c2faf50d35f4cc9eac24cc3defbf3578552f7969a18057799c1df7 bind rows f4c868c8af29e4e46fc7ea941676d1f9014c28b10f03db74349367d4ef0bd39c and bindings 0dcc26e863f5d9101f6c914b528e709f6e43e8308d9c2b96573f484aebe844b9. Scanner eb265d494ade6a6a90dbd0af98b3443e4c8787bd3e2b6f2c7863d73b253a84b2 and DB 67f734782ff74ce9279c93ef3e65d550eb8b2b1f6afbc48c8e072d20d6ddf261 matched.
