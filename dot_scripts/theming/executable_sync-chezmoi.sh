#!/usr/bin/env bash
# sync-chezmoi.sh: re-add managed configs, apply chezmoi state, and reload Hyprland.
set -euo pipefail

config_dir_xdg="${XDG_CONFIG_HOME:-$HOME/.config}"
local_dir_xdg="${XDG_CONFIG_HOME:-$HOME/.local}"

managed_configs=(
  # "$config_dir_xdg/starship.toml"
  "$config_dir_xdg/fastfetch/config.jsonc"
  "$config_dir_xdg/noctalia/noctalia-full-config.toml"
  "$local_dir_xdg/state/noctalia/settings.toml"
  "$local_dir_xdg/state/noctalia/state.toml"
  "$local_dir_xdg/state/noctalia/plugins/materialized"
)

for cfg in "${managed_configs[@]}"; do
  if [[ -e "$cfg" ]]; then
    echo "Re-adding config to chezmoi: $cfg"
    chezmoi re-add "$cfg"
  else
    echo "Warning: skipping missing config path: $cfg" >&2
  fi
done

echo "Applying chezmoi state and reloading Hyprland"
chezmoi apply --force
hyprctl reload