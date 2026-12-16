# Independent Python control review

Session /root/server_control reviewed 8f4345c30f2b21a7ddc7b6c9ee688993379da8b1 for issue #14. Scoped control PASS, 99/100. No blocker to submitting the plan for independent review.

1. High release blockers. Strict HTTPX exited 1 with an empty report. Firebase Admin 7.8.0 requires httpx[http2]==0.28.1. G1/latest, G3, G7, signing, devices, providers, operational recovery, load and auxiliary evidence remain open.
2. Medium provenance obligation. The 104 installed versions match December 12, but image identity, psycopg2 RECORD and extension differ. The fresh solve advances eight transitives and excludes base pip. Compare all graphs, archive, compiled and installed provenance. Twilio and HTTPX lack explicit Python 3.15 classifiers.
3. Low reproducibility finding, −1. The original prepare.py calls ../u9-services-b81e03a4/project.py relative to its own directory. To reproduce, put the bundled project.py there. Their SHA-256 is 09e39befb35391a1459c9726de766eac47256929daf87464b09ec609cda917d6. The offline synthetic JWT projection must also match its historical receipt.

Verified all 30 manifest members at 22c4192c185e8d3a4f0857f26abaa3b308e30ca06c9e6156e324765bd345a854. Preconnection record 9ba6d2253c5048051d91513b80a2f9d1d981257671260b9ff6e4b544cc7064d6 shows 75 refusals and one disabled Firebase control. Effect counters were zero. All 52 original identities including seven safety cases passed on both PG12 and PG19 with 20 warnings each. Reparsed cached and no-cache runs. Result hashes 8f327538264fa8bf333f5c58086b0ff25ec8c3a66827cbd970f847f61b1ac713 and 54c431f7949e1b4f1bcc7cfcbce63b0e0d03abeeb59287beaef3b7bc9cea8009.

Both solves have 26 requested and 103 selected packages. Only the four requested versions changed. Matched selected URLs and hashes against the 11-version, 22-archive registry receipt 9a135b5f8742b694afd000a28495c2657635627115a486d85e9c6f87bf72e5d9. Candidate requirements SHA-256 86152a89d532fcc5224ae1ec421cb0cb4b015485d66d3a9788c879ee35c62793.

Correctness 30, contracts 25, failure handling 20, testability 14, scope 10. Read-only Git, source, archive, SHA-256 and JSON/log inspection. No independent runtime, registry fetch, Docker, database, provider or CI execution. No-cache installed inventory was pending at review. No candidate, release or publication approval.
