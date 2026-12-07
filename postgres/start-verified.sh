#!/bin/sh
set -eu

refuse() {
    echo "PostgreSQL startup refused: restore admission is missing or does not match this cluster" >&2
    exit 1
}

# The operator can revoke the digest in this separately mounted directory,
# including for a restart of the same container.
export LC_ALL=C
[ -n "${SUPERO_PG_VOLUME:-}" ] && [ -n "${SUPERO_PG_ADMISSION_VOLUME:-}" ] || refuse
[ "$SUPERO_PG_VOLUME" != "$SUPERO_PG_ADMISSION_VOLUME" ] || refuse
data_dir_id=$(stat -c '%d:%i' /var/lib/postgresql) || refuse
control_dir_id=$(stat -c '%d:%i' /run/supero-admission) || refuse
[ "$data_dir_id" != "$control_dir_id" ] || refuse
expected=/run/supero-admission/sha256
receipt="$PGDATA/.supero-restore"
[ "$PGDATA" = /var/lib/postgresql/19/docker ] || refuse
for file in "$expected" "$receipt" "$PGDATA/PG_VERSION"; do
    [ -f "$file" ] && [ ! -L "$file" ] || refuse
done
[ "$(cat "$PGDATA/PG_VERSION")" = 19 ] || refuse
digest=$(cat "$expected")
[ "${#digest}" = 64 ] || refuse
case "$digest" in *[!0-9a-f]*) refuse ;; esac
[ "$(sha256sum "$receipt" | cut -d' ' -f1)" = "$digest" ] || refuse
system_id=$(pg_controldata "$PGDATA" | awk -F': *' '/^Database system identifier:/ {print $2}')
case "$system_id" in ''|*[!0-9]*) refuse ;; esac
{
    IFS= read -r format && [ "$format" = supero-restore-v1 ] &&
    IFS= read -r major && [ "$major" = 19 ] &&
    IFS= read -r cluster && [ "$cluster" = "$system_id" ] &&
    IFS= read -r volume && [ "$volume" = "${SUPERO_PG_VOLUME:?}" ] &&
    IFS= read -r database && [ "$database" = "${POSTGRES_DB:?}" ] &&
    IFS= read -r attempt && [ "${#attempt}" = 32 ] &&
    IFS= read -r manifest && [ "${#manifest}" = 64 ] &&
    ! IFS= read -r extra
} < "$receipt" || refuse
case "$attempt$manifest" in *[!0-9a-f]*) refuse ;; esac
exec docker-entrypoint.sh "$@"
