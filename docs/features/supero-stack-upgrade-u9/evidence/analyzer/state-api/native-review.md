# Independent review of hosted native evidence

Session `/root/g3_native` reviewed product `14179043e3977a947bb36890bd117e2eb77bf829`. Scoped native evidence approved with no scoped blockers.

1. Release remains blocked. Job 153065436884 passed 64 plus 12 preconnection checks and 11 verifier tests. Qualification exited 1 with G1 and G3 failures and 13 blocked groups.
2. Low, one point deducted for testability. Android displayed 52 distinct expected names with 61 passes. iOS displayed all 61. No unexpected names.
3. Android job 153073244284 verified APK and AAB signatures, API 24 first and cold launches and cancellation in distinct processes. The paired archives show Guava 31.1 to 33.8.0. Attempts 1 and 2 retain their Maven 429 failures.
4. GCM 153065437066 and CBC 153074683992 used matching signer pairs. Both exercised outage and retry, restore, expiry, logout, cold revocation and timer removal on API 30. Job 153074685880 duplicates the first GCM log and counts once. The first CBC attempt retains its 429 failure.
5. iOS 153065437279 verified 44 simulator and 42 unsigned device Mach-O images, 26 registered plugins, Git locks and floor 15.0. All nine log records, four ZIPs and 20 archive members matched the supplied hashes.

Correctness 30/30, contracts 25/25, failure handling 20/20, testability 14/15 and scope 10/10. Score 99/100. Read-only Git, SHA-256, raw logs, Python event and ZIP verification. No independent build, GitHub refetch, signed-device, provider, field or publication review.

```text
145b5663b9d7fae83836064b0a5a10d15a586a1480ccbe3863f083140ebf5693  hosted.json.gz
d164d740418f901a79d4e214b7f1782d333fea5585021cc696101163d26f23cc  hosted.sha256
8e15d13afd052bd3aa6e06a087d7ad22fc2eaa437c8e8ebefd1c6e9b5ed4b165  snapshot.json
87b954176c908fdc7324edee33bbcd4abb7be8b27c1c7da13dc9d957ec6e0576  APK
9feb0ee2020e04e90f83581c809aa2ea6127b4c94440d706cd80f639afcc130b  AAB
```
