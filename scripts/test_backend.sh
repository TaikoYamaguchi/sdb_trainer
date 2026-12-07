#!/usr/bin/env bash
set -euo pipefail
exec python3 "$(dirname "$0")/u7_stack.py" pytest "$@"
