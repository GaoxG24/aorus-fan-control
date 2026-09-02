#!/usr/bin/env bash
set -e

if [[ $EUID -ne 0 ]]; then
    echo "[!] Por favor ejecuta este instalador con sudo:"
    echo "    sudo ./install.sh"
    exit 1
fi

DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"

echo "[*] Compilando p37ec-aorus15g..."
g++ -O2 "$DIR/p37ec-aorus15g.c" -o "$DIR/p37ec-aorus15g"

echo "[*] Instalando binarios y scripts en /usr/local/bin..."
cp "$DIR/p37ec-aorus15g" /usr/local/bin/
cp "$DIR/set-fan-mode.sh" /usr/local/bin/set-fan-mode
cp "$DIR/aorus-fan" /usr/local/bin/aorus-fan
cp "$DIR/aorus-fan-gui" /usr/local/bin/aorus-fan-gui
cp "$DIR/aorus-rgb-ctl" /usr/local/bin/aorus-rgb-ctl

chmod 755 /usr/local/bin/p37ec-aorus15g
chmod 755 /usr/local/bin/set-fan-mode
chmod 755 /usr/local/bin/aorus-fan
chmod 755 /usr/local/bin/aorus-fan-gui
chmod 755 /usr/local/bin/aorus-rgb-ctl

echo "[*] Instalando icono y lanzador de escritorio..."
mkdir -p /usr/share/icons/hicolor/scalable/apps /usr/share/applications
cp "$DIR/aorus-fan.svg" /usr/share/icons/hicolor/scalable/apps/
cp "$DIR/aorus-fan.desktop" /usr/share/applications/

echo "[*] Configurando persistencia del límite de batería en el arranque..."
mkdir -p /etc/aorus-fan
if [[ ! -f /etc/aorus-fan/battery_limit ]]; then
    echo "80" > /etc/aorus-fan/battery_limit
fi

echo "[*] Instalando y habilitando servicio systemd de batería..."
cp "$DIR/aorus-battery.service" /etc/systemd/system/
systemctl daemon-reload
systemctl enable --now aorus-battery.service

echo "[*] Instalando hook de reactivación tras suspensión..."
mkdir -p /etc/systemd/system-sleep
cat << 'SLEEP_EOF' > /etc/systemd/system-sleep/aorus-battery.sh
#!/bin/sh
case "$1/$2" in
    post/*)
        /usr/local/bin/aorus-fan battery restore >/dev/null 2>&1 || true
        ;;
esac
SLEEP_EOF
chmod 755 /etc/systemd/system-sleep/aorus-battery.sh

echo ""
echo "[✓] ¡Instalación completada con éxito!"
echo "Ahora puedes:"
echo " 1. Abrir 'Aorus Fan Control' desde tu menú de aplicaciones (Fuzzel / Rofi / Niri)."
echo " 2. O ejecutar 'aorus-fan-gui' desde tu terminal."
echo " 3. O usar el comando CLI 'sudo aorus-fan status / gaming / quiet / normal / battery 80'."
echo " 4. El límite de batería ahora es 100% PERSISTENTE al encender o reiniciar."
