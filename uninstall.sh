#!/usr/bin/env bash
if [[ $EUID -ne 0 ]]; then
    echo "Ejecuta con sudo: sudo ./uninstall.sh"
    exit 1
fi

echo "[*] Deteniendo y deshabilitando servicio de batería..."
systemctl disable --now aorus-battery.service 2>/dev/null || true
rm -f /etc/systemd/system/aorus-battery.service
rm -f /etc/systemd/system-sleep/aorus-battery.sh
systemctl daemon-reload 2>/dev/null || true

rm -f /usr/local/bin/p37ec-aorus15g
rm -f /usr/local/bin/set-fan-mode
rm -f /usr/local/bin/aorus-fan
rm -f /usr/local/bin/aorus-fan-gui
rm -f /usr/local/bin/aorus-rgb-ctl
rm -f /usr/share/applications/aorus-fan.desktop
rm -f /usr/share/icons/hicolor/scalable/apps/aorus-fan.svg
echo "[✓] Desinstalado completamente."
