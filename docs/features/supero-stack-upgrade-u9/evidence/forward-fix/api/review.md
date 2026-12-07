# Independent predecessor API verification

**Approved for the scoped Linux client/API rehearsal, 100/100.** Session `/root/g7_api_review` verified revision `961f098f645fa63ee6f0565c3b534130d401ab3c`, tree `ea8f2c705415ca46c5701d994eadbb62d34c6a88`. Its independently compiled executables matched the three submitted executables byte for byte. The positive rerun exited 0 with ten client observations and seven SQL cutoffs. The earlier review at e5418a10 found one low-severity issue in reporting an interruption. The author added a separate completion status. The reviewer interrupted a new run during the GCM repaired-client read. That process exited 1 with six client observations and five SQL cutoffs. It recorded `incomplete` and successful cleanup. The finding is resolved.

| Evidence | Reviewed SHA-256 |
| --- | --- |
| Client program | `577a39f7a6e87fb6c5ecb9f9b8194cc3081cc24c149642d9a016c66328992c70` |
| Client preparation | `7560b2f8da77d16483f3a79f863f84cd12cf9fcb6ef2af106bc4723b20591680` |
| Rehearsal driver | `e705c85c7992e1fa8a96e29222dfbdada34f5962afa90ce86ab155c4e46a43f3` |
| [Author receipt](receipt.json) | `77f13b6545ea9c8795278565768afe4599c68a64fffd18dd0d69a1ace3e571ab` |
| [Independent successful replay](independent-positive.json) | `92f8880d527ce4968c1b0d6ad6ad8a2092b42516743cd66d6fe4365aa537820d` |
| [Independent interrupted run](independent-interrupted.json) | `5025c2d612ab5e706ca07c21b4b77f7f94b53ce8da7888518dda6d8929dcdd9f` |
| Fault injector executed in review scratch | `33389358e0d70124e129e055f5bcf23ecdaf7a26fc2d4643dad9ded6726556be` |
| [Reproduction instructions](replay.md) at `21898b4d8f970be596c4174ee5ab480d722833e4` | `aec253f4b890eb84e88f283be30b19a1440b9c5adb536025076d09bf4148252a` |

Both clients reopened the original row after the repair changed the name and weight. The independently queried DB retained row IDs 1 and 2 and the expected complete nested routines. Source checks covered the 79 packaged application files and 99 frozen Python distributions. The reviewer confirmed zero leftover containers, volumes and networks for the successful and interrupted projects. Following review, the operator stopped and deleted the dedicated VM and its data, and confirmed its socket was gone. Android UI, actual APK-to-predecessor transport, physical devices, signing and provider behavior are outside this measurement.
