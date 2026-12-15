#!/usr/bin/env bash
set -euo pipefail

VERSION="${1:-2.3.3}"
ROOT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")/../.." && pwd)"
ARCH="$(dpkg --print-architecture 2>/dev/null || echo amd64)"
PKG_NAME="aorus-fan-control"
STAGE_DIR="$(mktemp -d)"
OUT_DIR="${OUT_DIR:-$ROOT_DIR/dist}"

trap 'rm -rf "$STAGE_DIR"' EXIT

mkdir -p "$OUT_DIR"
make -C "$ROOT_DIR" clean build
make -C "$ROOT_DIR" install PREFIX=/usr DESTDIR="$STAGE_DIR"

mkdir -p "$STAGE_DIR/DEBIAN"

cat > "$STAGE_DIR/DEBIAN/control" << EOF
Package: $PKG_NAME
Version: $VERSION
Section: utils
Priority: optional
Architecture: $ARCH
Maintainer: GaoxG24 <195970767+GaoxG24@users.noreply.github.com>
Depends: libc6, python3, python3-gi, gir1.2-gtk-4.0, gir1.2-adw-1, lm-sensors, libusb-1.0-0, pkexec | policykit-1, polkitd | policykit-1, libnotify-bin
Recommends: dkms
Homepage: https://github.com/GaoxG24/aorus-fan-control
Description: Aorus Control Center for Gigabyte Aorus / Aero laptops on Linux
 Native GTK4/Libadwaita GUI and CLI to control fan curves/modes, battery charge
 limits (with systemd persistence), and Aorus Fusion RGB keyboard lighting.
EOF

cat > "$STAGE_DIR/DEBIAN/conffiles" << EOF
/etc/aorus-fan/battery_limit
EOF

cat > "$STAGE_DIR/DEBIAN/postinst" << 'EOF'
#!/bin/sh
set -e
if [ "$1" = "configure" ]; then
    if command -v systemctl >/dev/null 2>&1 && [ -d /run/systemd/system ]; then
        systemctl daemon-reload >/dev/null 2>&1 || true
        systemctl enable aorus-battery.service aorus-hotkeyd.service >/dev/null 2>&1 || true
        systemctl start aorus-battery.service aorus-hotkeyd.service >/dev/null 2>&1 || true
    fi
    if command -v gtk-update-icon-cache >/dev/null 2>&1; then
        gtk-update-icon-cache -f -t /usr/share/icons/hicolor >/dev/null 2>&1 || true
    fi
    if command -v update-desktop-database >/dev/null 2>&1; then
        update-desktop-database /usr/share/applications >/dev/null 2>&1 || true
    fi
fi
exit 0
EOF

cat > "$STAGE_DIR/DEBIAN/prerm" << 'EOF'
#!/bin/sh
set -e
if [ "$1" = "remove" ] || [ "$1" = "purge" ]; then
    if command -v systemctl >/dev/null 2>&1 && [ -d /run/systemd/system ]; then
        systemctl disable --now aorus-battery.service aorus-hotkeyd.service >/dev/null 2>&1 || true
    fi
fi
exit 0
EOF

chmod 0755 "$STAGE_DIR/DEBIAN/postinst" "$STAGE_DIR/DEBIAN/prerm"

DEB_FILE="$OUT_DIR/${PKG_NAME}_${VERSION}_${ARCH}.deb"
dpkg-deb --build --root-owner-group "$STAGE_DIR" "$DEB_FILE"
echo "[✓] Built: $DEB_FILE"
