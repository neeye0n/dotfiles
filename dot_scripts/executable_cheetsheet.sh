#!/bin/bash
set -euo pipefail

launch_terminal() {
    local term=""

    # 1. Respect $TERMINAL if set and installed
    if [[ -n "${TERMINAL:-}" ]] && command -v "$TERMINAL" >/dev/null 2>&1; then
        term="$TERMINAL"
    # 2. Check xdg-terminal-exec (standard XDG default terminal wrapper)
    elif command -v xdg-terminal-exec >/dev/null 2>&1; then
        term="xdg-terminal-exec"
    # 3. Fallback to first available terminal emulator
    else
        for candidate in kitty alacritty foot wezterm ghostty konsole gnome-terminal xterm; do
            if command -v "$candidate" >/dev/null 2>&1; then
                term="$candidate"
                break
            fi
        done
    fi

    if [[ -z "$term" ]]; then
        echo "No supported terminal emulator found." >&2
        exit 1
    fi

    case "$(basename "$term")" in
        xdg-terminal-exec)
            exec "$term" --app-id=keybinds-popup --title="Keybinds" "$0" --inside
            ;;
        kitty|alacritty)
            exec "$term" --class keybinds-popup --title "Keybinds" -e "$0" --inside
            ;;
        foot)
            exec "$term" --app-id=keybinds-popup --title="Keybinds" "$0" --inside
            ;;
        wezterm)
            exec "$term" start --class keybinds-popup -- "$0" --inside
            ;;
        ghostty)
            exec "$term" --class=keybinds-popup --title="Keybinds" -e "$0" --inside
            ;;
        konsole)
            exec "$term" --qwindowtitle "Keybinds" -e "$0" --inside
            ;;
        *)
            exec "$term" -e "$0" --inside
            ;;
    esac
}

# Re-launch inside default terminal only when invoked without --inside and without a TTY
if [[ "${1:-}" != "--inside" && ! -t 1 ]]; then
    launch_terminal
fi

table=$(hyprctl binds -j | jq -r '
  def mods($m; $key):
    [
      (if ($m / 64 | floor) % 2 == 1 and ($key != "SUPER_L" and $key != "SUPER_R") then "SUPER" else empty end),
      (if ($m / 4  | floor) % 2 == 1 then "CTRL"  else empty end),
      (if ($m / 8  | floor) % 2 == 1 then "ALT"   else empty end),
      (if ($m / 1  | floor) % 2 == 1 then "SHIFT" else empty end)
    ];

  .[]
  | select(.description != null and .description != "")
  | (if .key != "" then .key else "code:" + (.keycode | tostring) end) as $k
  | (mods(.modmask; $k) + [$k] | join(" + ")) as $combo
  | "\($combo)\t\(.description)"
' 2>&1 | awk -F'\t' '
BEGIN {
    h1 = "KEYBIND"; h2 = "DESCRIPTION"
    w1 = length(h1); w2 = length(h2)
}
{
    keys[NR] = $1; descs[NR] = $2
    if (length($1) > w1) w1 = length($1)
    if (length($2) > w2) w2 = length($2)
}
END {
    bar1 = gensub(/ /, "-", "g", sprintf("%*s", w1 + 2, ""))
    bar2 = gensub(/ /, "-", "g", sprintf("%*s", w2 + 2, ""))
    sep  = "+" bar1 "+" bar2 "+"
    print sep
    printf "| %-*s | %-*s |\n", w1, h1, w2, h2
    print sep
    for (i = 1; i <= NR; i++) {
        printf "| %-*s | %-*s |\n", w1, keys[i], w2, descs[i]
    }
    print sep
}
')

if command -v less >/dev/null 2>&1; then
    printf '%s\n' "$table" | less -R
else
    printf '%s\n' "$table"
    if [[ "${1:-}" == "--inside" ]]; then
        echo ""
        read -rsn1 -p "Press any key to close..."
    fi
fi