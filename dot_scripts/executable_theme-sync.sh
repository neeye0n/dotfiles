#!/usr/bin/env bash
# theme-sync.sh: run theme and config sync scripts, in order.
#
# Usage: ./theme-sync.sh
set -euo pipefail

# Guard: refuse to run as root so user session vars and $HOME stay intact.
if [[ $EUID -eq 0 ]]; then
  echo "Error: run as your normal user without sudo (e.g. ./theme-sync.sh)" >&2
  exit 1
fi

# Resolve this script's own directory so it works from any cwd.
DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"

# Scripts to run, in order (paths relative to DIR).
SCRIPTS=(
  "theming/apply-wallpaper-theme.sh"
  "theming/sync-chezmoi.sh"
)

# Run each one. set -e stops the run if any script fails.
for script in "${SCRIPTS[@]}"; do
  target="${DIR}/${script}"
  if [[ ! -f "${target}" ]]; then
    echo "Error: missing script ${target}" >&2
    exit 1
  fi
  echo "==> ${script}"
  bash "${target}"
done

echo "All done."