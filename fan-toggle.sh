#!/usr/bin/env bash

# File to store toggle state
STATE_FILE="/tmp/.aorus_fan_mode_state"

# Check current mode or read state
if [[ ! -f "$STATE_FILE" ]]; then
    CURRENT="normal"
else
    CURRENT=$(cat "$STATE_FILE")
fi

case "$CURRENT" in
    normal)
        NEXT="gaming"
        sudo /usr/local/bin/set-fan-mode gaming >/dev/null 2>&1
        ICON="applications-games"
        MSG="Modo Gaming / Rendimiento 🎮"
        ;;
    gaming)
        NEXT="turbo"
        sudo /usr/local/bin/set-fan-mode fix 100 >/dev/null 2>&1
        ICON="weather-storm"
        MSG="Modo Turbo / Máximo 100% 🌪️"
        ;;
    turbo)
        NEXT="quiet"
        sudo /usr/local/bin/set-fan-mode quiet >/dev/null 2>&1
        ICON="audio-volume-muted"
        MSG="Modo Silencioso 🔇"
        ;;
    quiet|*)
        NEXT="normal"
        sudo /usr/local/bin/set-fan-mode normal >/dev/null 2>&1
        ICON="preferences-system-power"
        MSG="Modo Automático / Normal ❄️"
        ;;
esac

echo "$NEXT" > "$STATE_FILE"

# Send notification if notify-send is available
if command -v notify-send &>/dev/null; then
    notify-send -u normal -t 2000 -h string:x-canonical-private-synchronous:aorus-fan \
        -i "$ICON" "Aorus Control Center" "$MSG"
fi

echo "$MSG"
