#!/usr/bin/env bash
# Retry only a transient repository throttle, keeping the exact original Gradle/Flutter arguments.
set -euo pipefail
log=$(mktemp "${RUNNER_TEMP:?}/u2-gradle-result.XXXXXX")
trap 'rm -f "$log"' EXIT
for wait_seconds in 30 90 0; do
  set +e
  "$@" 2>&1 | tee "$log"
  result=${PIPESTATUS[0]}
  set -e
  if ((result == 0)); then exit 0; fi
  if ((wait_seconds == 0)) || ! grep -Eiq 'HTTP[^[:cntrl:]]* 429|status code 429|429 Too Many Requests' "$log"; then exit "$result"; fi
  echo "Maven throttled the same pinned artifact. Retrying in $wait_seconds seconds."
  sleep "$wait_seconds"
done
