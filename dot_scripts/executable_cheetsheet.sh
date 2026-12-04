#!/bin/bash
set -euo pipefail

launch_terminal() {
    local term=""

    if [[ -n "${TERMINAL:-}" ]] && command -v "$TERMINAL" >/dev/null 2>&1; then
        term="$TERMINAL"
    elif command -v xdg-terminal-exec >/dev/null 2>&1; then
        term="xdg-terminal-exec"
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
            exec "$term" --app-id=keybinds-popup --title="Keybinds" "$0" --inside ;;
        kitty|alacritty)
            exec "$term" --class keybinds-popup --title "Keybinds" -e "$0" --inside ;;
        foot)
            exec "$term" --app-id=keybinds-popup --title="Keybinds" "$0" --inside ;;
        wezterm)
            exec "$term" start --class keybinds-popup -- "$0" --inside ;;
        ghostty)
            exec "$term" --class=keybinds-popup --title="Keybinds" -e "$0" --inside ;;
        konsole)
            exec "$term" --qwindowtitle "Keybinds" -e "$0" --inside ;;
        *)
            exec "$term" -e "$0" --inside ;;
    esac
}

if [[ "${1:-}" != "--inside" && ! -t 1 ]]; then
    launch_terminal
fi

# --- Settings (env overrides) ---
# KEYBIND_COLS=200    pretend the terminal is this wide
# KEYBIND_TABLES=3    max number of tables
# KEYBIND_FORCE=1     always use exactly KEYBIND_TABLES tables (scroll sideways if too wide)
# KEYBIND_DEBUG=1     show detected width and chosen table count at the top
max_tables="${KEYBIND_TABLES:-3}"
force="${KEYBIND_FORCE:-0}"
debug="${KEYBIND_DEBUG:-0}"

cols="${KEYBIND_COLS:-}"
if [[ -z "$cols" ]]; then
    cols=$(stty size </dev/tty 2>/dev/null | awk '{print $2}' || true)
fi
if ! [[ "$cols" =~ ^[0-9]+$ ]] || (( cols <= 0 )); then
    cols="${COLUMNS:-120}"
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
' | awk -F'\t' -v cols="$cols" -v maxn="$max_tables" -v force="$force" -v debug="$debug" -v gap=2 '
function rep(c, n,   s) { s = ""; while (n-- > 0) s = s c; return s }

function layout(n,   t, i, rows, idx, total) {
    rows = int((NR + n - 1) / n)
    total = 0
    for (t = 0; t < n; t++) {
        W1[t] = length("KEYBIND"); W2[t] = length("DESCRIPTION")
        for (i = 1; i <= rows; i++) {
            idx = t * rows + i
            if (idx > NR) break
            if (length(keys[idx]) > W1[t]) W1[t] = length(keys[idx])
            if (length(descs[idx]) > W2[t]) W2[t] = length(descs[idx])
        }
        total += W1[t] + W2[t] + 7
    }
    return total + (n - 1) * gap
}

{ keys[NR] = $1; descs[NR] = $2 }

END {
    if (NR == 0) { print "No keybinds with descriptions found."; exit }

    maxk = length("KEYBIND")
    for (i = 1; i <= NR; i++) if (length(keys[i]) > maxk) maxk = length(keys[i])

    n = 1
    if (force + 0 == 1) {
        n = maxn
    } else {
        for (c = maxn; c >= 1; c--)
            if (layout(c) <= cols) { n = c; break }

        if (n == 1 && maxn > 1) {
            for (c = maxn; c >= 2; c--) {
                avail = int((cols - (c - 1) * gap) / c)
                md = avail - 7 - maxk
                if (md >= 20) {
                    for (i = 1; i <= NR; i++)
                        if (length(descs[i]) > md) descs[i] = substr(descs[i], 1, md - 3) "..."
                    n = c
                    break
                }
            }
        }
    }

    w = layout(n)
    rows = int((NR + n - 1) / n)

    if (debug + 0 == 1)
        printf "[debug] cols=%s binds=%d tables=%d width=%d rows=%d\n", cols, NR, n, w, rows

    for (L = 0; L < rows + 4; L++) {
        line = ""
        for (t = 0; t < n; t++) {
            w1 = W1[t]; w2 = W2[t]
            tw = w1 + w2 + 7
            cnt = NR - t * rows
            if (cnt > rows) cnt = rows
            if (cnt < 0) cnt = 0

            sep = "+" rep("-", w1 + 2) "+" rep("-", w2 + 2) "+"
            if (L == 0 || L == 2 || L == 3 + cnt) cell = sep
            else if (L == 1) cell = sprintf("| %-*s | %-*s |", w1, "KEYBIND", w2, "DESCRIPTION")
            else if (L >= 3 && L < 3 + cnt) {
                idx = t * rows + (L - 2)
                cell = sprintf("| %-*s | %-*s |", w1, keys[idx], w2, descs[idx])
            } else cell = rep(" ", tw)

            line = line cell (t < n - 1 ? rep(" ", gap) : "")
        }
        print line
    }
}
')

if command -v less >/dev/null 2>&1; then
    printf '%s\n' "$table" | less -RS
else
    printf '%s\n' "$table"
    if [[ "${1:-}" == "--inside" ]]; then
        echo ""
        read -rsn1 -p "Press any key to close..."
    fi
fi
