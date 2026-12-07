# Replaying the independent worker review

Run in the U9 worktree at the product revision in the review. Use the host-local Linux ARM64 Colima endpoint checked by scripts/u0_baseline.py. Create a fresh private scratch directory under PJ. All generated credentials and traffic stay inside the synthetic fixture. Use the shell variable lab for that directory. The PG19 projector and the two supplemental fixture transformations are recorded byte-for-byte in fixture-inputs.json.

```sh
set -eu
export TMPDIR="$lab"
e=docs/features/supero-stack-upgrade-u5/evidence
inputs=docs/features/supero-stack-upgrade-u9/evidence/worker/fixture-inputs.json
jq -rj '.pg19_projector.text' "$inputs" > "$lab/pg19.py"
python3 -B scripts/u6_rehearsal.py negative
python3 -B scripts/u8_rehearsal.py negative
python3 -B "$e/transport_guard.py"
```

The original U5 PG12 compatibility run used these commands. The identifier comes from this invocation of prepare.

```sh
python3 -B "$e/candidate.py" prepare > "$lab/prepare-pg12.json"
token=$(jq -r .token "$lab/prepare-pg12.json")
python3 -B "$e/candidate.py" run "$token"
python3 -B "$e/run_product.py" "$token" example
python3 -B "$e/candidate.py" cleanup "$token"
image="supero_u0_${token}_runner"
python3 -B "$e/run_credential.py" "$image"
```

For each PG19 case below, use a fresh prepare/run pair. Keep its token until the case and cleanup complete. The projector chooses the U6 PG19 image and correct PG19 volume target, selects the current Redis command from base Compose, and uses the normal U0 source staging and target checks. Docker can reuse build layers. Each fresh project runs the import/DDL probe, positive G0 tests, complete backend suite and pip check. No project publishes ports.

```sh
python3 -B "$lab/pg19.py" prepare > "$lab/prepare-$case.json"
token=$(jq -r .token "$lab/prepare-$case.json")
python3 -B "$lab/pg19.py" run "$token" > "$lab/run-$case.json"
# matrix, boundaries, edges, envelopes or drain
python3 -B "$e/run_product.py" "$token" "$case" > "$lab/case-$case.json"
# On the drain fixture before cleanup
python3 -B "$e/drained_legacy.py" "$token" "$lab/case-drain.json"
python3 -B "$lab/pg19.py" cleanup "$token"
```

The overlay case replaces the run_product command with the following command. These volume names satisfy Compose interpolation while rendering the worker definition. The fixture allocates its actual resources using the unique test token.

```sh
SUPERO_PG19_VOLUME=supero_u9_render_pg SUPERO_PG_ADMISSION_VOLUME=supero_u9_render_control python3 -B "$e/overlay_qualification.py" "$token"
```

The backlog case copies independent/{run_backlog,backlog,sitecustomize}.py to a new scratch subdirectory. Copy this project's prepare and run outputs there as backlog-prepare.json and backlog-baseline.json, then execute python3 -B "$lab/busy/run_backlog.py" from the worktree. Run the regular PG19 cleanup afterwards.

The expanded matrix adds the seven recorded receiver scenarios for every notification kind, keeping every original assertion. Materialize expanded/product_matrix.py by the fixture-inputs.json insertion and copy the unchanged product_fixture.py and broker_trace.py into expanded/. Materialize the recorded driver as expanded.py and run python3 -B "$lab/expanded.py" "$token" matrix on its fresh PG19 fixture, then run the normal cleanup.

The focused Redis 7→8→7 backout runs the original product_backout.py with the source selection in fixture-inputs.json, using python3 -B "$lab/backout.py" "$image" and the same two render-only volume names as the overlay command. It exercises the fenced RDB import, AOF rewrite/restart, old-format restore and old task registry. The earlier U5 corruption experiments have separate historical evidence. This U9 command does not exercise those experiments.
