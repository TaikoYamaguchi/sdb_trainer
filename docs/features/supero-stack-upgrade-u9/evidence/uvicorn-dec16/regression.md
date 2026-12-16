# Controlled Uvicorn comparison

[Plan](plan.md) · [Registry](registry.json) · [Graph](graph.tar.gz) · [Service](service.tar.gz) · [Regression](regression.tar.gz) · [Product review](product-review.md)

The control at 09bb41d60af47affbb05bd1a5e7810ca62cdc190 and product at 54dc721fd911bc3b068bcbe5d5f832781fb34ba6 differ in three backend build inputs for this experiment. Two are the direct declaration and runtime lock. The third is the guard on their digests. Commit 4beb456207f799b01322cca9e791cfafbe5ad84d binds the resulting image to the freeze test and validator. Both Python stages remain on the same 3.15.3 slim-trixie index. The runtime lock header points to the original baseline. Use [the Uvicorn wheel record](registry.json) for the new line 101.

## Selection

The [upstream release](https://github.com/Kludex/uvicorn/releases/tag/0.58.0) was published at 10:13:47 UTC on December 16. The [PyPI wheel](https://pypi.org/project/uvicorn/0.58.0/#files) followed at 10:15:26 UTC. It declares Python >=3.11, a Python 3.15 classifier, BSD-3-Clause and the same mandatory Click and h11 requirements. It is a non-yanked py3-none-any release. The project still carries a Beta development classifier. Both wheels passed all 51 hashed RECORD entries. Neither exact-version PyPI nor OSV reported an advisory at capture.

The two clean public solves differed only in Uvicorn. All 103 selected file hashes matched the respective runtime lock. The installations comprised those distributions plus pip. Both passed pip check, 12,460 installed file hash checks and 138 native loads. The fresh 26-declaration comparison left HTTPX outstanding. Substituting 0.29.0 in the candidate returned ResolutionImpossible because Firebase Admin 7.8.0 requires 0.28.1. Keep that pair for engineering. The public freeze checked 91 direct entries and 340 OSV queries with zero returned matches. Those feeds do not clear platform advisories.

| ARM64 target | OCI manifest SHA-256 | Critical | High |
| --- | --- | ---: | ---: |
| Clean 0.57.0 runtime | a62d67a90499c1673d80e18b9353d9a4cc6549baef81a3c36ed23919f6f783ab | 0 | 61 |
| Clean 0.58.0 runtime | 8149a7eaee71b444b4fd3a49b1b6f26d8bd87ce2f90b72f307b371fc114cd6da | 0 | 61 |
| Candidate builder | 2b5499fa1ecebe6fd12c190b1f36f85f66210c80c2023e635f60d556d9a9642b | 2 | 86 |

The offline Trivy database SHA-256 was 67f734782ff74ce9279c93ef3e65d550eb8b2b1f6afbc48c8e072d20d6ddf261. The runtime row multiset matched the previous published runtime, as did the builder relative to its published predecessor. No binary package changes or advisory remediation credit. AMD64 execution and reachability remain unmeasured.

## Actual service and data

The observer installed a Python monitoring callback in the disposable layer, then executed python app/main.py with the original reload settings. On actual HTTP data reception it read the protocol object and running loop. The observer had no handler or selector override. Both images used uvicorn.protocols.http.h11_impl.H11Protocol and asyncio.unix_events._UnixSelectorEventLoop. Neither contained zttp, httptools, zuvloop or uvloop. Each received a loopback 200, then another after an increasing modification timestamp on byte-identical app/main.py. Parent 1 stayed alive as child 8 gave way to child 21 in each run. Both workers finished shutdown, each reloader exited zero and the fixtures were removed.

Each clean image passed the same 52 collected cases on each of PG12 and PG19. The entry suite and U6 suites also passed, including seven safety cases. Retain 20 warnings in the full test run, including the deprecated Starlette test client transport and UTC date handling. OpenAPI and wire captures matched on all four sides. Their SHA-256 values were e2d55932e1621b19ff58bad0a71620f327050e03803656eab84005fe2c7a18d9 and 0544db1508d2c42bf4098fa60f53283f4df95ebee56cb27971b56b56b224a9ef. The candidate suite and restore rebuilds differed in layer identity. Both matched the installed metadata, native results and Debian inventory. The network-disabled Twilio probes matched on ten route events and ten transport cases.

The CBC, GCM and current client replay covered 28 operations per database through 0.57.0 → 0.58.0 → 0.57.0. Each preserved six final rows across 11 checkpoints. Recompiling the current client from the candidate produced the same executable digest and the repeated replay passed. The separate PG12 → PG19 restore and PG12 recovery preserved the final acknowledged push attempt with three spent slots, zero lost rows and no unreconciled writes. These are synthetic observations only.
