# Rehearsing the log upgrade

The checked-in rehearsal uses synthetic traffic on an isolated Linux ARM64 Colima VM. Run it from the issue worktree. Give the VM a fresh private directory beside the worktree named `.u8-<8 to 16 lowercase hex digits>`. Create its `c`, `l`, `cli`, `cache` and `share` directories first. Colima falls back to its default profile directory if the supplied configuration directory does not exist. Use profile `u8`, four CPUs, 8 GiB of memory and a 60 GiB container disk. Mount only `share` into the guest.

```sh
mkdir -m 700 "$fixture_root"
mkdir -m 700 "$fixture_root/c" "$fixture_root/l" "$fixture_root/cli" "$fixture_root/cache" "$fixture_root/share"
(cd "$fixture_root/share" && COLIMA_HOME="$fixture_root/c" LIMA_HOME="$fixture_root/l" \
  DOCKER_CONFIG="$fixture_root/cli" XDG_CACHE_HOME="$fixture_root/cache" \
  colima start u8 --activate=false --cpus 4 --memory 8 --disk 60 --mount "$fixture_root/share:w")
```

Use the Compose v5.8.1 CLI plugin with the checksum in the U0 official-targets receipt. Put it under the private cli/cli-plugins directory. On that VM pull the three original arm64v8/*:8.14.3 images using compose_registry.tag in evidence/baseline-images.json, the six bridge/target images in evidence/registry.json by index digest and the root Compose Nginx image. The original Docker Hub ARM images and the same-tag Elastic registry images have distinct OCI configurations and layers. Ownership checks require a local Unix socket at c/u8/docker.sock and the engine name colima-u8. The test runner passes an explicit empty Compose env file. It creates its own project, TLS material, accounts, filesystem snapshot repositories and volumes. It never requires access to SQL, existing logs or an existing ELK cluster.

```sh
python3 -B scripts/u8_rehearsal.py negative
python3 -B scripts/u8_rehearsal.py run --workspace "$fixture_root"
```

Use `baseline` in place of `run` for the original Nginx/8.14.3 parser and Kibana comparison. Use `upgrade` to stop after verifying both snapshot restores and the two forward hops. The baseline pipeline changes only its transport to authenticated HTTPS using the generated CA and password. The old pattern, date and index outputs run in the original version. Each successful subcommand cleans up its own containers, network and volumes. Its private directory can contain generated keys, resolved Compose credentials and failure logs. Publish only sanitized measurements. Retain the original logs and snapshots on any real migration failure.

## Keeping the log history searchable

1. Inventory the original index names, aliases, mappings, templates/retention, Kibana data-view ID/time field, authentication realms, index creation versions and eligible snapshot repository. Record an attributable start for the legacy raw segments. Unknown scope keeps the old stack authoritative. Verify that the destination release and both CPU descriptors still match the freeze. The acquisition and reuse of licensed features require the applicable rights.
2. Quiesce Nginx, close old log descriptors, drain the 8.14.3 reader with ES available, then refresh and compare indexed occurrences against sealed segments. Record device/inode, final complete byte offset and SHA-256. Compare client address, method, URI, HTTP version, status, body bytes and original event time. Equal lines with the same timestamp each count. Missing/extra records or an uncertain beginning require investigation. Retain a read-only copy of the cut. Keep the original checkpointless Logstash stopped after the cut.
3. Take a successful pre-upgrade snapshot with data, Kibana and security feature states. Preserve the TLS material, the Kibana session, saved-object and reporting encryption keys, and an independently generated file-realm recovery identity outside the snapshot. Restore to fresh earlier-version storage from a read-only repository registration. Native credentials can change during security state restore. Verify the saved data view and time-range queries with the restored identity. Keep the pre-upgrade storage and snapshot.
4. Upgrade the restored working copy to 8.19.26 and start the matching clients against healthy ES. Clear critical deprecations through Kibana Upgrade Assistant and the ES migration API. Reindex any applicable old index with a recorded source/destination, count, mapping and query comparison. Keep existing retention, aliases and older segments. Take a second snapshot to a distinct writable repository and verify it separately with 8.19.26 before starting 9.5.7.
5. New Nginx writes retain access.log and add an ID-bearing access-u8.log on the same volume. Logstash tails the latter with persistent sincedb and queue state. Preserve the file, any rotated segments and the Logstash data volume together. Replay a retained complete segment through the ID-aware reader, retaining the original event time and request ID. The ES write targets the same index and document ID. Keep normal and replay writers fenced from each other at cutover. Parse/date failures record the SHA-256 of the rejected line in the private nginx-rejects.log. Original raw input remains available for reconciliation. Permanent document errors go to the Logstash dead-letter queue. Diagnose and reconcile rejected records before opening admission.
6. Test wrong credentials, a bad CA, refused index writes, an ingestion outage and worker replacement. Inspect actual Kibana data-view searches, including UTC midnight. On rollback, fence new writes, preserve and seal the post-snapshot segments, restore the pre-upgrade snapshot to a separate cluster at its previous version, and replay those segments using a fresh ID-aware reader there. Repeat the replay and compare the full hit set and the original saved view. Keep serving/search authority closed until counts, fields and timestamps agree. An older ES binary must never open the upgraded data directory.
7. The normal Compose service requires a verified external target data volume and a distinct external admission volume. After the scoped restore, query and rollback checks succeed, stop the target and issue the receipt as in `scripts/u8_target.py` (`issue`). The record binds the configured volume name, actual volume-root device/inode, target image, final cluster UUID, pre-major snapshot UUID and the reconciled legacy cut. Put only its SHA-256 in `sha256` on the separately controlled admission store. The ES entrypoint checks both the committed cluster UUID and the persisted node version directly in Lucene metadata before starting the node. The authenticated health check then confirms the live UUID and version. File-copying or recreating the store requires requalification. Stop/fence active writers before revocation. Protect both volumes from unrelated writers.
8. Supply the admitted names as `SUPERO_ES_VOLUME` and `SUPERO_ES_ADMISSION_VOLUME`. Provide `SUPERO_ES_TLS_DIR` and `SUPERO_KIBANA_TLS_DIR` containing the corresponding server.key, server.crt and ca.crt, and publish only the CA via `SUPERO_ELK_CA_FILE` to Logstash. Include elasticsearch/kibana service DNS names and localhost for their respective health checks in certificate SANs. The writer `supero_logstash` needs cluster monitor and bounded write/auto-create privileges for nginx-logs-*. The health user `supero_health` needs cluster monitor. Configure their generated or provisioned passwords and the kibana_system password with the matching Compose variables. Preserve the three Kibana encryption keys across replacement. The normal stack mounts its separate es9-snapshots volume at /mnt/snapshots. Provision that repository for the ES service UID and verify access before using it for new backups. Keep the actual pre-upgrade repositories independently available to the rollback cluster. A restored cluster can carry repository registrations for migration-only paths such as /mnt/bridge. Inspect those registrations before enabling snapshot jobs and explicitly bind them to their intended storage. ES and Kibana management ports bind to loopback. Validate base/dev/prod config, health, then a fresh Nginx request and Kibana search.

This procedure qualifies synthetic recovery. An operational cut needs verified original storage and segment identities, schema/retention and feature-state inventory, protected keys, access rights, recovery objectives and separate deployment authorization.

## Admission record

The issuer writes seven newline-terminated lines to .supero-u8 in the stopped, qualified target data volume. The root identity comes from Linux stat -c '%d:%i' on the actual mounted volume root. Use the cluster UUID observed through the authenticated final node and the UUID returned by the successful pre-major snapshot. The cut hash covers the reconciled legacy cut record. Keep its exact serialized bytes with the migration evidence. The separate admission volume contains a regular file named sha256 with the lowercase SHA-256 of the complete .supero-u8 file. The reader mounts that control volume read-only.

```text
supero-elk-restore-v1
9.5.7@sha256:8aa3b18f6a26880f4c2fa1ffb37a48213e201b0b6a1a47412c66b1f5d533de91
<configured target volume name>
<device>:<inode>
<final cluster UUID>
<pre-major snapshot UUID>
<SHA-256 of sealed cut record>
```
