# Independent U8 implementation source review

Reviewer session `/root/plan_review` examined issue #13, the U8 spec and plan, and the full Git diff from `a677353cb017402283d96114f6e948ed3d7c4a39` to `47b4974d9da730a578b065adfe0963f6e20c27d7` (tree `370ee11c26e510613f5dacff6964ecc13eeb5c14`). The initial review examined `1aa6eba9618ff3fee470491aa337c69603973697`. The following findings concern the revised source.

**Medium, DLQ evidence.** The target rehearsal waits for a nonempty Logstash dead-letter file. That predicate can be satisfied by another event and omits the reason for rejection. Correlate the synthetic mapping failure with its request ID (32 fives), `nginx-logs-2001.01.01` and the rejected mapping via the DLQ reader or matching Logstash response. The parse rejection already checks the SHA-256 of the specific malformed line. See `scripts/u8_target.py` and `logstash/logstash.conf`.

The three previous high-severity source findings have corrections.

- The fixture closes both old producers, moves the legacy segment to a read-only archive, records its identity and compares its contents with indexed occurrence multiplicities. The new Nginx creates a fresh access.log. At rollback the identified segment is sealed, replayed twice through a separate scratch volume and rechecked for byte equality. The pre-major and baseline snapshots use different repository locations. See `scripts/u8_rehearsal.py`, `scripts/u8_recovery.py` and `scripts/u8_target.py`.
- The ES wrapper gates every ordinary invocation of the vendor process. It checks volume identity, authenticated receipt, and the committed UUID from the latest Lucene segment metadata. Even a matching receipt hash on the same inode fails for another committed cluster UUID. The vendor process owns the HTTP listener only after the Java check succeeds. Authenticated live readiness also checks UUID and version. I traced both metadata keys to the pinned ES writer. [Elasticsearch 9.5.7 state persistence](https://github.com/elastic/elasticsearch/blob/v9.5.7/server/src/main/java/org/elasticsearch/gateway/PersistedClusterStateService.java)
- The rehearsal now misconfigures the actual Logstash writer's credentials and trusted CA, and denies its index writes. For each case it checks output diagnostics and absence of the fixture ID before restoring credentials/trust/privileges and querying exactly one matching ID through Kibana. Source code alone cannot establish the runtime result.

The Logstash parser retains the established searchable log.file.path value. The target rehearsal compares eight field-capability entries on a newly created daily index, then queries method, URI, status and historic file path through a saved Kibana data view. It compares baseline alias and lifecycle metadata, UTC boundaries, restored identities and post-admission visibility. Parse-reject receipts now contain a hash that can be matched to retained raw input.

**Verdict.** The high-severity source findings are resolved in this revision. The precise DLQ check remains open. G1/G6 execution, rollback, guard refusal, normal Compose startup and independent runtime acceptance remain with the formal verification phase. This supplemental session read Git objects and source, checked raw hashes and ran the CRLF-aware diff check. It started no containers and accessed no cluster or credentials.

## SHA-256 of reviewed Git blobs

Manifest SHA-256 `007089f54ff63c3e716fcab4f0cbc7d70433f346da29b5ef1eb5e9d538d82ce6`. The following rows use Git diff name order, two spaces between hash and path, and LF endings.

```text
5975b0db67e4dfe636cc1cba5f59fe0b775240065af0b4a294f90dd86657bd77  docker-compose.dev.yml
8e4d6992dd1e4f7b51bddcce78cc71a1a66579a92f5f2d24737e52fbd9e37b1f  docker-compose.prod.yml
6a71dff4d8d96d37689ba9c2a42d51f0fd04c052056785f768a0f45755a7f983  docker-compose.yml
d0d37a3f385f2a0e2085aad348227708545590298c42f9290cd333b2c08e87d2  docs/features/supero-stack-upgrade-u8/evidence/registry.json
e08774ee006065e13c863884a127e3fd1020f792c0ceb1431c95e76ab14b177f  docs/features/supero-stack-upgrade-u8/plan-validation.yaml
bbf1712d4761ea3003e9f4132d59e24ff75cf9f6ed971400bd8792d9cfbe78b1  docs/features/supero-stack-upgrade-u8/plan.md
7d617aa7151a532d4f892ef086620a02d68fdcd52e148b17ae01304fa1e78a58  docs/features/supero-stack-upgrade-u8/runbook.md
0cf1dda879a51b2d44ac20919838e9b2f1bff135a2143bc49c489f3cbd418505  docs/features/supero-stack-upgrade-u8/spec-validation.yaml
eca04a7be0d69c166c46d80f0341a573574eb794ac99d0f8db8df7671406d505  docs/features/supero-stack-upgrade-u8/spec.md
29a198fcfbf63690e93bb23f1e100199ea76b408e322759c2730002f35c89e12  elasticsearch/CheckCluster.java
7328cc77f91254b39066ee2ef1c9431839be046df2fb0d4aeea20435939187ea  elasticsearch/start-verified.sh
a10c7de1c3e1dbe00f3f62bc422e8233b298f3f5a437543556ae4fd11ba62b79  logstash/logstash.conf
de55a4c27074c6aba0f52966374c87f65b539cfbc5da768b81529ee2d35569b6  nginx/CLAUDE.md
35b7c81d7cf3e548e7bb68c72392fe960c5216612562b07f91f1447da78d075a  nginx/nginx.conf
9a873c66a85ed37e22d4bc171f7bb2847274b9ae55a9998615059e79c4ef905a  nginx/start.sh
90461907c74d1a780529e3a484179ca8355cf253fcbf6a9c6219ef76bd9df8f4  scripts/u8_compose.py
f9805055685721b9e44f559aea4ecd0bbda63e7e54752dfa964fac4721df906b  scripts/u8_fixture.py
37b5fe4abb716266f9d4446652600d30232928466262ada8108d1eec25da5e9f  scripts/u8_recovery.py
cb4fbc851338f6e0ae03f8faa44e04d8152e1248d82897323175c6c6c48f9cfd  scripts/u8_rehearsal.py
1a9cb945db1bc073a56377a4b705f01577716e30d2e6ccec2a03a2f638841d1a  scripts/u8_stack.py
2c3ad865158e9747d402742c5158690239cdfb6cef29ea655b3392060b7a1ac2  scripts/u8_target.py
```

## Final product source review

**Approved for independent runtime verification, 99/100. No unresolved static blockers.** Session `/root/plan_review` re-examined the entire U8 product diff from `a677353cb017402283d96114f6e948ed3d7c4a39` to `258a191cd020baa977170458fdd39b8115727d04`, tree `57538d798fe4cb006d37d25a42b5ca580d612d76`. The spec and plan have SHA-256 `eca04a7be0d69c166c46d80f0341a573574eb794ac99d0f8db8df7671406d505` and `bbf1712d4761ea3003e9f4132d59e24ff75cf9f6ed971400bd8792d9cfbe78b1` respectively. Each of the 17 production, registry, and rehearsal files matches its Git blob and the supplied manifest. [Qualified-file manifest](evidence/qualified-files.sha256) · SHA-256 `294953a356aa107b4cf214834d5efa5d0094abda6078adec929ecb57651c5243`.

**Low, verification limit.** The build wrapper gives the whole application stack 240 seconds after PostgreSQL readiness. The isolated ELK Compose run permits 270 seconds, removes published ports and restart policies, and limits process heaps. Its measurements establish the exercised local ELK topology. A whole-stack cold-start time under the wrapper's deadline requires a separate measurement.

| Dimension | Score | Evidence and deductions |
|---|---:|---|
| Correctness | 30/30 | Full credit. Nginx records occurrence IDs, Logstash preserves the historical searchable path, fields and event time, and writes deterministic IDs. Previous-version snapshots and immutable replay input protect data during both transitions. |
| Contracts | 25/25 | Full credit. I fetched the nine public Elastic manifest lists and matched each SHA-256 and both Linux child descriptors. I also fetched the three original `arm64v8` Docker Hub lists, ARM child manifests, config digests and ordered layer digests. The fixture selects those originals for 8.14.3 and the frozen Elastic releases for 8.19.26 and 9.5.7. |
| Failure handling | 20/20 | Full credit. Data and admission mounts disable Docker volume copy-up. Before ES starts, the wrapper validates the separately trusted digest, root identity, persisted target version, actual binary version, committed UUID and receipt. The latest Lucene commit exposes the values written by the pinned Elasticsearch build. Authenticated readiness checks the live version and cluster UUID. [Elasticsearch metadata writer](https://github.com/elastic/elasticsearch/blob/v9.5.7/server/src/main/java/org/elasticsearch/gateway/PersistedClusterStateService.java) · [Node version serialization](https://github.com/elastic/elasticsearch/blob/v9.5.7/server/src/main/java/org/elasticsearch/env/DefaultBuildVersion.java) |
| Testability | 14/15 | One point for the wrapper timing limit above. The actual writer, sealed segments, read-only DLQ consumer, saved data view, new daily index, ACL/TLS faults, restart, restore, and post-admission request each have a concrete oracle. |
| Scope | 10/10 | Full credit. The run allows only the isolated PJ VM endpoint, private project, generated data, allowlisted images and owned resources. The operations runbook calls for local qualification and separately verified deployment inputs. |

The prior medium DLQ finding is resolved. The offline reader mounts the queue read-only and requires the expected synthetic request ID, HTTP 400, `source.address` and a parsing exception in the same decoded rejection. The new credentials, bad-CA and denied-write probes exercise Logstash itself and check recovery through Kibana. Legacy and ID-bearing source segments remain sealed during repeated replay on a separate input. The restored node's recorded version and cluster identity must match before opening HTTP on ordinary starts or restarts. Copied, revoked, empty, legacy and wrong-UUID stores have explicit refusal checks.

The three Compose configurations use the same guarded ES and service pipeline. With a shell-only Docker shim I executed both `scripts/build.sh dev` and `scripts/build.sh prod`. They selected the correct project and overlay, propagated a synthetic Compose failure with exit 37, and rejected an invalid environment with exit 2. I also ran Bash/sh syntax checks on the build and service entrypoints, parsed the six U8 Python modules with `ast.parse`, ran `python3 -B scripts/u8_rehearsal.py negative` (12 preconnection refusals), and checked the diff with `core.whitespace=cr-at-eol`.

The final runbook hashes to `5009e1887e0a2a833e7dbbd539776b9791c52ad5b40b50499521ccdae2991527`; the G0 review hashes to `6800bfe7252e1585481963d1eabc061e6990445d3cf7c68feed3ded8c7445043`. This session used public registry metadata, Git objects, source and isolated process-only checks. Runtime outcomes, cleanup, AMD64 execution, production data and deployment remain outside this static verdict.


## Independent review of the issue #13 follow-up

**Approved for runtime verification at `83977710ceef9fb13ad6a6778e3f821ce84715df`, tree `2b518ac2ac10299c5f6c3f8bd5d5a317af48e6c9`.** The follow-up requires catalog evidence at each fresh restore and independent counts for the in-flight and unread requests before replay. I reviewed the requests, the intervening independent findings and the proposed equivalent patch. Original qualifications and the 240-second build-wrapper limit above still apply. [Restore request](https://github.com/TaikoYamaguchi/sdb_trainer/issues/13#issuecomment-7475431026) · [Distinct-event request](https://github.com/TaikoYamaguchi/sdb_trainer/issues/13#issuecomment-7475633086) · [Independent review](https://github.com/TaikoYamaguchi/sdb_trainer/issues/13#issuecomment-7475885158) · [Patch handoff](https://github.com/TaikoYamaguchi/sdb_trainer/issues/13#issuecomment-7476135949)

At `5ba881bfa7f59243bccf337c9278ec95616d4aba` (manifest `f561b0cf2d2a74bd3952cd39fb9336e6e73b27119d3f480144e0ad27f0493eaa`), I reproduced two false positives with controlled responses. The snapshot predicate accepted an additional matching index, and implicit wildcard expansion hid the loss of a hidden empty index. Both were medium-severity gaps in the full-catalog verification. The corrected revision queries mappings and aliases with `expand_wildcards=all`, compares sorted source membership to exactly the matching snapshot names and checks complete alias dictionaries and canonical mapping hashes on each restored cluster. It separately asserts the zero-document sentinel, its alias and its `source.address` type. Selected log plus Kibana/security restore and whole-snapshot shard counts can differ because additional feature states exist in the snapshot.

I loaded Git blob contents into Python with synthetic transport objects. The inventory tests called the actual snapshot and restore functions. The outage tests executed the exact pre-replay assignment and ES/Kibana loop extracted from the committed function, with no source append in the extracted block. I checked in the enclosing function that EOF checkpointing precedes the kill and that the first source replay follows completion of both per-service comparisons. The expected request IDs, paths and UTC times differ. Each lookup requires one matching ID, the expected daily index and all eight projected values.

| In-memory cases at the corrected revision | Observed outcome |
|---|---|
| Matching inventory and exact A/B in both services | Both accepted |
| Missing required snapshot name, extra matching snapshot name, missing restored empty index, extra restored visible index, missing restored hidden index | All five refused |
| Altered ordinary mapping, altered sentinel mapping, missing sentinel alias, changed ordinary alias, nonzero sentinel count | All five refused |
| Missing A only from Elasticsearch, missing B only from Kibana, duplicate A, wrong index, wrong time, swapped IDs | All six refused |

**Score 99/100.** Correctness 30/30, contracts 25/25, failure handling 20/20, testability 14/15, scope 10/10. The prior one-point timing qualification remains. No unresolved static findings or blockers. These comparisons check the rehearsal's assertions; actual per-store receipts, per-ID search outcomes, snapshot selection and cleanup require the separate runtime review.

Session `/root/plan_review` verified all 17 qualified Git blobs and working-file hashes against manifest `24bf50db9e0f89c2980febb866b9d6c98c4e5094bf696317b3065e1f3556a9ac`. The behavioral changes are confined to the rehearsal and qualification evidence. The CRLF-aware Git diff check passed. No cluster or production data was accessed during this review.

| Reviewed follow-up artifact | Raw SHA-256 |
|---|---|
| scripts/u8_recovery.py | `77cc5efb6b1bcc932af286179865e5aea88d469971d27123beee6ec25bb83960` |
| scripts/u8_target.py | `2074f60eb1f5d93f22ecc5ed4737cdbd7cd152d1cc152067213d67487705b1ea` |
| scripts/u8_rehearsal.py | `f98341b4a8f4ca491b30bf254f6f8c1f340bcd4d8f573c15a5f7134d3054824c` |
| scripts/u8_compose.py | `e2e24c84a1d83c034be7cb7a91a6420bef1d22f8e24f931cba56548a7876a8a0` |
| docs/features/supero-stack-upgrade-u8/spec.md | `eca04a7be0d69c166c46d80f0341a573574eb794ac99d0f8db8df7671406d505` |
| docs/features/supero-stack-upgrade-u8/plan.md | `bbf1712d4761ea3003e9f4132d59e24ff75cf9f6ed971400bd8792d9cfbe78b1` |
| docs/features/supero-stack-upgrade-u8/runbook.md | `bd8c7f2ba430752e2831057a5a5f8e1d8139cf0bfad7d641f994b529fdfb9b66` |
