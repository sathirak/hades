#!/usr/bin/env bash
#
# Keep the Patriot Viper RGB memory lighting applied.
#
# Applies the colour once and then re-applies it every 30 seconds, the
# controller can otherwise drift back to the effect it was showing before.

set -uo pipefail

interval="${VIPER_RGB_INTERVAL:-30}"

# The applier lives next to this script
here="$(cd "$(dirname "$0")" && pwd)"

failed=0

while true; do
  if "$here/viper-rgb"; then
    if ((failed)); then
      echo "viper-rgb: the controller answered again, the colour is applied" >&2
      failed=0
    fi
  else
    if ((failed == 0)); then
      echo "viper-rgb: no answer from the controller, retrying every ${interval}s" >&2
      failed=1
    fi
  fi
  sleep "$interval"
done
