#!/bin/sh
set -eu
export LC_ALL=C
data=/usr/share/elasticsearch/data
control=/run/supero-es-admission
receipt=$data/.supero-u8
refuse() { echo "Elasticsearch startup refused: restore admission mismatch" >&2; exit 1; }
regular() { [ -f "$1" ] && [ ! -L "$1" ]; }
regular "$control/sha256" && regular "$receipt" || refuse
[ -d "$data/_state" ] && [ ! -L "$data/_state" ] || refuse
[ -n "$(find "$data/_state" -maxdepth 1 -type f -name 'segments_*' -print -quit)" ] || refuse
root_id=$(stat -c '%d:%i' "$data")
[ "$root_id" != "$(stat -c '%d:%i' "$control")" ] || refuse
[ "$(sha256sum "$receipt" | cut -d' ' -f1)" = "$(cat "$control/sha256")" ] || refuse
{
    IFS= read -r format && [ "$format" = supero-elk-restore-v1 ] &&
    IFS= read -r image && [ "$image" = "9.5.7@sha256:8aa3b18f6a26880f4c2fa1ffb37a48213e201b0b6a1a47412c66b1f5d533de91" ] &&
    IFS= read -r volume && [ -n "${SUPERO_ES_VOLUME:-}" ] && [ "$volume" = "$SUPERO_ES_VOLUME" ] &&
    IFS= read -r inode && [ "$inode" = "$root_id" ] &&
    IFS= read -r cluster && [ "${#cluster}" = 22 ] &&
    IFS= read -r snapshot && [ "${#snapshot}" = 22 ] &&
    IFS= read -r cut && [ "${#cut}" = 64 ] && ! IFS= read -r extra
} < "$receipt" || refuse
case "$cluster$snapshot" in *[!A-Za-z0-9_-]*) refuse ;; esac
case "$cut" in *[!0-9a-f]*) refuse ;; esac
if [ "${1:-}" = health ]; then
    doc=$(curl -fsS --max-time 5 --cacert /usr/share/elasticsearch/config/tls/ca.crt \
        -u "supero_health:${SUPERO_ES_HEALTH_PASSWORD:?}" \
        'https://localhost:9200/?pretty=false&filter_path=cluster_uuid,version.number') || exit 1
    case "$doc" in *'"cluster_uuid":"'"$cluster"'"'*) : ;; *) exit 1 ;; esac
    case "$doc" in *'"number":"9.5.7"'*) exit 0 ;; *) exit 1 ;; esac
fi
/usr/share/elasticsearch/jdk/bin/java -Xmx64m -cp '/usr/share/elasticsearch/lib/*' \
    /run/CheckCluster.java "$data/_state" "$cluster" || refuse
exec /bin/tini -- /usr/local/bin/docker-entrypoint.sh "$@"
