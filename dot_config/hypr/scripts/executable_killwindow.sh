#!/bin/bash

# Fetch active window JSON once to avoid race conditions
WINDOW_JSON=$(hyprctl activewindow -j)

PID=$(echo "$WINDOW_JSON" | jq -r '.pid')
CLASS=$(echo "$WINDOW_JSON" | jq -r '.class')
TITLE=$(echo "$WINDOW_JSON" | jq -r '.title')

# Verify a valid PID was returned
if [[ -n "$PID" && "$PID" != "null" && "$PID" -gt 0 ]]; then
    # Truncate title to 20 characters with ellipsis if longer
    if (( ${#TITLE} > 20 )); then
        TITLE="${TITLE:0:30}..."
    fi

    # Forcefully terminate the process
    if kill -9 "$PID" 2>/dev/null; then
        notify-send -u normal "Window Terminated" "${CLASS} - ${TITLE}"
    fi
fi

