# Matched synthetic API load after the comment correction

Reviewer session `/root/u9_spec_review` compared repaired U0 commit `0568da14efab0c96c48b194e28f2eca9259cf93d` against `b40234a67fb2af18f85fe6d7e0e4b0561a4218d2`. In the matched local workload, pooled p95 changed from **20.751 ms to 14.895 ms** (−28.220%) and the measured error rate stayed at **0/600 per arm**. Both synthetic thresholds passed. Representative staging remains blocked pending approved workload, data scale and topology. The workload used the original four endpoints. It exercises workout reads and updates, history listing and API status. Comment-specific behavior has a separate suite. [Measured comparison and exact images](comparison.json)

| Order | Source and database | Warmup | Measured | Errors | p95 |
| ---: | --- | ---: | ---: | ---: | ---: |
| 1 | U0, PG12 | 100 | 300 | 0 | 21.665 ms |
| 2 | b40234a6, PG19 | 100 | 300 | 0 | 15.653 ms |
| 3 | b40234a6, PG19 | 100 | 300 | 0 | 14.320 ms |
| 4 | U0, PG12 | 100 | 300 | 0 | 18.077 ms |

The reviewer waited until the overlapping backend, restore and U7 integration workloads had finished. Five other local containers were active before and after each replicate. Both arms used the same four-vCPU Colima engine, the same CPU/memory assignments, a fresh owned PostgreSQL volume, two identical synthetic workout records and the same immutable client image. Each client scheduled 20 requests per second across two workers during five seconds of warmup and fifteen seconds of measurement. The baseline runner's image ID was `sha256:5f65f165bbc7dfc6f460b7a6be959c22f5423f3b6a55c0d637596379605a5d5c`. The corrected candidate image ID was `sha256:f4f74a794406c109106861d01d4c8b3513ab85adc81899f23a1b21f38b47ad68`. The new allowlisted context changed only the comment CRUD module and its test relative to the earlier 88-entry manifest. Data checksums matched before and after all four runs. All four fixture cleanup checks passed. [Source, manifest and 1,600 independent case checks](verified.json) · [Earlier control](../../review.md)

**Commands.** From the issue worktree the reviewer invoked the unchanged guarded driver with only its candidate revision parameter bound to the corrected commit. The command below needs an empty scratch directory under PJ. It repeated the original U0 and U6/U8 preconnection refusal suites before any test fixture DB access, then checked each positive target before starting one Uvicorn process. The client and driver digests matched their original audited versions. The driver exited 0. The reviewer separately verified all four raw digests, 1,600 expected worker/sequence pairs, endpoint assignments, cleanup results and the pooled nearest-rank p95s.

```sh
scratch=$(mktemp -d ../scratch/u9-performance-recheck-XXXXXXXX)
python3 -B - "$scratch" <<'PY'
from pathlib import Path
import importlib.util
import sys
source = Path('docs/features/supero-stack-upgrade-u9/evidence/performance/rehearse.py')
spec = importlib.util.spec_from_file_location('perf_rehearsal', source)
driver = importlib.util.module_from_spec(spec)
spec.loader.exec_module(driver)
driver.NEW = 'b40234a67fb2af18f85fe6d7e0e4b0561a4218d2'
driver.main(Path(sys.argv[1]).resolve())
PY
```

The bound phase plan has SHA-256 `b2c0aa9328917e8e5e8e4247c0cb3d264816042444266818cd95bd87ecce2d1a` and the spec is `d79f55effde0ceb83cce72f0604232567b241ec2d6e6fe07937a6108efe8720f`. No external staging run, real dataset, production endpoint or device was involved. [Baseline 1](1-baseline.json) · [Candidate 1](2-candidate.json) · [Candidate 2](3-candidate.json) · [Baseline 2](4-baseline.json)
