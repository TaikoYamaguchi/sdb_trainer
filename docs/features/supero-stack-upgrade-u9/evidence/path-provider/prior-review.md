# Independent workout regression on the direct path_provider candidate

**Verdict: approved for the three archived workout suites, 100/100.** Reviewer session `/root/prior_cases`. Candidate `e83f21ae48e5ff411dffcfecbb35847365e6c1fa`, workout publication `095cd47410cf87eca05cdbf60067c4125db85e38`, original workout product `81c9b73a501ae8c9cd4793bec30aaaa15e70a485`. The candidate and published control have the same application source tree `c052ce43aee352bbfadac969c0049151d2c7deed` and test tree `4875ab4dafd22c0a333a358023479a8c5ca55cfa`.

## Findings

No blocking or lower-severity regression was observed. All 201 case identities and outcomes matched the prior publication, with zero skips. There are no unresolved findings within these suites.

| Contract | New independent observation |
| --- | --- |
| Actual workout routes, deferred callbacks and lifecycle | All 90 cases passed. Receiver records matched the previous observations except 29 elapsed-workout-time fields varying by exactly one second. Each recorded difference was confined to a workout request body's integer time. Existing fixture assertions about acknowledged and submitted values passed. |
| External public interfaces | All 78 widget/provider cases passed. Eight former library interfaces were reconstructed from `4ab33ae6338b98646382c72388f214e4b96ad91a` and exercised against the candidate with the archived callers. Machine analysis of the three external-caller fixtures exited 0 and reproduced the same two argument naming infos at lines 23 and 24. |
| Concurrent writes, pagination and detached callbacks | All 25 documented fresh-process invocations passed: 20 workout ordering cases, nine pagination cases, one virtual dispatch case and three detached callback cases. Each invocation matched its published command and exact case identities. |

I extracted three archives from the candidate Git objects and compared every member with the published manifest. The 97 route members, 139 compatibility members and 87 overlap members matched. Each suite used a separate empty U3 synthetic projection, the pinned Flutter SDK, offline enforced resolution, restored tracked analyzer options and an outbound-network sandbox. The final projection hash check verified all 626 manifest paths in each copy. The canonical lock was `5f4e36b64b1de3b1d1b91b2775b08bdb3ac59baac9815ae1f39d76acc2d6b35a`. Fixture files existed only in those scratch copies.

Score: 25/25 candidate and archive provenance, 25/25 route behaviors and recorded receiver outcomes, 25/25 public interface and compile controls, 25/25 concurrency and pagination. No deductions. The three suite commands used `flutter test --no-pub --machine`, including the 25 individually recorded filters. The static caller command was `dart analyze --format machine test/all_workout_interfaces.dart test/public_workout_consumer.dart test/public_workout_provider_consumer.dart`. The adjacent machine receipt records all command arguments, observed identities and raw stdout/stderr hashes.

Input manifest SHA-256 `986baa81016c8b4ef79f9a220c9c7fe23bb1e88ea6b976015cc40d7665bd5bc9`. Machine receipt SHA-256 `cc58f52b3fd62a365bd025fac42e776a88bdeee9533862881439d517dc87c31f`. Raw logs and the input manifest are in `PJ/scratch/u9-path-prior-b81e03a4`.

This verification exercised synthetic repositories, platform services and receiver fixtures. It covers the three named regression suites. Native builds, dependency graph equivalence, rollback, the ordinary app suite, signed physical devices, real providers and operational qualification require their respective evidence.
