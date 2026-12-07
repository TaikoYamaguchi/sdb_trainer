"""Snapshot/restore and upgrade observations for the owned synthetic cluster only."""

import json

from u8_fixture import require
from u8_stack import BRIDGE, FINAL, OLD, RECOVERY, sha, wait


def register(stack, major, readonly):
    repo, location = ("bridge", "/mnt/bridge") if major else ("baseline", "/mnt/snapshots")
    stack.es(
        "/_snapshot/" + repo,
        {"type": "fs", "settings": {"location": location, "readonly": readonly}},
        method="PUT",
        user=RECOVERY,
    )
    return repo


def log_inventory(stack):
    mappings = stack.es("/nginx-logs-*/_mapping?expand_wildcards=all")
    aliases = stack.es("/nginx-logs-*/_alias?expand_wildcards=all")
    require(set(mappings) == set(aliases), "mapping and alias index lists differ")
    empty = "nginx-logs-2001.01.01"
    require(
        stack.es("/" + empty + "/_count")["count"] == 0
        and mappings[empty]["mappings"]["properties"]["source"]["properties"]["address"]["type"] == "long"
        and "u8-empty-history" in aliases[empty]["aliases"],
        "empty fixture index, mapping or alias changed",
    )
    return {
        "indices": sorted(mappings),
        "aliases": {name: data["aliases"] for name, data in aliases.items()},
        "mapping_sha256": {
            name: sha(json.dumps(data["mappings"], sort_keys=True).encode()) for name, data in mappings.items()
        },
        "empty_index": {"name": empty, "count": 0, "source.address": "long"},
    }


def snapshot(stack, major=False):
    repo = register(stack, major, False)
    inventory = log_inventory(stack)
    state = stack.es(
        f"/_snapshot/{repo}/cut?wait_for_completion=true",
        {"indices": "nginx-logs-*", "include_global_state": True, "metadata": {"fixture": stack.project}},
        method="PUT",
        user=RECOVERY,
    )["snapshot"]
    features = {item["feature_name"] for item in state["feature_states"]}
    require(
        state["state"] == "SUCCESS"
        and state["shards"]["successful"] == state["shards"]["total"]
        and not state["failures"]
        and {"kibana", "security"} <= features,
        "incomplete snapshot",
    )
    snapped_logs = {name for name in state["indices"] if name.startswith("nginx-logs-")}
    require(set(inventory["indices"]) == snapped_logs, "snapshot log indices differ from source")
    stack.report.setdefault("source_inventories", {})[repo] = inventory
    stack.report[repo + "_snapshot"] = {
        k: state[k] for k in ("uuid", "version", "state", "shards", "indices", "feature_states")
    }
    return state["uuid"]


def restore(stack, major, expected, uuid):
    repo = register(stack, major, True)
    absent = stack.es(f"/_snapshot/{repo}/missing/_restore", {}, user=RECOVERY, checked=False)
    status, error = absent
    cause = error.get("error", {}) if isinstance(error, dict) else {}
    reason = str(cause.get("reason", "")).lower()
    require(
        status in (404, 500)
        and cause.get("type") in ("snapshot_restore_exception", "snapshot_missing_exception")
        and "missing" in reason
        and ("does not exist" in reason or "missing" in reason.rsplit("]", 1)[-1]),
        f"unexpected missing snapshot response: {status} {cause}",
    )
    require(
        stack.es(f"/_snapshot/{repo}/cut", user=RECOVERY)["snapshots"][0]["uuid"] == uuid,
        "unexpected snapshot",
    )
    restored = stack.es(
        f"/_snapshot/{repo}/cut/_restore?wait_for_completion=true",
        {"indices": "nginx-logs-*", "include_global_state": True, "feature_states": ["security", "kibana"]},
        user=RECOVERY,
    )["snapshot"]["shards"]
    require(restored["failed"] == 0 and restored["successful"] == restored["total"], "restore failure")
    wait(lambda: stack.es("/", checked=False)[0] == 200, "restored credential")
    inventory = log_inventory(stack)
    require(inventory == stack.report["source_inventories"][repo], "restored log inventory changed")
    stack.start_kb()
    require(events(stack.search()) == events(expected), "restored Kibana time/fields/counts differ")
    stack.report.setdefault("restores", []).append(
        {
            "version": stack.stage,
            "store": stack.store,
            "repository": repo,
            "readonly": True,
            "uuid": uuid,
            "shards": restored,
            "hits": len(expected),
            "log_inventory": inventory,
            "missing_snapshot": absent[0],
        }
    )
    stack.stop("kibana")


def events(hits):
    from u8_rehearsal import projection

    return sorted((h["_index"], h["_id"], projection(h)) for h in hits)


def assistant(stack):
    result = stack.kb("/api/upgrade_assistant/status?targetVersion=" + FINAL)
    deprecations = stack.es("/_migration/deprecations")

    def critical(node):
        if isinstance(node, dict):
            return int(node.get("level") == "critical") + sum(critical(v) for v in node.values())
        return sum(critical(x) for x in node) if isinstance(node, list) else 0

    count = critical(deprecations)
    stack.report.setdefault("assistant", []).append(
        {
            "readyForUpgrade": result.get("readyForUpgrade"),
            "critical": count,
            "details": result.get("details"),
        }
    )
    require(
        result.get("readyForUpgrade") is True and count == 0,
        "critical deprecation or Upgrade Assistant not ready",
    )


def reindex(stack):
    # Separate synthetic source and destination. Preserve duplicates, IDs and time values.
    stack.es(
        "/u8-reindex-source",
        {"settings": {"number_of_replicas": 0}, "mappings": {"properties": {"t": {"type": "date"}}}},
        method="PUT",
    )
    for key in ("a", "b"):
        stack.es(
            "/u8-reindex-source/_doc/" + key + "?refresh=true",
            {"t": "2026-01-01T00:00:00Z", "value": "equal"},
            method="PUT",
        )
    result = stack.es(
        "/_reindex?refresh=true",
        {"source": {"index": "u8-reindex-source"}, "dest": {"index": "u8-reindex-dest", "op_type": "create"}},
    )
    require(result["created"] == 2 and not result["failures"], "fixture reindex failed")

    def read(index):
        return sorted(
            (h["_id"], json.dumps(h["_source"], sort_keys=True))
            for h in stack.es("/" + index + "/_search")["hits"]["hits"]
        )

    require(read("u8-reindex-source") == read("u8-reindex-dest"), "reindex changed content")
    stack.report["reindex"] = {"created": 2, "failures": 0, "matched_ids": ["a", "b"]}


def upgrade(stack, cut, baseline):
    from u8_rehearsal import STAMP_B, line

    print("Snapshot and fresh 8.14.3 restore", flush=True)
    original = snapshot(stack)
    stack.stop("elasticsearch")
    stack.start_es(OLD, "working")
    restore(stack, False, baseline, original)
    stack.stop("elasticsearch")
    print("Starting bridge 8.19.26", flush=True)
    stack.start_es(BRIDGE, "working")
    stack.start_kb()
    require(events(stack.search()) == events(baseline), "bridge lost baseline")
    stack.start_ls()
    bridge_id = "1" * 32
    stack.append("access-u8.log", (line(STAMP_B, "/fixture/bridge") + " " + bridge_id + "\n").encode())
    wait(lambda: len(stack.hits()) == len(baseline) + 1, "bridge ingestion")
    bridgehits = stack.search()
    require(bridge_id in {h["_id"] for h in bridgehits}, "bridge request identity")
    stack.stop("logstash")
    # One-node fixture: make generated indices green without changing any retention or mapping.
    stack.es("/nginx-logs-*/_settings", {"index": {"number_of_replicas": 0}}, method="PUT")
    assistant(stack)
    reindex(stack)
    assistant(stack)
    stack.stop("kibana")
    bridge = snapshot(stack, True)
    stack.stop("elasticsearch")
    stack.start_es(BRIDGE, "bridgecopy")
    restore(stack, True, bridgehits, bridge)
    stack.stop("elasticsearch")
    print("Starting target 9.5.7", flush=True)
    cluster = stack.start_es(FINAL, "working")
    stack.start_kb()
    require(events(stack.search()) == events(bridgehits), "target lost bridged events")
    return original, bridge, cluster
