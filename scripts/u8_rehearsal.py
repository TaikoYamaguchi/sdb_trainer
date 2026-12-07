"""Rehearse U8 using an empty, isolated Colima VM and synthetic Nginx requests."""

import argparse
from collections import Counter
from datetime import datetime, timezone
import json
import re
from pathlib import Path

from u8_fixture import negative, require
from u8_stack import OLD, Stack, sha, wait

STAMP_A = "31/Dec/2025:23:59:59 +0000"
STAMP_B = "01/Jan/2026:01:00:01 +0100"


def line(stamp, path="/fixture/equal", status=404):
    return f'192.0.2.14 - - [{stamp}] "GET {path} HTTP/1.1" {status} 37 "-" "-" "192.0.2.14"'


def original_fields(raw):
    pattern = r'(\S+) - - \[([^\]]+)\] "(\w+) (\S+) HTTP/([0-9.]+)" (\d+) (\d+) "-" "-" "(\S+)"'
    m = re.fullmatch(pattern, raw)
    require(m is not None, "invalid old fixture record")
    source, stamp, method, url, protocol, status, size, _ = m.groups()
    utc = datetime.strptime(stamp, "%d/%b/%Y:%H:%M:%S %z").astimezone(timezone.utc)
    return (
        raw,
        utc.isoformat(timespec="milliseconds").replace("+00:00", "Z"),
        source,
        method,
        url,
        protocol,
        int(status),
        int(size),
    )


def projection(hit):
    doc = hit["_source"]
    http = doc["http"]
    return (
        doc["message"],
        doc["@timestamp"],
        doc["source"]["address"],
        http["request"]["method"],
        doc["url"]["original"],
        http["version"],
        http["response"]["status_code"],
        http["response"]["body"]["bytes"],
    )


def reconcile(raw, hits):
    require(raw.endswith(b"\n"), "legacy cut has an incomplete final line")
    require(
        Counter(original_fields(row) for row in raw.decode().splitlines())
        == Counter(projection(h) for h in hits),
        "sealed log and indexed occurrence counts differ",
    )
    return {"sha256": sha(raw), "end_offset": len(raw), "occurrences": len(hits)}


def legacy(stack):
    print("Starting 8.14.3 baseline", flush=True)
    stack.start_es(OLD, "original")
    stack.accounts()
    # A known incompatible mapping persists across both snapshots for the DLQ exercise.
    stack.es(
        "/nginx-logs-2001.01.01",
        {
            "settings": {"number_of_replicas": 0},
            "mappings": {"properties": {"source": {"properties": {"address": {"type": "long"}}}}},
            "aliases": {"u8-empty-history": {}},
        },
        method="PUT",
    )
    stack.start_kb()
    stack.view(create=True)
    stack.nginx_writer(True)
    require(stack.http("nginx", "/fixture/live?omitted=1", checked=False)[0] == 404, "live Nginx result")
    stack.stop("nginx")
    stack.append("access.log", ("\n".join([line(STAMP_A), line(STAMP_A), line(STAMP_B)]) + "\n").encode())
    stack.start_ls(legacy=True)
    wait(lambda: len(stack.hits()) == 4, "four legacy events")
    stack.stop("logstash")
    stack.execute(
        "client",
        "sh",
        "-ec",
        "test ! -e /u8/logs/legacy.sealed && mv /u8/logs/access.log /u8/logs/legacy.sealed && chmod 444 /u8/logs/legacy.sealed",
    )
    raw = stack.execute("client", "cat", "/u8/logs/legacy.sealed").stdout
    hits = stack.search()
    cut = reconcile(raw, hits)
    cut["file_identity"] = (
        stack.execute("client", "stat", "-c", "%d:%i", "/u8/logs/legacy.sealed").stdout.decode().strip()
    )
    require(reconcile(raw, stack.search())["sha256"] == cut["sha256"], "repeated cut changed")
    for bad, h in ((raw[:-1], hits), (raw, hits[:-1]), (raw, hits + [hits[0]])):
        try:
            reconcile(bad, h)
        except ValueError:
            continue
        raise RuntimeError("ambiguous cut admitted")
    stack.report["legacy"] = {
        "cut": cut,
        "projection": [list(projection(h)) for h in hits],
        "indices": sorted({h["_index"] for h in hits}),
        "view": stack.view()["id"],
    }
    existing = "nginx-logs-2025.12.31"
    stack.report["legacy"]["fields"] = stack.field_contract(existing)
    stack.report["legacy"]["aliases"] = stack.es("/" + existing + "/_alias")
    stack.report["legacy"]["lifecycle"] = stack.es(
        "/" + existing + "/_settings?filter_path=*.settings.index.lifecycle"
    )
    stack.stop("kibana")
    return cut, hits


def run(root, action):
    stack = Stack(root)
    try:
        stack.prepare()
        cut, hits = legacy(stack)
        if action != "baseline":
            from u8_recovery import upgrade

            original, bridge, cluster = upgrade(stack, cut, hits)
            if action == "run":
                from u8_target import qualify

                qualify(stack, cut, hits, original, bridge, cluster)
    except Exception:
        for service in ("elasticsearch", "kibana", "logstash", "nginx"):
            name = stack.name(service)
            if name in stack.ids:
                stack.verify("container", name)
                p = stack.docker("logs", "--tail", "160", stack.ids[name], check=False)
                (stack.directory / (service + ".log")).write_bytes(p.stdout + p.stderr)
        raise
    finally:
        (stack.directory / "receipt.json").write_text(json.dumps(stack.report, indent=2) + "\n")
        print("Private fixture receipt:", stack.directory / "receipt.json", flush=True)
        stack.cleanup()


if __name__ == "__main__":
    parser = argparse.ArgumentParser()
    parser.add_argument("action", choices=["negative", "baseline", "upgrade", "run"])
    parser.add_argument("--workspace", type=Path)
    args = parser.parse_args()
    print(f"{negative()} preconnection refusals", flush=True)
    if args.action != "negative":
        require(args.workspace is not None, "dedicated U8 workspace required")
        run(args.workspace, args.action)
