#!/usr/bin/env bash
# apply-wallpaper-theme.sh: generate matugen theme from the active noctalia wallpaper.
set -euo pipefail

wallpaper="$(noctalia msg wallpaper-get | tr -d '\r\n')"

if [[ -z "$wallpaper" || ! -f "$wallpaper" ]]; then
  echo "Warning: skipping matugen; wallpaper path not found ('$wallpaper')" >&2
  exit 0
fi

echo "Applying matugen theme from wallpaper: $wallpaper"
matugen image "$wallpaper" -m dark -t scheme-tonal-spot --prefer saturation

# echo "Restarting quickshell overview"
# pkill -f '[q]uickshell -c overview' || true
# nohup quickshell -c overview >/dev/null 2>&1 &
# disown