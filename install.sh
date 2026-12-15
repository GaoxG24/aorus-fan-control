#!/usr/bin/env bash
set -euo pipefail

if [[ $EUID -ne 0 ]]; then
    echo "[!] Por favor ejecuta este instalador con sudo:"
    echo "    sudo ./install.sh"
    exit 1
fi

DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"

detect_distro() {
    if [[ -f /etc/os-release ]]; then
        . /etc/os-release
        echo "${ID:-unknown} ${ID_LIKE:-}"
    else
        echo "unknown"
    fi
}

install_deps_if_needed() {
    local missing=0
    for cmd in gcc make python3; do
        command -v "$cmd" &>/dev/null || missing=1
    done
    python3 -c "import gi; gi.require_version('Gtk', '4.0'); gi.require_version('Adw', '1')" 2>/dev/null || missing=1

    if [[ $missing -eq 0 ]]; then
        return 0
    fi

    echo "[*] Faltan dependencias (gcc, make, GTK4/Libadwaita, PyGObject, lm-sensors o libusb)."
    local distro
    distro="$(detect_distro)"

    if command -v apt-get &>/dev/null; then
        echo "[*] Instalando dependencias con apt (Debian/Ubuntu)..."
        apt-get update
        apt-get install -y gcc make python3 python3-gi gir1.2-gtk-4.0 gir1.2-adw-1 lm-sensors libusb-1.0-0 libnotify-bin
        apt-get install -y pkexec polkitd || apt-get install -y policykit-1 || true
    elif command -v dnf &>/dev/null; then
        echo "[*] Instalando dependencias con dnf (Fedora/RHEL)..."
        dnf install -y gcc make python3 python3-gobject gtk4 libadwaita lm_sensors libusb1 polkit libnotify
    elif command -v pacman &>/dev/null; then
        echo "[*] Instalando dependencias con pacman (Arch/CachyOS)..."
        pacman -S --needed --noconfirm gcc make python python-gobject gtk4 libadwaita lm_sensors libusb polkit libnotify
    elif command -v zypper &>/dev/null; then
        echo "[*] Instalando dependencias con zypper (openSUSE)..."
        zypper --non-interactive install gcc make python3 python3-gobject gtk4 libadwaita lm_sensors libusb-1_0-0 polkit libnotify-tools
    else
        echo "[!] Distribución no reconocida ($distro). Instala manualmente: gcc, make, python3, pygobject, gtk4, libadwaita, lm-sensors, libusb-1.0, polkit, libnotify."
    fi
}

install_deps_if_needed

echo "[*] Compilando e instalando Aorus Control Center en /usr/local..."
make -C "$DIR" clean build
make -C "$DIR" install PREFIX=/usr/local

if command -v gtk-update-icon-cache &>/dev/null; then
    gtk-update-icon-cache -f -t /usr/share/icons/hicolor >/dev/null 2>&1 || true
fi
if command -v update-desktop-database &>/dev/null; then
    update-desktop-database /usr/share/applications >/dev/null 2>&1 || true
fi

echo "[*] Habilitando servicios systemd (batería y teclas Fn)..."
systemctl daemon-reload >/dev/null 2>&1 || true
systemctl enable --now aorus-battery.service >/dev/null 2>&1 || true
systemctl enable --now aorus-hotkeyd.service >/dev/null 2>&1 || true

# Configure passwordless sudo + Super+Esc shortcut for the invoking desktop user
TARGET_USER="${SUDO_USER:-}"
if [[ -n "$TARGET_USER" && "$TARGET_USER" != "root" ]]; then
    echo "[*] Configurando permisos sin contraseña (sudoers) para '$TARGET_USER'..."
    /usr/local/bin/aorus-fan setup-nopasswd "$TARGET_USER" || true

    echo "[*] Intentando configurar atajo Super+Esc para '$TARGET_USER'..."
    USER_UID="$(id -u "$TARGET_USER")"
    USER_DBUS="unix:path=/run/user/${USER_UID}/bus"
    if [[ -S "/run/user/${USER_UID}/bus" ]]; then
        su - "$TARGET_USER" -c "DBUS_SESSION_BUS_ADDRESS='$USER_DBUS' DISPLAY='${DISPLAY:-:0}' WAYLAND_DISPLAY='${WAYLAND_DISPLAY:-}' XDG_CURRENT_DESKTOP='${XDG_CURRENT_DESKTOP:-}' DESKTOP_SESSION='${DESKTOP_SESSION:-}' /usr/local/bin/aorus-fan-setup-shortcut" || true
    else
        echo "    (Para activar el atajo Super+Esc luego, abre la app y pulsa el botón del teclado o ejecuta: aorus-fan setup-shortcut)"
    fi
fi

echo ""
echo "[✓] ¡Instalación completada con éxito!"
echo "  • App gráfica: busca 'Aorus Control Center' o ejecuta 'aorus-fan-gui'"
echo "  • Terminal:    'aorus-fan status | gaming | quiet | normal | battery 80 | rgb wave'"
echo "  • Atajos:      Fn + Esc (ventiladores), Fn + F3/F4 (brillo), o Super + Esc"
