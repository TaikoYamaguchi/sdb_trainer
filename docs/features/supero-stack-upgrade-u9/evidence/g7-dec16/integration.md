# Integrated recovery and load on the measured image

## Nine services

The [ordinary and pinned runs](joined.tar.gz) at 467fa18ce45b7154d13f50827826038b4e1f396e used a private Linux ARM64 Colima profile, a synthetic projection and generated projects. The [member hashes](joined-members.json) bind commands and receipts. Both ran preconnection checks before the rehearsal. The ordinary build and pinned replay used identical source, three probe hashes and staged backend content. Only the second run captures all nine live image IDs.

The first pinned attempt failed before VM startup because the scratch driver generated an absolute archive path. The retained failure log and driver show the error. Correcting the path to the owned archive allowed all existing digest checks to run. The replay checked the manifest, config, 12 filesystem layers and installed inventory. Both the worker and API ran the measured manifest 948a485f5030250266a66ca374c7d2616b27ada6bcc070d09e78364b135f42f9. All nine services were healthy on one internal network without host port bindings or privileged containers. The workout, comment and mention yielded three recorded accepts matching the intended synthetic destinations. Media/search and notification probes exited 0. Target and rollback each retained 14 records. Both the joined and load profiles were empty of containers, nondefault networks and volumes before and after use. The VM was stopped.

Run `python3 -B joined.py 467fa18ce45b7154d13f50827826038b4e1f396e` to create the synthetic checkout and private profile, verify Compose and fetch the pinned images. It invokes `python3 -B scripts/u9_stack.py FIXTURE_ROOT`. The replay used `python3 -B pinned.py`, followed after shutdown by `python3 -B solo.py` and `python3 -B vm_receipts.py`. The included drivers record this execution's paths, image hashes and revision. Rebind paths to a fresh owned projection for a new trial. Preserve image and context checks.

## Terminal delivery supplement

Independent session /root/g7_workers verified [the second measurement](redelivery.md) at 08d996398e32f118ee40b8873380e46eb6bb72f2, scoped PASS 100/100 (30/25/20/15/10). All 24 members matched. The reviewer placed all 33 terminal deliveries between samples taken 266.852174 ms apart. No additional sends occurred. All 99 duplicates had one acknowledgement each. Retry spacing, three-slot limits, live image, six guard/baseline outcomes and cleanup matched. This resolves the prior summary limitation. No new finding or deduction. Read-only Git, source diff, shell, Python and archive checks. No live runtime, database, network, device, provider, CI or publication verification. Device and release gates remain open.

| Reviewed artifact | SHA-256 |
|---|---|
| redelivery.md | 72a9d55a0b4a1861e7d4148bdd4a7a9ceab77c73dc27f7cc101e3401790340f3 |
| redelivery.tar.gz | b11e2dd0369f23491d95911b288da9ba858eb8520c9cd282847e5633d36ee7ac |
| redelivery-members.json | d92ce62d192d5193b3b63d53375a0051ccb4ba16d921d3931e9e42c4e139f5eb |
| witness/expanded.out | 1cbfe14bb8eeec51ed2d8780cabb4c8a8c9a59496b1825dac8398894db680719 |
| witness/expanded/product_matrix.py | 69de50bf91950a2055655be8d1e9c249fcd7c5693826c15a9bd77a15e0198f60 |
| witness/live.json | 460d20f3160c29faacfb884bce8a71ed42ab44b425ecb70e68af82b1fc96bddb |

## Matched synthetic workload

The [run records](load.tar.gz) and [hash index](load-members.json) cover four isolated PG19 runs in control, candidate, candidate, control order. Two clients each issued 200 loopback requests at ten per second in a fixed sequence of workout read/write, history and health requests. The first 50 per client were warmups. Each run began with the same two synthetic rows, compared them again after the workload and verified cleanup. The pooled p95 uses nearest rank across 600 measured requests per image. This local comparison cannot qualify representative staging.

| Metric | Control | Candidate |
|---|---:|---:|
| First pair p95 | 19.195 ms | 20.429 ms |
| Second pair p95 | 20.479 ms | 21.823 ms |
| Pooled p95 | 19.968 ms | 21.504 ms |
| Measured errors | 0 / 600 | 0 / 600 |
| Warmup errors | 0 / 200 | 0 / 200 |

Both pairs regressed (+6.429% and +6.563%). Pooled latency regressed **7.692%** with no error-rate change. Maximum dispatch lag was 25.837 ms. This sample stayed within the 10% and 0.1 percentage point limits. Keep the observed slowdown in the staging comparison. Do not infer a cause or production outcome from four local runs.

## Reproduction and review

The [scratch drivers](drivers.tar.gz) and [hashes](drivers-members.json) include vm_receipts.py, its archive_receipts.py import, the fixture path, image bindings, and packaging commands. Use these in a fresh scratch reproduction with the other bundles and allowlisted inputs. The verifier reads the live fixture receipts and repackages evidence. Redirect its archive destination to an empty directory before rerunning. Do not execute archive_receipts.py as a standalone command. Its historical main block was unused. For offline inspection, read the indexed copies of joined-exact-receipt.json, joined-run-receipt.json and solo-load/comparison.json directly.

Session /root/g7_integration reviewed dd073770771bca364e76ad0efbaa77dacc51b7bd. Scoped PASS 99/100 (30/25/20/14/10). High inherited limits on device and staging conclusions remain. Low testability deduction of one point for the missing verifier, now included above. The reviewer compared 21 joined, 14 load and 24 redelivery members, image bindings, both rollbacks, three receiver matches, all nine service identities and the two stopped VM runs. Recalculation of all requests, pairs, pooled rates and maximum dispatch lag agreed. Read-only Git, shell, archive, Python, JSON and hash analysis. No live runtime, DB, network, device, provider, CI, publication or release decision.

| Input at dd073770 | SHA-256 |
|---|---|
| integration.md | 2a11459227884bf2dd916231801e1af65041bddc1d08a7f9b5b73891343a2f36 |
| joined-members.json | 8e6ff4e674ac81bdbeb2203383958efe0ced49a8a817b9fd952b036f479b6015 |
| joined.tar.gz | 0e2ac4da1c760baaf2bd731b28ec6c9711e472fedcdf0f056b65051c59e24f49 |
| load-members.json | ec9c4d587341e91d353a015485ef659ec4f2189ed88a01362d35bf5ce7777ab7 |
| load.tar.gz | 6643ea52b03ebbe42515b92af67bc7f2ac82db2cd0e7575380d4a6f75aa6f0c2 |
| U9 result.md | 2012db05c8cf2acc0c1f83bf55be29d5c5f92046d519fd010709ed3807dde5f9 |
| joined-run-receipt.json | c98eca632bfd81e91756e36110af9d5eb29d37566260a79e87ad15886b4081a8 |
| solo-load/comparison.json | 7207586eeefbb41bf4c5ef62c0a4a23fc9e387c03e81a5af737c928a526765d8 |
