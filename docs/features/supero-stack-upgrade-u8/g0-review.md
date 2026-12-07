# U8 independent G0 review

Reviewer session `/root/fixture_review` evaluated issue #13 and PlaySpec task `supero-stack-upgrade-u8`. **Approved for the isolated pre-execution safety gate** at commit `47b4974d9da730a578b065adfe0963f6e20c27d7`. No unresolved safety findings on the reviewed command.

```sh
python3 -B scripts/u8_rehearsal.py run --workspace /Users/chanwook.lee/PJ/.u8-3b0a485a
```

## Evidence and limits

- The CLI runs the preconnection checks before provisioning. The transport fixes the Unix socket below the dedicated workspace, checks the local ARM64 engine identity, verifies fresh names and labels, and admits only a new internal network and owned volumes. Service mutations use a verified container ID or a TLS-authenticated internal alias. The harness generates its credentials and CA inside a private run directory.
- The baseline copies fixed product paths and historic Git objects, emits synthetic Nginx requests and uses its own log volume. The two snapshot writers use distinct project repositories. Restoration checks the expected snapshot UUID and mounts/registers the source repository read-only. Credentials, Kibana feature state, reindex source and destination all originate in this fixture. Forward upgrades use its working copy. Rollback starts the earlier version on a separate volume.
- File sealing, rotation and replay operate on fixed paths in the owned logs and replay volumes. Writer-denial and invalid-CA checks use the generated local account and CA material. The forced Logstash stop targets its verified ID. The receipt-corruption test writes only the stopped fixture store and its control volume. The Java preflight reads that store's Lucene commit metadata.
- Compose renders the tracked base, dev and prod models in a new directory with an explicit empty env file. Startup selects the three pinned ELK services from the resolved prod model. Before startup the harness removes port publication, checks read-only private binds and the owned volumes/network, creates without pull/build, and verifies container IDs, mounts and image identity. Cleanup uses its allocation list and checks ownership again.
- Verification limit, low. The transport exposes low-level Docker and in-container execution methods to its callers. Approval covers the traced arguments and revisions in this report. It assumes the operator controls the dedicated VM and workspace. Different callers, sources or mount/endpoint choices require review.
- Runtime outcomes belong to G1/G6 verification. This reviewer made zero service, database or snapshot calls. Live TLS, restore, mapping compatibility, replay counts, local resource cleanup and the user's Kibana search result require execution evidence.

## Revisions and independent checks

| Revision | Scope and observation |
|---|---|
| `0bbc53345e7f60ff52d13103c85ded08c9788116` | Reviewed transport and ownership. An in-memory Python 3 harness trapped subprocess calls during the 12 negative cases and observed zero. Mocked wrong engine and occupied fixture stopped before creation. Four invalid bind paths reached zero Docker creations. |
| `a047a0b5f14e869107e35f5f02d23027fe832d9f` | Reviewed baseline runner, setup, HTTP targets and cleanup. The negative CLI exited 0 with 12 refusals. |
| `ea3eaad7073ceec9631eb9a0bf14a6a742f17349` | Verified exact Docker missing-resource recognition. Independent mocks accepted three correctly typed and named missing-resource responses and rejected 15 near matches, wrong names/kinds and unrelated failures. Negative CLI passed. |
| `1a80e9bc246629a31a34ef062cf503594a63e7fe` | Reviewed upgrade action, repository ownership, scoped writes and fresh restore destinations. Negative CLI passed. |
| `1aa6eba9618ff3fee470491aa337c69603973697` | Reviewed the complete command including target failures, rollback, offline maintenance and ordinary Compose admission. Negative CLI passed. |
| `47b4974d9da730a578b065adfe0963f6e20c27d7` | Re-reviewed the changes to sealed log archives, replay volume, generated writer/CA failures, incorrect UUID refusal and tracked Java source. Negative CLI exited 0 with 12 refusals. |

The negative CLI invocation was `PYTHONDONTWRITEBYTECODE=1 python3 -B scripts/u8_rehearsal.py negative`. Reviewed Git objects and checked-out files were compared using Git and SHA-256. The following hashes identify the final reviewed scripts.

| File | SHA-256 |
|---|---|
| scripts/u8_fixture.py | `f9805055685721b9e44f559aea4ecd0bbda63e7e54752dfa964fac4721df906b` |
| scripts/u8_stack.py | `1a9cb945db1bc073a56377a4b705f01577716e30d2e6ccec2a03a2f638841d1a` |
| scripts/u8_rehearsal.py | `cb4fbc851338f6e0ae03f8faa44e04d8152e1248d82897323175c6c6c48f9cfd` |
| scripts/u8_recovery.py | `37b5fe4abb716266f9d4446652600d30232928466262ada8108d1eec25da5e9f` |
| scripts/u8_target.py | `2c3ad865158e9747d402742c5158690239cdfb6cef29ea655b3392060b7a1ac2` |
| scripts/u8_compose.py | `90461907c74d1a780529e3a484179ca8355cf253fcbf6a9c6219ef76bd9df8f4` |

## Re-review with the original Docker Hub images

**G0 approved for the same complete command at `35a2a996d60142f7cf106cebeda3bf8ee2bc52e9`.** Session `/root/fixture_review` independently checked the changes since `47b4974d`, including the semantic diff of all six Python files, the Compose mounts and registry receipt. No unresolved pre-execution safety findings.

- The historical Compose file at `a677353c` names the 8.14.3 images from the Docker Hub `arm64v8` namespace. The revised fixture selects those three products by immutable tag-manifest digest from `evidence/baseline-images.json` (SHA-256 `f01804e9d729f9ad680d2961ae0bb50196e5b8267e0308deb41a68ffcc3357e0`). Bridge and target stay pinned to the Elastic registry indexes. The harness uses the dedicated ARM64 daemon and starts containers with pulling disabled. New version probes query the same internal Elasticsearch/Kibana endpoints and the Logstash container's loopback API.
- The DLQ reader mounts the project's queue read-only, runs offline, and disables offset commits. The outage test reads local pipeline statistics and checkpoint state, appending only the known generated event. The copied-receipt and revocation cases operate on the preallocated working, wrong and control volumes. Compose disables image-to-volume copying for the data/admission mounts and the maintenance helper disables it for its test mounts. The changed probes preserve the host, network, bind-source and cleanup restrictions.
- The negative CLI exited 0 with 12 refusals. This re-review made no registry, Docker, database or service requests. It establishes the safety of the selected inputs and operations. Successful pull, actual product versions, runtime restore and G6 remain matters for runtime validation.

| File | Reviewed SHA-256 at 35a2a996 |
|---|---|
| scripts/u8_fixture.py | `1ea83079bfdfe096ff96de07589cd6f7c9b7447e6033a41bf16dfe72da756e7a` |
| scripts/u8_stack.py | `2bcd1068d86f72ceb33c0cf750465ebdc67b6331a79b9669850e47911a44ac76` |
| scripts/u8_rehearsal.py | `79f7f1919bc6884d364867c54db3b179c911f6f9235e873005a38e3fd3212b68` |
| scripts/u8_recovery.py | `575d3abb683e78f005c7a453daf785e3b991a5e05e986341f80f436400e07400` |
| scripts/u8_target.py | `5b89a6f754823a1357e4ddcb3c221c7a7cdaa4a659c38b43098fe1515de92cf4` |
| scripts/u8_compose.py | `1dc16b8984b727c9677a6b300b0a7845b324827c627ef8d5b308e9839e6d62ce` |

## Final pre-execution delta review

**G0 approved for the same complete command at `5ba881bfa7f59243bccf337c9278ec95616d4aba`.** Session `/root/fixture_review` found no blocking or additional lower-severity safety findings. The reviewed 17-file manifest is [qualified-files.sha256](evidence/qualified-files.sha256), SHA-256 `f561b0cf2d2a74bd3952cd39fb9336e6e73b27119d3f480144e0ad27f0493eaa`. `shasum -a 256 -c` passed all 17 entries. The bytecode-disabled negative CLI exited 0 with 12 refusals.

Compared against the approved `35a2a996` revision, the baseline adds an alias only while creating the owned synthetic empty index. Inventory reads mappings, aliases and document count through the same project ES service. The two separately identified outage events and their replay enter only the owned access log. The final readiness query uses the existing internal Kibana search and restored generated reader. The Java preflight compares the locally packaged Elasticsearch version with the committed Lucene metadata on the selected store. The health check adds a formatting option to its existing localhost URL. The socket, names, isolation, mount checks and cleanup path are unchanged.

| Changed executable input | SHA-256 |
|---|---|
| elasticsearch/CheckCluster.java | `eaba8bf5a8a9ce51d5b040766bb1494ea8925789129af30972d810fbf278d5f5` |
| elasticsearch/start-verified.sh | `5859c9896f130f39f7d31cef898fd0f316f791c68b768e75bc4e26164caabb49` |
| scripts/u8_rehearsal.py | `f98341b4a8f4ca491b30bf254f6f8c1f340bcd4d8f573c15a5f7134d3054824c` |
| scripts/u8_recovery.py | `dda9ad5bba50c94718260d3d58a7fe5bc17c2d8f71f132709d55201865d8bb23` |
| scripts/u8_target.py | `2074f60eb1f5d93f22ecc5ed4737cdbd7cd152d1cc152067213d67487705b1ea` |
| scripts/u8_compose.py | `e2e24c84a1d83c034be7cb7a91a6420bef1d22f8e24f931cba56548a7876a8a0` |

This review exercised only the preconnection command and local Git/file checks. Runtime success, actual index restoration, failure recovery and focused tests require their own evidence.

## Snapshot membership re-review

Session `/root/fixture_review` **approved G0** for the same complete command at `83977710ceef9fb13ad6a6778e3f821ce84715df`. No additional safety findings or unresolved blockers. The sole changed executable, `scripts/u8_recovery.py`, has SHA-256 `77cc5efb6b1bcc932af286179865e5aea88d469971d27123beee6ec25bb83960`. The two mapping/alias GET requests now include closed and hidden indices matching the same literal `nginx-logs-*` prefix on the owned internal Elasticsearch cluster. The snapshot check compares returned index names locally. No new mutation, credentials, mount, or endpoint is introduced.

The 17 entries in [qualified-files.sha256](evidence/qualified-files.sha256) matched its reviewed manifest SHA-256 `24bf50db9e0f89c2980febb866b9d6c98c4e5094bf696317b3065e1f3556a9ac`. The bytecode-disabled negative CLI exited 0 with 12 refusals. G0 uses a pass/refuse decision, without a numeric score. This re-review exercised no services; the latest snapshot and restore results require runtime evidence.
