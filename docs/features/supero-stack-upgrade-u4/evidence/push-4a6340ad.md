# Independent recheck of push cleanup at signed-out startup

**Verdict. All six requested synthetic behaviors passed at `4a6340ad3cc0691d3ebc0104a12c4eb7fa871be3`.** The six committed push tests also passed. Independent reviewer session `/root/u4_spec_validation`. Git root tree `78d0a14b4d38a56032c23c20fd15018e4e8ac2f3`, Flutter tree `a415754a422a997292e398f48686bee69184a262`. No remaining failure in this focused review.

| Scenario | Observation |
| --- | --- |
| Revocation while the push receipt read fails | Exactly one durable local session revoke. |
| Restart with B signed in and A's unacknowledged bind | Native auto-init disabled, unregister requested once, no replacement registration. |
| Android delivery predates the newly acknowledged interval | Zero local notification shows. |
| Durable account generation changes during the registration reply | The old receipt remained non-active and the compatibility FID stayed absent. |
| Confirmed account deletion with successful native release | DELETE occurred once, no subsequent PATCH, one unregister, released receipt. |
| Cold start with A's pending bind and a revoked session | The real initializeAppServices entry requested native auto-init disable and disabled foreground presentation. Native unregister was called once. The test held its result and confirmed that bootstrap returned and AccountSessions.begin issued a valid local login attempt for the persisted revoked generation. No permission prompt, new registration or storage mutation occurred. Releasing the mock native callback detached the unregister listener. |

The new startup test uses a revoked account at generation 4 and a pending push binding at generation 3, leaves the global push capability enabled, and supplies the synthetic Kakao metadata, Firebase Core, notification platform and storage dependencies. firebase_fcm.dart lines 60–95 identify the receipt and schedule native cleanup without awaiting it in the app's startup chain. Session.begin was exercised before the held native completion. The test did not attempt provider login.

## Replays and evidence

Frozen offline pub resolution passed. The six reviewer tests passed in both concurrent and ordered runs, exit 0. The first attempt reached five passes and failed while setting up the new test's Firebase Core fixture. The stock mock supplied a conflicting preloaded default app. A scratch-only mock starts empty and echoes the synthetic options passed by initializeAppServices. This allowed the new test to reach the pending receipt. The prior deletion fixture gained empty SharedPreferences for the new production bootstrap dependency. The logout fixture kept the previously documented callback-signature adapter. The prior failure inputs and assertions were unchanged.

- `ordered.log`, the six individually named reviewer checks, SHA-256 `5c05049f819d6c45b361f77ed70c7c85a8c40572a17b3d11507a316d5ef0a00a`. `existing.log`, the six shipped push tests, SHA-256 `4205e594a2e238f2c3833e96ebad45d4b1426a36458b7cb7d77fad0fdef4686d`.
- `reviewed-source.sha256`, raw target file hash manifest, SHA-256 `1bbe93bdf2bbb8b1a123ee665a73c27d479d2585734cc7df482ad4378bbdfe87`. main.dart `f1a1da584fe12b293607c648c6e4facfd6c4fba4dc82ad2761f5f52027949be8`, firebase_fcm.dart `dc3f2e6018bd9ca26b48c31b17cade8848858a21e5e1992590bd15c8415c5d7a`.
- Approved spec SHA-256 `30d1d787fb599d9c0eb148aa71e0d9a0a973485e4c266717437e3b0689a51273`, plan `cae0db9e638308449b5930f53dc82d2f6d3ac9b5e3085a3b3fb6402505f9bcfb`. The scratch projection used the established allowlist, synthetic app configuration and frozen dependency cache. `projected-target.json` SHA-256 `ecef0a91c87ca851856f8df637f35b51cf7e4f5a03fd2c4ef8d17a18e54643d4`.
- `reviewed-tests.sha256`, reviewer fixture manifest, SHA-256 `2f2e346e9fc9dad5dd09f0d69abd2fab58801e88e357de41ba9e1c77b334792e`. The new `work/flutter/test/review_signed_out_startup_test.dart` SHA-256 is `1c110859eae2fea1eebae0cce65c0a722aea465bb2e22d5657f5d50b98fdd03e`.

## Limits

These results check application behavior through synthetic platform callbacks. Actual OS tray suppression, pending messages already queued by a provider, device delivery, signing, same-signer upgrades, and remaining G3/G4 rows need their own platform evidence. No production or provider network, product edits, gate commands, or publication were involved.
