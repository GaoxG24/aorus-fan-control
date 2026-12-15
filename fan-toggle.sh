#!/usr/bin/env bash
# Compatibility wrapper for aorus-fan-toggle
SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
if command -v aorus-fan-toggle &>/dev/null; then
    exec aorus-fan-toggle "$@"
elif [[ -x "$SCRIPT_DIR/aorus-fan-toggle" ]]; then
    exec "$SCRIPT_DIR/aorus-fan-toggle" "$@"
else
    echo "[-] Error: aorus-fan-toggle no encontrado." >&2
    exit 1
fi
