# Uvicorn 0.58.0 integration decision

**U9 qualification remains withheld.** The current engineering comparison uses the verified 0.58.0 wheel on Python 3.15.3. Firebase Admin 7.8.0 still pins HTTPX 0.28.1. The strict 0.29.0 solve failed. No workflow, application code, service options, mobile inputs or database migration changed.

[Control](control-review.md) · [Plan](plan.md) · [Step 5 review](plan-review.json) · [Product hashes](product.sha256) · [Product review](product-review.md) · [Commands and exclusions](commands.md) · [Backout](../../recovery.md)

## Comparison

The [service and database results](regression.md) cover 09bb41d60af47affbb05bd1a5e7810ca62cdc190 and 54dc721fd911bc3b068bcbe5d5f832781fb34ba6 with the [new freeze](python-freeze.json) at 4beb456207f799b01322cca9e791cfafbe5ad84d. All 103 locked selections passed hash verification. Only Uvicorn changed. Both real service children used h11 and asyncio before and after reload. [Independent regression review](regression-review.md)

The [worker results](workers.md) include 33 expanded intents, 73 requests and 37 receiver acceptances. Keep the observed duplicate and missed outcomes under the U5 decision. [Independent worker review](worker-review.md)

## Joined stack

The [two runs](joined.tar.gz) used different owned projects and staged input SHA-256 db33c9c0d6da3d75acbe44bd715dc8b7ed725065ace6aa79a189ab2e6be7cd4a. Both exercised the original waits, legacy restore through Elasticsearch 8.14.3, the 8.19.26 bridge, target 9.5.7 and rollback. Both recorded one HTTP 404 with transport exit zero in each of legacy, target and admitted stages. Counts were four legacy events, 14 target, 14 after rollback and 15 visible after admission. All six invalid admission variants were rejected. Each journey stored one workout row, read it through the API with status 200, located it in search and verified the comment detail. History, comment and mention each used one send slot and had one receiver acceptance.

The ordinary rebuild reached nine healthy services in 47.297 seconds. For the archive replay, the pinned driver verified the scanned ARM64 manifest 8149a7eaee71b444b4fd3a49b1b6f26d8bd87ce2f90b72f307b371fc114cd6da, its config, nine layers and 104 installed distributions. Both live backend and worker used this manifest. All nine services were healthy in 45.002 seconds on the internal network, without published ports or elevated privilege. Each run checked cleanup and stopped the private VM. [Joined hashes](joined-members.json) · [Supplementary checks](drivers.tar.gz) · [Driver hashes](drivers-members.json)

## Matched synthetic traffic

The private engine ran one arm at a time against the measured archives, with the same two generated rows on PostgreSQL 19, CPU and memory limits, route sequence and client schedule. Two clients each issued 200 requests at 10 per second with 50 warmups per client. Apply nearest-rank p95 and compare the candidate with the control. Block above a 10% increase or a 0.1 percentage point error rate increase. Retain the individual pairs and pooled results. [Raw samples](load.tar.gz) · [Load hashes](load-members.json)

| Leg | Version | Measured | Errors | p95 ms |
| --- | --- | ---: | ---: | ---: |
| A1 | 0.57.0 | 300 | 0 | 20.342 |
| B1 | 0.58.0 | 300 | 0 | 21.147 |
| B2 | 0.58.0 | 300 | 0 | 21.536 |
| A2 | 0.57.0 | 300 | 0 | 21.073 |

The candidate was slower in both pairs, by 3.957% and 2.197%. Pooled p95 rose from 20.466 to 21.263 ms (+3.894%). Both arms had zero errors in 600 measured requests, a 0.0 percentage point change. No warmup errors. Peak dispatch lag was 18.097 ms. All legs preserved both rows and no other containers ran on the private engine. Teardown verified the empty engine and the VM stopped. This sample met the thresholds. Preserve the [prior measurements](../builder-dec16/integration.md) separately. Representative staging remains blocked.

## Remaining requirements

The freeze and gate test suites passed six and 11 tests. The actual local qualification command exited 1 with a changed candidate, independent overall qualification pending, G1 strict resolution and G3 analyzer failures and 13 blocked groups. The previous analyzer recorded 194 infos. The 61 original Flutter tests remain historical. No new mobile checks ran. Native storage remains unmeasured and prior U3 disposal remains unconfirmed.

Keep the runtime and builder findings, mobile notices and all operational decisions open. Require signed iOS, both physical upgrade cohorts, clear/logout/retry and identity evidence, authorized OAuth and push provider tests, representative recovery with DB scale, extensions, privileges and approved RPO, RTO and maximum interruption, advisory disposition, old-client operational backout, operational checklist, representative load and auxiliary pins and synthetic regression or evidence of nonuse with explicit exclusion. No waiver, PR while failing, merge, release or deployment.
