#!/usr/bin/env bash
set -euo pipefail

environment=${1:-prod}
case "$environment" in
    dev|prod) ;;
    *) echo "Usage: $0 [dev|prod]" >&2; exit 2 ;;
esac

compose=(docker compose -p "supero-$environment" -f docker-compose.yml -f "docker-compose.$environment.yml")
# Restore or initialize and verify storage before the usual application start.
# Starting the stack must never replay historical DDL or seed a recovered DB.
"${compose[@]}" up -d --wait --wait-timeout 120 postgres
"${compose[@]}" up -d --build --wait --wait-timeout 240
