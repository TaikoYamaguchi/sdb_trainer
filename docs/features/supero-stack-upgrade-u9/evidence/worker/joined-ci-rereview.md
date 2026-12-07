# Joined fixture and CI re-review

Reviewer session `/root/u9_worker_review` inspected `5da05757f860c8dc096825b176409f26cce5a9d3` and then `f9ab5baa365ef470cee68a7f3774e4c05a50b814`. The review used the U9 spec, the updated private-VM plan (`373610de18453e2e9e15df7ff9a964e99a5e6c873747dd00738fbc4daf5caf87`), the actual producer/response code, and the original findings. **Static verdict at f9ab5baa: the reviewed findings are resolved. Integrated execution is pending.**

| Severity at discovery | Finding | Disposition |
| --- | --- | --- |
| High | The original joined client exercised a generic task alongside an unrelated media request. The first replacement probe at 5da05757 expected the history-create path to persist its submitted comment, while crud_history.create_history initializes the field to an empty string. Its expected destination also came from the recipient on the generated intent. | f9ab5baa refetches history by author and comments by history ID through the candidate Nginx. It checks committed history identity/author, comment identity/writer/content and source IDs. Independent expected recipient IDs come from the generated users: follower for history, author for comment, writer for mention. The worker's one accepted slot per intent and three distinct loopback receiver destinations can now be checked against the known users. These are server-backed HTTP observations. Actual previous/current device UI outcomes retain G4 coverage requirements. |
| Medium | Partial bootstrap could leave allocated stores following an inaccurate cleanup-success message. Image acquisition was implicit and the startup budget had incomplete timing. | The release path checks the PG and web labels for surviving containers, networks and volumes even after a partial bootstrap, withholding cleanup success on a residue. Startup explicitly checks the three service digests, runs PG-only and full build/start commands, records observed seconds, and rejects a stage beyond its budget. A failing handoff still requires operational inspection of the preserved objects. |
| Medium | The gate accepted a missing author and lacked per-case inventory confirmation. | It requires a nonempty author and distinct reviewer, unique observed IDs matching the independent required-ID list and the executed total, plus the existing hash checks. Session provenance requires the independently recorded external review. |
| Low | The generic example task result could be reported under an unrelated received-event ID. | The recorded UUID now belongs to the completed event. |

Nine gate tests passed in an isolated scratch projection using python3 -B scripts/tests/test_u9_gate.py. The reviewer verified both HTTP response schemas and the persisted history/comment fields against backend/app/api/api_v1/routers and backend/app/db. VM execution was outside this re-review. Measured startup, runtime effects, physical-device journeys and overall readiness require separate evidence. The current G6/joined-client matrix status is BLOCKED.

| File | Final reviewed SHA-256 |
| --- | --- |
| scripts/u9_stack.py | 35890c5d9ad5dd6c2af9e5efa2da7c8426bb6f0f739ef3242d858142c1d76cf6 |
| scripts/u9_client.py | 326ea39df9bbd842cfd3ee2a6e0b467ea8ff8c2b893ae561db8d8e88d4d6d3d5 |
| scripts/u9_notifications.py | e91d68bee8a9ad3203b5d53d051f5aadd2164ca5eb8c3a76ec0b761ee8d63c72 |
| scripts/u9_receiver.py | 862d2195ddc2258cc3bb1e2c42efb2227f488ef01463f8740906f70268c5d4d1 |
| scripts/u9_gate.py | 49388e42c49af1a1b9554080b370f371d4be67067be4e2884d9851b69de6b1e8 |
| scripts/tests/test_u9_gate.py | 3488998f48667da4a9cc5f58f27423bc8ab60803869a2ba42035feb9eef96f48 |
| .github/workflows/supero-u9.yml | 9592be0a9bdbe98e5f6038001e55bd73bebacea62760f393a9626ce735dd4204 |

The first corrected notifications probe at 5da05757 had SHA-256 `dc955202001da63954c1cd2be28ad5866815a0f2d1237fb8fd2f4b1a96b236ef`. Only that probe changed between the two revisions in this reviewed set.
