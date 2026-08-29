#!/usr/bin/env bash
if [[ $EUID -ne 0 ]]; then
    echo "Ejecuta con sudo: sudo ./uninstall.sh"
    exit 1
fi

rm -f /usr/local/bin/p37ec-aorus15g
rm -f /usr/local/bin/set-fan-mode
rm -f /usr/local/bin/aorus-fan
echo "[✓] Desinstalado de /usr/local/bin"
