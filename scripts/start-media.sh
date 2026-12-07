#!/bin/sh
set -eu
check_store() {
    dir="/app/app/$1"
    marker="$dir/.supero-store"
    [ -n "$2" ] && [ -d "$dir" ] && [ ! -L "$dir" ] && [ -w "$dir" ] &&
        [ -f "$marker" ] && [ ! -L "$marker" ] &&
        [ "$(cat "$marker")" = "$1:$2" ] || {
            echo "Backend startup refused: unverified $1 store" >&2
            exit 1
        }
}
check_store images "${SUPERO_IMAGES_VOLUME:-}"
check_store videos "${SUPERO_VIDEOS_VOLUME:-}"
exec "$@"
