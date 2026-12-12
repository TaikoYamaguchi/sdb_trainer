# Statistics order verification

Independent reviewer `/root/statistics_product_review` evaluated `552228c148800f28889f642319ca55fb10ac8f3a` and `3730d61eb2294aeeb71cb8096db16e086a07a85f` against issue #14's exercise edit decision and the reviewed parent-order plan. Both matched 243 diagnostic tuples, with only the known async-context removal, and all 61 original cases passed. The selection revision recovered the all-feed-only and removed-before-submit controls. It still sent a stale value after an authoritative read and an unconfirmed reorder with indistinguishable fresh slots. At 3730d61e the 33-case real FriendHistory entry replay passed, including retention of authoritative 49 on an unambiguous reorder, withholding an ambiguous reorder and explicit resubmission using fresh 17/49 values.

**High.** The parent still displays and submits from its originally supplied row when a real provider refresh replaces its objects. Actual test sequence: child weight 23, submit, Back, reorder in parent, perform real getdata/getHistorydataAll with new same-key objects, release the first acknowledgement, then press 완료. The live cache had f1=23 and f2=17. The second request's list was [f2=17, f1=10]. Repeating with both refreshes returning zero rows still sent the stale second request. The original widget no longer identifies an eligible instance in either case. Use the fresh owned presenting feed or withhold a stale write when its target no longer exists.

| Test output | SHA-256 |
| --- | --- |
| 552228c1 real parent cases | a4f3ae984442f38d1a7735bfbec1710989661470427965b3bba43099689c621a |
| 552228c1 repeated-signature control | 0a3e1058a9f8a20578e2cefa71ccfc2fed4c4ff801756df2657edd22b993c9b4 |
| 3730d61e real parent cases | e01f62b0ceb395232a517be0f9006265cbf2c3400476ca7e6fdc752dd3443ce5 |
| 3730d61e parent row replacement and removal | ed8303417b952c6fb93874848023169eca3c396c4d2bc72c6e5396a0e1cc943a |
| 3730d61e author's actual editor fixture replay | 229729c8e8a88ad6cbaf74b8251f4e11de1b0023e08268bd9b57473d56bdf100 |
| 3730d61e tracked analyzer and original cases | 5f51ef4e2f165948e4f28aa6c2bfdecb66e66e966e1bd4b5f5e48b37c42946f6 |
| 3730d61e compatibility experiments | 409c13859bdd283bdeba46415114657c3c4cbf6260c9858ebf7fcd0384142924 |
| 3730d61e preconnection and qualification commands | 4678b8f31680b8673e8fa3f8ceb0cc3d301cbb5f90830f552ab86a5057a515dc |

**Verdict.** Needs revision, 85/100. Deduct 15 points for parent completion after replacement or removal of its cache record. The 3730d61e reverse patch rehearsal independently restored the original Flutter tree, reproduced 244 infos and 61 ordinary passes, and passed six real parent baseline controls. The local U9 gate still failed G1/G3 and reported 13 blocked groups. These Flutter test results use delayed synthetic receivers, local caches and simulated navigation.
