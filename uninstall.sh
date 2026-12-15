#!/usr/bin/env bash
set -euo pipefail

if [[ $EUID -ne 0 ]]; then
    echo "Ejecuta con sudo: sudo ./uninstall.sh"
    exit 1
fi

DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"

echo "[*] Deteniendo y deshabilitando servicios systemd..."
systemctl disable --now aorus-battery.service 2>/dev/null || true
systemctl disable --now aorus-hotkeyd.service 2>/dev/null || true
rm -f /etc/systemd/system/aorus-battery.service
rm -f /etc/systemd/system/aorus-hotkeyd.service
rm -f /etc/systemd/system-sleep/aorus-battery.sh
systemctl daemon-reload 2>/dev/null || true

make -C "$DIR" uninstall PREFIX=/usr/local || true
make -C "$DIR" uninstall PREFIX=/usr || true
rm -f /etc/sudoers.d/aorus-fan

if command -v gtk-update-icon-cache &>/dev/null; then
    gtk-update-icon-cache -f -t /usr/share/icons/hicolor >/dev/null 2>&1 || true
fi
if command -v update-desktop-database &>/dev/null; then
    update-desktop-database /usr/share/applications >/dev/null 2>&1 || true
fi

echo "[✓] Desinstalado completamente."
