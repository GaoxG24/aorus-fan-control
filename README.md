<p align="center">
  <img src="aorus-fan.svg" width="128" height="128" alt="Aorus Control Center Logo"/>
</p>

<h1 align="center">Aorus Control Center para Linux</h1>

<p align="center">
  Controlador de ventiladores, límite persistente de batería, atajo rápido y teclado RGB (Aorus Fusion) para laptops <strong>Gigabyte Aorus / Aero</strong> en cualquier distribución Linux.
</p>

---

## Características

* **Interfaz gráfica nativa (GTK4 + Libadwaita)** (`aorus-fan-gui`) con monitoreo pasivo de temperaturas (CPU/GPU), RPM y estado de batería.
* **Perfiles de ventiladores:** `Normal (Auto)`, `Silencioso (Quiet)`, `Gaming`, `Deep Control`, velocidad fija (`fix 30–100%`) y automático con tope (`automax 30–100%`).
* **Doble backend de hardware:**
  1. **EC directo (`ec_sys`)** mediante `p37ec-aorus15g` (basado en [rcassani/p37-ec-aorus15g](https://github.com/rcassani/p37-ec-aorus15g)).
  2. **Fallback automático por WMI (`aorus_laptop` / `gigabyte-laptop-wmi`)** en `/sys/devices/platform/aorus_laptop/`, ideal para kernels sin `ec_sys` o sistemas con **Secure Boot** (como Fedora o Ubuntu).
* **Límite de carga de batería persistente (`60%–100%`):** incluye servicio `systemd` (`aorus-battery.service`) y hook al despertar de suspensión.
* **Controlador USB-HID de teclado RGB (`aorus-rgb-ctl`):** compatible con teclados ITE 829x (`1044:7a3f`), con efectos (`wave`, `breathing`, `neon`, `ripple`, `raindrop`, `flash`, `rotate`) y colores estáticos.
* **Teclas `Fn` nativas sin DKMS (`aorus-hotkeyd`):** escucha directamente el teclado USB-HID (`1044:7a3f`/`7a3c`/`7a39`) para habilitar **`Fn + Esc`** (cambiar perfil de ventilador) y **`Fn + F3 / F4`** (bajar/subir brillo) en cualquier kernel y distribución, sin módulos de kernel externos.
* **Atajo global `Super + Esc` listo en 1 clic:** alterna perfiles (`Normal → Gaming → Turbo 100% → Deep Control → Silencioso`) con notificación en pantalla. Compatible con **GNOME, KDE Plasma, XFCE, Cinnamon, Hyprland, Sway y Niri**.

---

## Instalación

### Opción 1: Paquetes `.deb`, `.rpm` y Arch (Releases)
Descarga el paquete correspondiente desde la sección **[Releases](../../releases)**:

* **Debian / Ubuntu / Linux Mint / Pop!_OS (`.deb`):**
  ```bash
  sudo apt install ./aorus-fan-control_*_amd64.deb
  ```
* **Fedora / Nobara / RHEL (`.rpm`):**
  ```bash
  sudo dnf install ./aorus-fan-control-*.x86_64.rpm
  ```
* **Arch Linux / CachyOS / EndeavourOS (`.pkg.tar.zst`):**
  ```bash
  sudo pacman -U ./aorus-fan-control-*.pkg.tar.zst
  ```

### Opción 2: Instalador universal (cualquier distribución Linux)
```bash
git clone https://github.com/GaoxG24/aorus-fan-control.git
cd aorus-fan-control
sudo ./install.sh
```
`install.sh` detecta `apt`, `dnf`, `pacman` o `zypper`, instala dependencias si faltan, compila `p37ec-aorus15g`, instala la app y habilita el servicio de batería y el atajo `Super + Esc`.

> **Nota para Fedora / Ubuntu con Secure Boot o límite de batería:**
> Para usar el límite de carga de batería (o controlar los ventiladores si tu kernel bloquea `ec_sys` por Secure Boot), instala el módulo DKMS [`gigabyte-laptop-wmi`](https://github.com/tangalbert919/gigabyte-laptop-wmi) (en Arch/CachyOS: `yay -S gigabyte-laptop-wmi-dkms-git`).

---

## Teclas `Fn` nativas (`Fn + Esc`, `Fn + F3 / F4`) y atajo `Super + Esc`

### Soporte automático de `Fn + Esc` y `Fn + F3 / F4` (sin DKMS)
En laptops Gigabyte Aorus/Aero (como la **15P XD** con teclado USB-HID `1044:7a3f`), `Fn + Esc` (`04 00 00 84`), `Fn + F3` (`04 00 00 7d`) y `Fn + F4` (`04 00 00 7e`) envían reportes HID de fabricante que Linux ignora por defecto.

Al instalar este proyecto se activa automáticamente el servicio **`aorus-hotkeyd.service`**, que captura esos reportes en `/dev/hidraw*` (sin necesidad de compilar drivers DKMS que se rompen al actualizar el kernel):
* **`Fn + Esc`**: alterna el perfil de ventiladores con notificación en pantalla.
* **`Fn + F3` / `Fn + F4`**: baja y sube el brillo de la pantalla directamente en `/sys/class/backlight/` (con fallback a `brightnessctl`).

### Atajo adicional `Super + Esc`
Si también quieres usar **`Super + Esc`**, puedes activarlo de dos formas:
* Desde la app gráfica: haz clic en el **icono de teclado** en la esquina superior izquierda.
* O desde la terminal (con tu usuario normal, sin `sudo`):
  ```bash
  aorus-fan setup-shortcut
  ```

Si prefieres que el atajo no pida contraseña cada vez, ejecuta una sola vez:
```bash
sudo aorus-fan setup-nopasswd "$USER"
```

---

## Uso por terminal (CLI)

```bash
aorus-fan status              # Temperaturas, RPM, modo actual y batería
sudo aorus-fan normal         # Modo automático estándar
sudo aorus-fan quiet          # Modo silencioso
sudo aorus-fan gaming         # Modo gaming / alto rendimiento
sudo aorus-fan deepcontrol    # Curva profunda
sudo aorus-fan fix 75         # Fijar ventiladores al 75% (30-100)
sudo aorus-fan automax 85     # Automático con tope máximo al 85%

sudo aorus-fan battery 80     # Limitar carga de batería al 80% (persistente)
sudo aorus-fan battery 60     # Limitar carga al 60%
sudo aorus-fan battery 100    # Carga completa al 100%

sudo aorus-fan rgb wave 100   # Teclado RGB efecto ola al 100%
sudo aorus-fan rgb cyan 80    # Color cian al 80%
sudo aorus-fan rgb off        # Apagar iluminación RGB
```

---

## Desinstalación

* Si instalaste con `.deb` / `.rpm` / `pacman`, desinstala con `apt remove`, `dnf remove` o `pacman -R`.
* Si instalaste con `install.sh`:
  ```bash
  cd aorus-fan-control
  sudo ./uninstall.sh
  ```

## Licencia y Créditos

* Licencia **MIT** ([LICENSE](LICENSE)).
* Basado en [rcassani/p37-ec-aorus15g](https://github.com/rcassani/p37-ec-aorus15g) (y concepto original de Jason Ertel, Codesim LLC).
* GUI GTK4/Libadwaita, backend dual EC/WMI, persistencia de batería, controlador RGB, atajos cross-DE y empaquetado multi-distro por **GaoxG24**.
