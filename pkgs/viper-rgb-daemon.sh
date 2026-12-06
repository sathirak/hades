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

while true; do
  "$here/viper-rgb" || echo "viper-rgb: failed to apply the colour" >&2
  sleep "$interval"
done
