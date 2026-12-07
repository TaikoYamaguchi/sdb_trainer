# U8 independent focused tests

**Verdict: passed.** Reviewer session `/root/fixture_review` tested commit `9beadd8ffa5478c36c8dbbaecfba12f03cb29d17` in the mono-spec `focused_tests` phase. No unresolved findings. Two impossible calendar dates followed the date-rejection path, a malformed record followed the syntax-rejection path, and valid leap-day events retained their UTC timestamp and request identities. This phase has no numerical scoring rubric.

## Existing end-to-end evidence

Both the [author](evidence/author-runtime.json) and [independent](evidence/independent-runtime.json) receipts cover the three real service versions, the source and bridge snapshots, and restores to three fresh stores. Both show two successful Upgrade Assistant checks, a two-document reindex, actual TLS/credential/privilege failures, two distinct outage events recovered before replay, 14 events after rollback replay, six failed storage admissions and 15 searchable events through the restored reader after ordinary Compose startup. The independent receipt hashes to `1990e31ca7363039e0bbb7d1e89c80ee19075127350c5435027226388a3eed20`. Its malformed-line test left the invalid-calendar branch unexercised.

All 17 reviewed files passed `shasum -a 256 -c docs/features/supero-stack-upgrade-u8/evidence/qualified-files.sha256`. The manifest hashes to `24bf50db9e0f89c2980febb866b9d6c98c4e5094bf696317b3065e1f3556a9ac`, the full Logstash configuration to `a10c7de1c3e1dbe00f3f62bc422e8233b298f3f5a437543556ae4fd11ba62b79`, result.md to `b900524f4823483be3772f821956d21b13c0edbd00e45e2f61e6e151ddd88f05` and runtime-review.md to `455ddea806e29dbced963dd7c783fe59f06d82487cde98e2714fc43b95545578`.

## Offline execution and assertions

The focused run retained the exact filter, conditional reject routing and file-output codec. It fed events through stdin and captured accepted events as JSON lines on stdout. The six input records cover four test cases. Each physical line ended in a single LF.

```python
def event(stamp, digit):
    return f'192.0.2.19 - - [{stamp}] "GET /fixture/date HTTP/1.1" 200 37 "-" "-" "192.0.2.19" {digit * 32}'

rows = [event("31/Apr/2026:00:30:00 +0900", "1"),
        event("29/Feb/2025:00:30:00 +0900", "2"),
        "not a combined access line",
        event("29/Feb/2024:00:30:00 +0900", "3"),
        event("29/Feb/2024:00:30:00 +0900", "4"),
        event("29/Feb/2024:00:30:00 +0900", "3")]
stdin = ("\n".join(rows) + "\n").encode()
source = open("logstash/logstash.conf").read()
pipeline = ("input { stdin { codec => line } }\n"
            + source[source.index("filter {"):source.index("    elasticsearch {")]
            + "    stdout { codec => json_lines }\n  }\n}\n")
```

| Observed disposition | Independent assertion |
|---|---|
| April 31 | Exactly one diagnostic. SHA-256 `aef7dadcbf642974703e3be7166588a20418d3920475494992ab5a5fdc217241` and tag `_dateparsefailure`. |
| February 29 in 2025 | Exactly one diagnostic. SHA-256 `0c283cb920bd35a3716986a06577b334bbdb6628d5a747a0181bce5118666c2e` and tag `_dateparsefailure`. |
| Malformed input | Exactly one diagnostic. SHA-256 `225330bc8a1edb833d63fb11c181c405ded1be81879036103d8ec9608a573db1` and tag `_grokparsefailure`. |
| Valid February 29 in 2024 | Exactly three accepted events with ID digits 3, 4, 3 repeated 32 times. Each carried `2024-02-28T15:30:00.000Z`, HTTP status 200 and the legacy logical path `/var/log/nginx/access.log`. |

Each diagnostic matched the literal `rejected <SHA256 of raw line without LF> <tag>`. The diagnostic file contained exactly three lines. The distinct ID control and repeated ID preserve the input identity that the real ES output uses for deduplication. The offline stdout sink emits every accepted occurrence. Actual indexed counts and replay idempotence are covered by the end-to-end receipts.

## Command and cleanup

The subprocess environment contained PATH and `LANG=C`. The harness required the private socket's real path, verified the daemon identity `colima-u8 linux aarch64`, checked the cached ARM64 image metadata and verified that the randomly selected container name was free. The following shell rendering gives the Docker process arguments. PIPELINE denotes the exact Python string above, including its final LF.

```sh
d() { docker --config /Users/chanwook.lee/PJ/.u8-3b0a485a/cli --host unix:///Users/chanwook.lee/PJ/.u8-3b0a485a/c/u8/docker.sock "$@"; }
NAME=supero_u8_2de660d20125c372_focused
LABEL=supero.u8.focus=2de660d20125c372
IMAGE=docker.elastic.co/logstash/logstash@sha256:f5a6622629188d48b9e45ddc659384b35e097931ca2ea09df4394508ba900c21
CID=$(d create --pull never --interactive --name "$NAME" --label "$LABEL" --network none \
  -e LS_JAVA_OPTS='-Xms256m -Xmx256m' --entrypoint /usr/share/logstash/bin/logstash "$IMAGE" \
  --log.level error --pipeline.workers 1 -e "$PIPELINE")
d container inspect "$CID"
d start -ai "$CID" < stdin.log
d cp "$CID:/usr/share/logstash/data/nginx-rejects.log" -
d container inspect "$CID"
d rm -v -f "$CID"
d ps -aq --filter "label=$LABEL"
```

The harness verified the exact name, label and container ID `7707aed4ade3286c8d573502d0158a33d7832b6c85e7c192b77ad202515bca61`, an empty mount list, disabled privilege, no published ports and network mode `none` before startup and removal. Logstash, the Python assertions and all the listed Docker commands exited 0. The final label query returned no containers. A preliminary Docker format query exited 1 because the image has no Config.Volumes key. A JSON inspection verified the absent key before fixture creation.

| Checked bytes | SHA-256 |
|---|---|
| Extracted filter | `05dc3c1a2b6df70defb28e6023ea874049afd1e67f630553f56f2cd3d794fea7` |
| Executed pipeline | `e8d275df1f030c74c4a1e3eb38c29d8885153395505f171dbb5949bc74208755` |
| Six input records | `89a9f1684d565d63bb25ae65cb76730cc235605d8df048de984992982f0c8020` |
| Diagnostic file | `9f4d80ecb633fabcac9295eeb06fc66b0057e215649ec12160822166e7c973bb` |
| Captured startup/event stdout | `0bbc928a9257d19432118d5b8029e010790411e9b58477beb7973841530fd000` |

Private synthetic inputs and outputs were retained under the dedicated VM workspace's share directory named for this test. This focused run exercised Linux ARM64, one worker and isolated filter/output routing. It made no ES or Kibana connection and created no persistent Docker volume or network.
