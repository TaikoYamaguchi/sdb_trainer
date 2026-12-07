# Independent G7 synthetic API performance review

**The small local comparison passed both numerical thresholds. Representative staging performance remains BLOCKED.** At 20 scheduled requests per second, the candidate's pooled p95 was 17.084 ms against 16.720 ms on the repaired baseline, a 2.177% increase. Both served 600 measured requests with zero errors, a 0.000 percentage-point change. The thresholds are a p95 regression greater than 10% or an error-rate increase greater than 0.1 percentage points. [Comparison, image identities and cleanup](comparison.json)

Independent reviewer `/root/u9_spec_review` compared U0 merge `0568da14efab0c96c48b194e28f2eca9259cf93d` with U9 product `4d8c1d06775e44975a36cb0940be507ddfe38e85`. No material failure was observed for this workload. The operational blocker is the absence of an approved representative staging traffic mix, data scale, topology, and target allocation. The sample covers loopback HTTP to one Uvicorn process and an isolated PostgreSQL database. It does not exercise Nginx, mobile clients, a broker/worker, ELK or external providers. Seventeen other containers were running on the shared local engine before and after every run. The two orders mitigate time drift, but the individual p95s varied and these numbers cannot establish an operational performance margin. [Case and source verification](verified.json)

| Order | Runtime | Warmup responses | Measured responses | Errors | p95 |
| ---: | --- | ---: | ---: | ---: | ---: |
| 1 | U0 / PG12 | 100 | 300 | 0 | 18.602 ms |
| 2 | U9 / PG19 | 100 | 300 | 0 | 16.397 ms |
| 3 | U9 / PG19 | 100 | 300 | 0 | 18.616 ms |
| 4 | U0 / PG12 | 100 | 300 | 0 | 14.603 ms |

Both arms ran on the same four-vCPU Linux ARM64 Colima engine. Each fresh database used virtual CPUs 0–1 with a 512 MiB ceiling. The API used CPU 2 and 768 MiB. An identical Python 3.15.2 client image used CPU 3 and 256 MiB and joined only the verified API container's network namespace. No host ports were published. Each run used fresh internal networking, one disposable PG volume, two synthetic workouts with the same IDs, contents and timestamp, and an empty history table. The U0 runner's 79 packaged files and 82 recorded source hashes matched the reviewed repaired-baseline manifest. The candidate runner matched all 87 packaged source files in its allowlisted build context. PostgreSQL and client images used exact pinned digests. [Candidate input hashes](candidate-hashes.json)

Two fixed client threads each issued ten requests per second on a persistent HTTP connection. Every thread issued one read of its own workout, one update of that workout, one history-list read and one API status read per four requests. The update wrote the same nested exercise/sets data on each arm. Each response had to return HTTP 200 and the expected business JSON. Each arm finished with the same two-row checksum it started with. Each replicate ran a five-second warmup and a fifteen-second measurement schedule. Pooled p95 is the nearest-rank value over both replicates for that arm. Raw rows contain worker ID, zero-based sequence, method, path, HTTP status, status/body validation result, dispatch lateness in milliseconds, and response latency in milliseconds. Sequences 0–49 warm up each worker. [First baseline](1-baseline.json) · [First candidate](2-candidate.json) · [Second candidate](3-candidate.json) · [Second baseline](4-baseline.json)

## Commands and limits

Run the driver from the issue worktree with a new empty scratch directory below PJ. It requires the original reviewed U0 image, the matching existing issue-5 source checkout, the frozen U9 inputs, and the pinned host-local engine. It refuses other endpoints, changed input files, unknown resource ownership and nonempty scratch output. The baseline fixture and build image cache remain available. The four fixture projects' API and DB containers, internal networks and DB volumes were removed and verified absent.

```sh
scratch=$(mktemp -d ../scratch/u9-performance-XXXXXXXX)
python3 -B docs/features/supero-stack-upgrade-u9/evidence/performance/rehearse.py "$(realpath "$scratch")"
```

- `python3 -B scripts/u0_negative.py` in the U0 worktree passed 44 cases with zero counted effects. `python3 -B scripts/u6_rehearsal.py negative` passed 58 inherited and six additional preconnection refusals. `python3 -B scripts/u8_rehearsal.py negative` passed 12 preconnection refusals. These preceded DB access and app imports.
- The final `rehearse.py` command exited 0. It repeated the guards, ran the positive `python u0_probe.py` on each new target before the service, started `python -m uvicorn app.main:app --host 127.0.0.1 --port 8888 --workers 1 --no-access-log`, and ran the [fixed client](client.py) once per replicate. All four positive probes reported verified DDL targets, zero credential reads and zero provider calls. The first driver invocation exited before loading its helpers because its repository-root path was incorrect. That invocation allocated no resources.
- A subsequent read of the four raw results verified their hashes and all 1,600 expected worker/sequence pairs and response bodies' recorded validation outcomes, with no skipped cases. Independently recomputing both pooled p95s from the raw measurements reproduced the reported values. The actual benchmark driver and client hashes, measured Python/FastAPI/SQLAlchemy versions and other package versions are in verified.json.
- The approved representative staging workload, same-signer device flows and external provider journeys were unavailable to this test. Full backend correctness, data restore and nine-service availability are separately qualified rows. This local result clears only the synthetic comparison.
