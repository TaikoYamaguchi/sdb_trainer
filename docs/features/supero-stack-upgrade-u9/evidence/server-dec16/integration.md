# Joined server replay and local load

The two fixtures ran at d3ea20b942d97c08b9847e5cb79b41762aed6518. Each used generated resources in a separate local Colima profile, with fresh preconnection checks and no production endpoints. [Raw joined receipts](joined.tar.gz) · [File hashes](joined-members.json)

| Observation | Ordinary build | Audited image |
|---|---:|---:|
| PostgreSQL ready, 120 s budget | 3.755 s | 3.741 s |
| Nine services ready, 240 s budget | 49.108 s | 44.956 s |
| Receiver acceptances | 3 | 3 |
| Kibana matches | 1 | 1 |
| Restored hits across three stages | 4 / 5 / 4 | 4 / 5 / 4 |
| Rollback and normal records | 14 / 15 | 14 / 15 |

The first run used the normal scripts/u9_stack.py build. It shares the projected context digest with the second run. Only the second pins the API and worker to the audited image. The OCI index 7189d972669db0f7adccefbffaf7c0aa9eb79fc7ef02da78bc1a68f2db81b347 yielded ARM64 manifest 60995b907d9b730ec184dea579909f802944873aa117bd218c944883871f1631. All twelve layers and the 104-distribution inventory matched. The observer checked the nine healthy service IDs on one internal network without host ports. The workout, comment and mention each reserved one slot and produced one accepted request. The history detail matched. Both runs removed their owned resources.

The archived commands are python3 -B joined.py d3ea20b942d97c08b9847e5cb79b41762aed6518 and python3 -B pinned.py. The first calls the reviewed local image pull helper and python3 -B scripts/u9_stack.py VM. The second derives joined-run.py from that same driver to select the verified platform manifest, disable rebuilds and record the live service IDs and journal. The original and derived source paths, build inputs and negative controls remain distinct.

## Matched comparison

Ran python3 -B solo.py in the same private profile after teardown. It checks the socket, engine identity and empty project, loads the saved control archive, verifies both images against their twelve layers and installed inventories, then executes python3 -B solo-run.py PROJECTION. No ambient containers ran. Both arms use the same client image, two synthetic workout rows, CPU and memory limits, arrival schedule and two concurrent clients. The client alternates workout reads and writes, history and liveness. SQL checksums matched before and after each arm. [Raw samples](load.tar.gz) · [File hashes](load-members.json)

| Arm | Warmup | Measured | Errors | Measured p95 |
|---|---:|---:|---:|---:|
| Previous | 100 | 300 | 0 | 23.210 ms |
| Candidate | 100 | 300 | 0 | 23.896 ms |
| Candidate | 100 | 300 | 0 | 24.079 ms |
| Previous | 100 | 300 | 0 | 27.919 ms |

The first pair regressed 2.956%. The second improved 13.754%. Across the 600 measured requests per version, nearest-rank p95 moved from 25.079 ms to 24.079 ms (−3.987%) and the error rate changed by 0.0 percentage points. These local results are within 10% and 0.1 percentage points. Maximum dispatch lag was 33.891 ms. This is a shared physical host with a small synthetic dataset. Representative staging remains blocked. Both final snapshots showed no containers, no volumes and only default networks. The VM stopped.
