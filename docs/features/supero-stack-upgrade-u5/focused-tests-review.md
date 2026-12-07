# Independent focused-test review

**Pass.** Reviewer session `/root/u5_focused_rereview` verified PlaySpec task `supero-stack-upgrade-u5` at `a1e10d73238a8430ad4d442b913cd966581a0352`. The 12 changed backend, test and Compose files match product revision `131b58b9c02573f60d02f600e577e56a9346f3ad`. The phase prompt requires relevant behavioral verification and coverage of material gaps. It has no numeric approval threshold.

## Findings

No blocking defects were found. The earlier torn-tail finding is closed for the injected incomplete final command. In the independent cutover fixture, the previous setting shortened 2,736 bytes to 1,961 and served a queue missing pending task `7553863f-00b1-4b4a-b0d1-d9ff7e86cf20`. With strict startup, Redis exited 1 and retained the torn segment’s checksum. The intact sibling delivered and acknowledged that same ID. A differently identified author fixture recorded the same outcomes. Stale copies ending at a complete command still need the documented inventory and checksum comparison. [Independent cutover](evidence/independent/torn-backout.json) · [Candidate cutover](evidence/candidate-backout.json)

**Low, verification limit.** The current runs measure a single-consumer Linux arm64 fixture. Sustained competing worker load, production storage and live device receipt remain unqualified. The scoped focused-test assessment is **99/100**, with one point deducted for relying on the candidate traces for longer fault scenarios. This session freshly ran G0, the entire backend suite and the three-envelope scenario.

## Fresh run

Project `supero_u0_f59d4bef7dcc` used the guarded local Colima endpoint with a unique fixture and the strict product Redis command. The 58 negative G0 checks all reported zero forbidden effects before application import and pytest collection. Six transport-target checks recorded zero transport calls. Six positive G0 checks and all 50 backend tests passed. The disposable import probe observed two creates and one drop on verified targets and zero credential reads or provider calls. The cleanup and separate absence check succeeded.

| Fresh envelope ID | Result |
|---|---|
| `46b8ae20-2168-4ca1-a0cc-2a100048611e` | GET /api/v1/task returned 200 with the success message. The JSON envelope on main-queue retained the Hello World argument. The worker returned `test task returns Hello World` and acknowledged the original delivery tag. |
| `abd9fbe3-0f63-4236-9c17-47d238553d20` | The expired notification was revoked before a body attempt and acknowledged. |
| `531b6337-6390-4965-bc8b-3defa011ed84` | The invalid wire version failed with `Invalid notification envelope` and was acknowledged. |

Final ready, unacked and unacked-index counts were 0/0/0. All commands below exited zero. The standard runner executed `python --version`, `python -m pip freeze`, `python -m pip check`, `python u0_probe.py`, `python -m pytest -v --tb=line app/tests/test_u0_safety.py` and `python -m pytest`.

```sh
e=docs/features/supero-stack-upgrade-u5/evidence
python3 scripts/u0_negative.py
python3 "$e/transport_guard.py"
python3 "$e/candidate.py" prepare
python3 "$e/candidate.py" run f59d4bef7dcc
python3 "$e/run_product.py" f59d4bef7dcc envelopes
python3 "$e/candidate.py" cleanup f59d4bef7dcc
python3 -c 'import sys;sys.path.insert(0,"scripts");import u0_baseline as b;b.endpoint();b.absent(sys.argv[1])' f59d4bef7dcc
```

The local envelope receipt SHA-256 is `4caac391c87f2a0c414e6c247569a85ebd872b4185477d19dd7bcc9eb509a905`. The full-suite log is `f6f25d8b1420a1fe98218a85051d7ad2cba4d4a77e3ae0642a54ff52cad48de2`. The runner reported 20 warnings. The projected strict Redis command is `b7e105f594cfc8bb88d54991988fe670b88d5ab08cb2e5d3178d103b6bf8e93c`.

## Recorded scenarios checked

I recomputed POST counts, receiver acceptances and terminal states for all 12 matrix cases. The ordinary, known rejection then success, lost reply after acceptance then success, and lost reply before acceptance then success cases produced 1, 1, 2 and 1 accepts respectively. The three exhaustion cases produced three accepts and unknown, zero accepts and unknown, and zero accepts and failed. No intent exceeded three POSTs. The receiver intervals ranged from 60.98 to 66.95 seconds for slot two, and 301.55 to 301.57 seconds for slot three. Persisted UTC observed-to-reservation intervals also met both minima. Twenty-four competing deliveries and twelve post-terminal envelopes left zero ready or unacked work. The separate credential receipt records two OAuth POSTs and one notification POST for a 401. [Receiver matrix](evidence/candidate-matrix.json) · [Credential check](evidence/candidate-credential.json)

I checked the three API producer recovery traces for distinct published IDs, one acceptance and a direct replacement ACK. Cleared/reassigned/expired ownership cases ended accepted, held and suppressed as prescribed by authenticated re-registration and eligibility. A failed transaction retained its 5/5 comment and intent counts. A hidden source suppressed a retry and a recorded success survived worker death with one acceptance. All four overlay receipts showed fresh process groups, bounded readiness and recovery, ACK of the original ID and zero final broker counts. The drain reached 0/0/0 and retained all three intent histories through the legacy handoff. The source diff preserves the existing U1 workout assertions. The new coverage exercises the corrected AOF behavior and the existing targeted fixtures cover the remaining scoped paths. [Producer boundaries](evidence/candidate-producer-boundaries.json) · [Edges](evidence/candidate-edge-cases.json) · [Overlays](evidence/candidate-overlays.json) · [Drain](evidence/candidate-drain.json) · [Old worker](evidence/candidate-drained-legacy.json)

## Reviewed SHA-256 values

| Artifact | SHA-256 |
|---|---|
| Delivery decision | `03b864ff00d956ec5b47da9be85ec9cb988728e2d836af76575215104d6a71ae` |
| Spec | `32ee7b555daf83b0134791cb0d349b34e6ef203a523ebe9311a2aab9f03fa9ff` |
| Plan | `02fc637d11f5a468614ec177f1f95ac632e971abb601885c1941570aaff103a5` |
| Result | `da7f70d52d751320193185002e882d0f5e25dcf094e797c0f5fd2694f9966cd3` |
| Product and five fixture manifests | `f9b89042e1a148a45a6b8ed21bc01d3e0cda32d4ed1716bbe4122bb3f39abfda` |
| Receiver matrix | `11c22102b87e7b8a8f64d98427b061972cf138e8f33846705e1536a11f0c40e9` |
| Overlays | `40ae105136816e06eb1d3f120140a2552e3313e8bc55aa16ff6642b355dbbc0b` |
| Candidate cutover | `5a658646b6925b0b4d4f56b39f7aedd62f677fd7b23d60ce5aa476b358a9218c` |
| Independent torn-tail cutover | `8a3f31c4d9068390a5c7fa5baee097e10a43adc510d595f0df1c9bd1b4bffa03` |

This review covers the focused-test phase. The branch and actual draft PR have their own independent reviews. U6 depends on an actual reviewed U5 merge.
