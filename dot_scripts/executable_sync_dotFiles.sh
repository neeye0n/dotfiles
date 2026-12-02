#!/bin/bash
# Add config that are externally/programmatically modified
config_dir_xdg="${XDG_CONFIG_HOME:-$HOME/.config}"
fastfetch_conf="$config_dir_xdg/fastfetch/config.jsonc"
noctalia_conf="$config_dir_xdg/noctalia/noctalia-full-config.toml"
# starship_conf="$config_dir_xdg/starship.toml"

# Re-add the re-themed config to chezmoi
chezmoi re-add "$fastfetch_conf"
chezmoi re-add "$noctalia_conf"
# chezmoi re-add "$starship_conf"
chezmoi apply --force && hyprctl reload