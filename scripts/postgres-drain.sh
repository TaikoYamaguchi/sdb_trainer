#!/bin/bash
# Compose sends TERM here. PostgreSQL receives its usual fast-shutdown signal
# after requests admitted before the stop have released their shared locks.
set -eu
dir=/run/supero-http-drain
project=${SUPERO_HTTP_DRAIN_PROJECT:?missing Compose project}
refuse() { echo "PostgreSQL startup refused: invalid HTTP coordination store" >&2; exit 1; }
event() { read -r uptime _ </proc/uptime; echo "supero-http-drain $1 $uptime"; }

[[ $# == 1 && $1 == postgres && $project =~ ^[a-z0-9][a-z0-9_-]*$ ]] || refuse
mountpoint -q "$dir" && [[ ! -L $dir ]] || refuse
identity=$(stat -c '%d:%i' "$dir") || refuse
for other in /var/lib/postgresql /run/supero-admission; do
    other_id=$(stat -c '%d:%i' "$other") || refuse
    [[ $identity != "$other_id" ]] || refuse
done
cd "$dir"
# Lock the directory inode itself, without creating or replacing a file.
exec 8<.
flock -xn 8 || refuse
if [[ ! -e project.lock ]]; then
    [[ -z $(ls -A) ]] || refuse
    (set -C; umask 022; printf '%s\n' "$project" > project.lock) || refuse
fi
[[ -f project.lock && ! -L project.lock && $(cat project.lock) == "$project" ]] || refuse
[[ ! -e accepting || -f accepting ]] && [[ ! -L accepting ]] || refuse
exec 9<project.lock
rm -f accepting
child=
stopping=0
ready=0
stop_server() {
    stopping=1
    rm -f accepting
    if [[ -n $child ]]; then
        trap '' TERM INT
        event closed
        flock -x 9
        event drained
        if ((ready)); then
            kill -INT "$child" 2>/dev/null || true
        else
            # An asynchronous shell may ignore INT until exec postgres installs
            # its own handlers. TERM stops the guard or entrypoint shell.
            while [[ -r /proc/$child/comm ]] && read -r command < "/proc/$child/comm"; do
                if [[ $command == postgres ]]; then signal=INT; else signal=TERM; fi
                kill -s "$signal" "$child" 2>/dev/null || break
                sleep .1
            done
        fi
    fi
}
trap stop_server TERM INT
/bin/sh /usr/local/bin/supero-start-verified "$@" 8<&- 9<&- &
child=$!
if (( stopping )); then stop_server; fi
deadline=$((SECONDS+60))
while ((!stopping && SECONDS<deadline)) && kill -0 "$child" 2>/dev/null; do
    if [[ -n ${POSTGRES_PASSWORD:-} ]] &&
        PGPASSWORD="$POSTGRES_PASSWORD" PGCONNECT_TIMEOUT=2 psql -XwqAt -U "$POSTGRES_USER" -d "$POSTGRES_DB" -c 'SELECT 1' 2>/dev/null | grep -qx 1; then
        # A signal may arrive before or after publication. The trap and the
        # second stopping check both withdraw acceptance before forwarding INT.
        if ((!stopping)); then
            : > accepting
            if ((stopping)); then rm -f accepting; else ready=1; event open; fi
        fi
        break
    fi
    sleep .15
done
if ((!ready && !stopping)) && kill -0 "$child" 2>/dev/null; then
    echo "PostgreSQL startup refused: authenticated readiness deadline expired" >&2
    stop_server
fi
# A trapped signal interrupts bash wait, even if the child is still alive.
status=0
wait "$child" || status=$?
if ((stopping && (status==143 || status==130))); then
    wait "$child" && status=0 || status=$?
fi
rm -f accepting
event "exit-$status"
if ((!ready && status==0)); then exit 1; fi
exit "$status"
