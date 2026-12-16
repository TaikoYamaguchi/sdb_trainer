# Review before the Android push

At 57ce252e80f498ac6eca72d2bb775e975995933a against 8a6dcfc83343c3ba387b1dfe299fa827d86f790e, /root/maven_product found one low observability issue. A failing command ran finally but skipped the removal message. No medium or blocking findings. Scoped PASS 99/100, one point deducted for missing failure-path evidence. Verified all five product blobs, 25 offline and 13 control archive members, eight fresh Central downloads, wrappers, SDKs, negative cases, release inputs, triggers and inverse. No independent build or cache extraction in this review.

The separate /root/maven_offline review passed 100/100 without findings. The reviewer reran both complete-seed cases, three plugin cases, checks.py, triggers.rb and actionlint. All five rerun summaries matched. Each complete set made zero requests for pinned files. The plugin made four Kotlin requests without module metadata and two cold. Rechecked 12 observations, ordinary fallback, missing activation, invalid input handling, cleanup, inverse e78c5f666259b5af26c54f68790de02d9aa46f7a, G0 and gate receipts. No independent backend execution.

Both reviewed the following SHA-256 inputs. Neither reviewed hosted results or approved qualification.

- Product manifest 4bccdea8c365b96519a403ea6f2e25b077f10a0aa4c8e225bdcc8974677aa1aa
- [Offline evidence](offline.tar.gz) 0cb0acdd811ba5b3741137acf7850815c16ba467efb833b95aab799cfd8c0e2d
- [Control](control.tar.gz) 20d5bd35b835e657625a9bc8f12fb08994554c8fada60b420526efd7cb6c3033
- [Amendment](plan.md) 993100e28faa20df2f34f9648eda048ee928ac7bf1481ba35cf44cc8e898a0fb

## Correction before execution

Both sessions independently re-reviewed a00c3acde03c1aa627a1a7646ed70d7cf2fe7533. Scoped PASS 100/100 each, no remaining findings, blockers or deductions for a single combined Android push. The [manifest](corrected.sha256) 9a31abc4b0e58b19d1320f42ce8ffc449851aa2c37eae0171da34876ff882e97 and all 22 [receipt members](corrected.tar.gz) dc272b08c20dc87bafa53dbbf5e43939d81f4901acd9b3a59ef4a3e1b1a8be11 were verified. Only reuse.py changed to 2ac619a9966cb06a3d35b4c8d3be0eb5dc04a9e3de96989dd204f6c032bf1a8d. Cleanup and reporting now run in finally. All nine Gradle and plugin comparisons retain observations and request multisets. The checks cover failure exit 23, missing activation and successful activation for both SDKs. The offline reviewer repeated negatives, triggers and a failure after activation that preserved exit 41 and removed the hook. Both checked inverse tree and trigger scope. No fresh independent full Gradle execution during correction review, hosted results or field verification.

## Product publication

Session /root/maven_remote independently confirmed four commit parents and trees, required master ancestry, GitHub branch, ls-remote and 12 changed blobs at a00c3acde03c1aa627a1a7646ed70d7cf2fe7533, tree 1d05d745335f943ab7c2fd598efd7d4b2d8c3bfb. [Remote manifest](remote-a00c3acd.json) e40464143bec1ed72ebd343a4cf693f003959aa3796962d941881980a8b2587c. Only update 49812036466, forward 49812037794 and qualification 49812036514 started, five jobs, attempt one. No intermediate or iOS runs. PASS 100/100, no findings, deductions or scoped blockers. Dispatch and bytes only, no job results, device or qualification credit.

## Hosted observations

Independent session /root/maven_hosted verified a00c3acde03c1aa627a1a7646ed70d7cf2fe7533 against all five freshly downloaded GitHub logs, run IDs, attempts, steps and heads. [Hosted records](hosted.json) e6461117c61fb97df87ca33ffd6abc306472252ddd726c7d7b194a0ef558a474 and snapshot.json 547f46b888fd2d35b5f085d997be8a85bc26227b7aa86fe10d94a12961748f87. Evidence PASS 100/100, no findings or deductions. Both CBC jobs admitted eight files and both GCM jobs admitted five. Activation and removal confirmed for all four. No logged 429, throttle retry, uploaded artifacts or unrelated runs. Four distinct job signers. Each update verified ten processes, both account states, channels, timer removal and two uninstalls. Only the forward-only step was skipped in each ordinary update. Each repair verified the expected failing control and successful repair, five processes, APK, signer and UID continuity, downgrade refusal, one create and edit, two reads and one uninstall. API 30 isolation and cleanup markers present. G0 and 11 checker tests passed before exit 1 with all 18 decisions unchanged. No hosted request counts, causality, independent VM destruction, physical, provider, production or iOS disposal proof. Qualification remains blocked.
