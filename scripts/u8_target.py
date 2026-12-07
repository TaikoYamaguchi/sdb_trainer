"""Reconcile new writes, rehearse rollback and admit the proven ES store."""

import json
import re
from u8_fixture import require
from u8_stack import OLD, FINAL, DATA, WRITER, wait, sha
from u8_rehearsal import STAMP_A, STAMP_B, line, original_fields, projection
from u8_recovery import events, restore


def helper(s, store, command, *, data=None, write=False, controls=False):
    mounts = [(store, "/store", not write)]
    if controls:
        mounts.append(("control", "/control", not write))
    s.start(
        "maintenance",
        s.images["elasticsearch", FINAL],
        mounts=mounts,
        user="0",
        offline=True,
        entry="/bin/tini",
        args=["--", "sleep", "infinity"],
    )
    try:
        return s.execute("maintenance", "/bin/sh", "-eu", "-c", command, data=data).stdout
    finally:
        s.stop("maintenance")


def issue(s, cluster, snapshot, cut):
    require(all(re.fullmatch("[A-Za-z0-9_-]{22}", x) for x in (cluster, snapshot)), "invalid ES identity")
    identity = helper(s, "working", "stat -c '%d:%i' /store").decode().strip()
    metadata = [
        "supero-elk-restore-v1",
        FINAL + "@" + s.images["elasticsearch", FINAL].split("@")[1],
        s.volume("working"),
        identity,
        cluster,
        snapshot,
        sha(json.dumps(cut, sort_keys=True).encode()),
    ]
    receipt = ("\n".join(metadata) + "\n").encode()
    helper(
        s,
        "working",
        """test -d /store/_state
test ! -e /store/.supero-u8
cat > /store/.supero-u8
chmod 0444 /store/.supero-u8
sha256sum /store/.supero-u8 | cut -d' ' -f1 > /control/sha256
chmod 0444 /control/sha256""",
        data=receipt,
        write=True,
        controls=True,
    )
    s.report["admission"] = {"receipt_sha256": sha(receipt), "cluster": cluster, "snapshot": snapshot}
    return receipt


def guard_refusal(s, store, case, claimed_store=None):
    def digest():
        return helper(
            s,
            store,
            """cd /store
{ find . -printf '%y %m %u:%g %p %l\n'; find . -type f -exec sha256sum {} +; } | LC_ALL=C sort | sha256sum""",
        )

    before = digest()
    s.start(
        "maintenance",
        s.images["elasticsearch", FINAL],
        entry="/bin/sh",
        args=["/run/start", "eswrapper"],
        mounts=[(store, DATA, False), ("control", "/run/supero-es-admission", True)],
        offline=True,
        configs=[
            ("product-start-verified.sh", "/run/start"),
            ("product-CheckCluster.java", "/run/CheckCluster.java"),
        ],
        env={"SUPERO_ES_VOLUME": s.volume(claimed_store or store)},
    )
    name = s.name("maintenance")
    result = s.docker("wait", s.ids[name])
    require(result.stdout.strip() == b"1", "wrong store was not refused")
    msg = s.docker("logs", s.ids[name]).stderr
    require(b"restore admission mismatch" in msg, "unexpected refusal reason")
    s.stop("maintenance")
    require(digest() == before, "refusal changed storage")
    s.report.setdefault("admission_refusals", {})[case] = {
        "exit": 1,
        "unchanged_tree_sha256": before.decode().split()[0],
    }


def output_faults(s):
    failures = {}
    for n, fault, pattern in (
        (7, "credentials", r"401|[Uu]nauthorized"),
        (8, "tls", r"PKIX|certificate_unknown|certificate validation"),
        (9, "denied", r"403|[Ff]orbidden"),
    ):
        if fault == "denied":
            s.es(
                "/_security/role/" + WRITER,
                {"cluster": ["monitor"], "indices": [{"names": ["nginx-logs-*"], "privileges": ["read"]}]},
            )
        key = str(n) * 32
        # This day has no baseline log index. Its newly created field types must remain compatible.
        record = line("11/Feb/2026:00:00:00 +0000", "/fixture/" + fault) + " " + key
        s.append("access-u8.log", (record + "\n").encode())
        s.start_ls(fault=fault)
        cid = s.ids[s.name("logstash")]

        def observed():
            log = s.docker("logs", "--tail", "180", cid)
            return re.search(pattern, (log.stdout + log.stderr).decode(errors="replace")) is not None

        wait(observed, "actual Logstash " + fault + " failure", 100)
        require(key not in {h["_id"] for h in s.hits()}, "failed output wrote a hit")
        s.verify("container", s.name("logstash"))
        s.docker("kill", cid, check=False)
        s.stop("logstash")
        if fault == "denied":
            s.accounts()
        s.start_ls()
        wait(lambda: key in {h["_id"] for h in s.hits()}, "recovered " + fault + " output")
        s.stop("logstash")
        require(sum(h["_id"] == key for h in s.search()) == 1, "recovered output count mismatch")
        failures[fault] = {"failed_write": 0, "recovered_count": 1, "id": key}
    s.report["logstash_failures"] = failures


def check_mapping_reject(s):
    config = """
      input { dead_letter_queue { path => "/input/dead_letter_queue" pipeline_id => "main" commit_offsets => false } }
      output { stdout { codec => line { format => "U8_DLQ %{[event][id]} %{[@metadata][dead_letter_queue][reason]}" } } }
    """
    s.start(
        "maintenance",
        s.images["logstash", FINAL],
        offline=True,
        mounts=[("queue", "/input", True)],
        env={"LS_JAVA_OPTS": "-Xms256m -Xmx256m", "PIPELINE_WORKERS": "1"},
        args=["-e", config],
    )
    cid = s.ids[s.name("maintenance")]
    try:

        def mapped():
            logs = s.docker("logs", "--tail", "120", cid)
            for row in (logs.stdout + logs.stderr).decode(errors="replace").splitlines():
                if (
                    "U8_DLQ " + "5" * 32 + " " in row
                    and "400" in row
                    and "source.address" in row
                    and "parsing_exception" in row
                ):
                    return True
            return False

        wait(mapped, "mapping rejection with the expected request ID and field", 90)
    finally:
        s.stop("maintenance")


def target_events(s):
    output_faults(s)
    s.start_ls()
    s.nginx_writer(False)
    require(s.http("nginx", "/fixture/new?hidden=1", checked=False)[0] == 404, "target Nginx request")
    s.stop("nginx")
    eq = line(STAMP_A)
    id_a, id_b, id_c = "2" * 32, "3" * 32, "4" * 32
    batch = (f"{eq} {id_a}\n{eq} {id_b}\n{eq} {id_a}\n").encode()
    s.append("access-u8.log", batch + b"invalid synthetic access record\n")
    s.append(
        "access-u8.log",
        (line("01/Jan/2001:00:00:00 +0000", "/fixture/mapping") + " " + "5" * 32 + "\n").encode(),
    )
    wait(lambda: len(s.hits()) == 11, "valid target events and idempotent repeated event")
    wait(
        lambda: sha(b"invalid synthetic access record").encode()
        in s.execute("logstash", "cat", "/usr/share/logstash/data/nginx-rejects.log", check=False).stdout,
        "parse rejects",
    )
    wait(
        lambda: bool(
            s.execute(
                "logstash",
                "find",
                "/usr/share/logstash/data/dead_letter_queue/main",
                "-name",
                "*.log",
                "-size",
                "+0c",
                "-print",
                "-quit",
                check=False,
            ).stdout.strip()
        ),
        "per-document mapping error in DLQ",
    )
    check_mapping_reject(s)
    require(
        s.es("/", user=WRITER, password="incorrect-synthetic", checked=False)[0] == 401,
        "bad credentials accepted",
    )
    require(s.es("/", trust=False, checked=False)[0] == 0, "untrusted CA accepted")
    deny = s.es("/u8-forbidden/_doc/1", {"v": 1}, user=WRITER, method="PUT", checked=False)
    require(deny[0] == 403, "writer escaped the log namespace")
    require(s.es("/u8-forbidden", method="HEAD", checked=False)[0] == 404, "forbidden index created")

    def pipeline_stats():
        result = s.execute("logstash", "curl", "-fsS", "http://127.0.0.1:9600/_node/stats/pipelines/main")
        return json.loads(result.stdout)["pipelines"]["main"]

    before = pipeline_stats()["events"]["in"]
    s.stop("elasticsearch")
    queued_id = "a" * 32
    offline = {
        id_c: line(STAMP_B, "/fixture/in-flight"),
        queued_id: line("01/Jan/2026:00:00:02 +0000", "/fixture/still-queued"),
    }

    def encoded(key):
        return (offline[key] + " " + key + "\n").encode()

    s.append("access-u8.log", encoded(id_c))

    def in_flight():
        stats = pipeline_stats()
        return stats["events"]["in"] > before and stats["events"]["in"] > stats["events"]["out"]

    wait(in_flight, "first offline event in flight")
    # A second request remains in the queue while the worker retries the first.
    s.append("access-u8.log", encoded(queued_id))
    wait(lambda: pipeline_stats()["queue"]["events_count"] > 0, "persistent queue during outage")
    final_size = s.execute("client", "stat", "-c", "%s", "/u8/logs/access-u8.log").stdout.decode().strip()

    def checkpointed():
        checkpoint = s.execute("logstash", "cat", "/usr/share/logstash/data/nginx.sincedb")
        return any(
            len(row.split()) >= 4 and row.split()[3] == final_size
            for row in checkpoint.stdout.decode().splitlines()
        )

    wait(checkpointed, "input checkpoint past both distinct offline requests")
    name = s.name("logstash")
    s.verify("container", name)
    s.docker("kill", s.ids[name])
    s.stop("logstash")
    s.start_es(FINAL, "working")
    s.start_ls()
    wait(lambda: len(s.hits()) == 13, "both distinct offline events after killed Logstash")
    before_replay = {}
    for service, rows in (("elasticsearch", s.hits()), ("kibana", s.search())):
        before_replay[service] = {}
        for key, raw in offline.items():
            recovered = [h for h in rows if h["_id"] == key]
            require(
                len(recovered) == 1
                and recovered[0]["_index"] == "nginx-logs-2026.01.01"
                and projection(recovered[0]) == original_fields(raw),
                "distinct pending event lost or altered before replay in " + service,
            )
            before_replay[service][key] = {"count": 1, "fields": list(projection(recovered[0]))}
    s.append("access-u8.log", batch + encoded(id_c) + encoded(queued_id))
    # An explicit final distinct event fences the earlier reread in this single-worker fixture.
    fence = (line(STAMP_B, "/fixture/fence") + " " + "6" * 32 + "\n").encode()
    s.append("access-u8.log", fence)
    wait(lambda: "6" * 32 in {h["_id"] for h in s.hits()}, "post-replay fence")
    s.stop("logstash")
    hits = s.hits()
    require(len(hits) == 14 and events(s.search()) == events(hits), "target Kibana/ES discrepancy")
    by_id = {h["_id"]: h for h in hits}
    require(
        all(projection(by_id[i]) == original_fields(eq) for i in (id_a, id_b)), "equal-looking events changed"
    )
    require(
        all(projection(by_id[key]) == original_fields(raw) for key, raw in offline.items()),
        "outage event changed",
    )
    require(len(s.search("2025-12-31T23:59:59Z", "2026-01-01T00:00:00Z")) == 4, "UTC boundary mismatch")
    require(
        len([h for h in hits if h["_source"]["url"]["original"] == "/fixture/new"]) == 1, "live request lost"
    )
    require(
        s.field_contract("nginx-logs-2026.02.11") == s.report["legacy"]["fields"],
        "new daily index field types changed",
    )
    typed = [
        {"match_phrase": {"log.file.path": "/var/log/nginx/access.log"}},
        {"match_phrase": {"url.original": "/fixture/equal"}},
        {"match_phrase": {"http.request.method": "GET"}},
        {"term": {"http.response.status_code": 404}},
    ]
    require(len(s.search(filters=typed)) == 5, "historical Kibana field search no longer spans new requests")
    index = "nginx-logs-2025.12.31"
    require(
        s.es("/" + index + "/_alias") == s.report["legacy"]["aliases"]
        and s.es("/" + index + "/_settings?filter_path=*.settings.index.lifecycle")
        == s.report["legacy"]["lifecycle"],
        "legacy aliases or retention changed",
    )
    s.report["target"] = {
        "count": len(hits),
        "utc_window": 4,
        "bad_password": 401,
        "untrusted_ca": "refused",
        "forbidden_write": 403,
        "parse_reject": True,
        "mapping_dlq": True,
        "queued_at_kill": True,
        "equal_request_ids": [id_a, id_b],
        "before_source_replay": before_replay,
    }
    s.stop("kibana")
    s.stop("elasticsearch")
    return hits


def qualify(s, cut, baseline, original, bridge, cluster):
    print("Target ingestion, failures and restart", flush=True)
    expected = target_events(s)
    s.execute(
        "client",
        "sh",
        "-ec",
        "mv /u8/logs/access-u8.log /u8/logs/identified.sealed && chmod 444 /u8/logs/identified.sealed && cp /u8/logs/identified.sealed /u8/replaylogs/access-u8.log",
    )
    raw = s.execute("client", "cat", "/u8/logs/identified.sealed").stdout
    require(
        sha(s.execute("client", "cat", "/u8/logs/legacy.sealed").stdout) == cut["sha256"],
        "sealed legacy history changed",
    )
    s.start_es(OLD, "rollback")
    restore(s, False, baseline, original)
    s.start_kb()
    s.start_ls(queue="replayqueue", replay=True)
    wait(lambda: len(s.hits()) == len(expected), "rollback replay")
    s.execute("client", "sh", "-ec", "cat /u8/logs/identified.sealed >> /u8/replaylogs/access-u8.log")

    def caught_up():
        stat = s.execute("client", "stat", "-c", "%s", "/u8/replaylogs/access-u8.log").stdout.decode().strip()
        pos = s.execute("logstash", "cat", "/usr/share/logstash/data/nginx.sincedb", check=False)
        return any(
            len(row.split()) >= 4 and row.split()[3] == stat for row in pos.stdout.decode().splitlines()
        )

    wait(caught_up, "rollback replay file offset")
    s.stop("logstash")
    require(events(s.search()) == events(expected), "rollback changed IDs, fields or time")
    s.report["rollback"] = {
        "version": OLD,
        "count": len(expected),
        "raw_bytes": len(raw),
        "segment_sha256": sha(raw),
        "repeat_replay": True,
        "snapshot": original,
    }
    require(
        s.execute("client", "cat", "/u8/logs/identified.sealed").stdout == raw, "sealed retry changed source"
    )
    s.stop("kibana")
    s.stop("elasticsearch")
    guard_refusal(s, "working", "unadmitted restored store")
    receipt = issue(s, cluster, bridge, cut)

    def install_receipt(value):
        helper(
            s,
            "working",
            "cat > /store/.supero-u8; sha256sum /store/.supero-u8 | cut -d' ' -f1 > /control/sha256",
            data=value,
            write=True,
            controls=True,
        )

    # Trusted but incorrect UUID, on the real admitted inode with a matching digest.
    install_receipt(receipt.replace(cluster.encode(), b"A" * 22))
    guard_refusal(s, "working", "wrong committed cluster UUID")
    install_receipt(receipt)
    helper(s, "working", "printf invalid > /control/sha256", write=True, controls=True)
    guard_refusal(s, "working", "revoked control digest")
    install_receipt(receipt)
    guard_refusal(s, "original", "legacy data")
    guard_refusal(s, "empty", "empty data")
    helper(
        s,
        "wrong",
        "mkdir /store/_state; touch /store/_state/segments_1; cat > /store/.supero-u8",
        data=receipt,
        write=True,
    )
    guard_refusal(s, "wrong", "copied receipt on different inode", claimed_store="working")
    from u8_compose import normal_entry

    normal_entry(s, expected)
