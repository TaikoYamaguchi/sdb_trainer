# Independent worker and recovery review

Session /root/uv_worker reviewed 45ae071d2358442a9b59a23f4ac12f56deee8e6b against the U5 decision and U9 plan. PASS, 100/100, no findings or deductions.

| Artifact | SHA-256 |
| --- | --- |
| workers.tar.gz | 6aaedf7be2e40adce7fbb96b3478debe3344ffe9ba3ea293276ba8556f15dbee |
| workers.md | efd51b06b393c643d3ab79a9fa45f4f15b57b7a1f9912a342c5882492892bb47 |
| ../../recovery.md | 5faa44bee266668e1dec2033df98060e07c0aafd320aae215647a60f7aae1659 |
| g6-observations.json inside the archive | bebd1591e0f81ab8215e854ae4051f29bf41a3e1113e5e9905a43ebf5c55a9ac |

The reviewer matched 205 archive members to the manifest and scratch, ten distinct live runners to the candidate image and 91 staged inputs, zero failed setup checks and ten cleanups. The expanded 33-intent run recorded 73 attempts and 37 acceptances. All nine multiple acceptances followed uncertain prior acceptance. Eight intents exhausted without acceptance. Three recovered broker losses each resulted in one send and one acceptance. All 99 duplicate and terminal messages were acknowledged once. The terminal samples 265.269619 ms apart matched. The 12-intent basic run recorded 25 sends and 13 acceptances.

Both overlays showed nine refusals, two 206 responses, a view delta of two and cleanup. Drain and backlog counters ended at zero. The reviewer verified Redis backout cleanup, synthetic credential isolation, the exact six-file inverse tree and six restored tests.

Read-only Git, archive and scratch verification. No independent runtime, DB, Docker, network, provider, device or CI execution. Joined, load and publication reviews remain separate. G1, G3, G7 and field blockers remain open.
