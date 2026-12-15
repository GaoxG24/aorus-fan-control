Name:           aorus-fan-control
Version:        2.3.2
Release:        1%{?dist}
Summary:        Aorus Control Center for Gigabyte Aorus / Aero laptops on Linux

License:        MIT
URL:            https://github.com/GaoxG24/aorus-fan-control
Source0:        %{name}-%{version}.tar.gz

BuildRequires:  gcc
BuildRequires:  make

Requires:       python3
Requires:       python3-gobject
Requires:       gtk4
Requires:       libadwaita
Requires:       lm_sensors
Requires:       libusb1
Requires:       polkit
Requires:       libnotify

%description
Aorus Control Center provides a native GTK4/Libadwaita GUI, CLI, persistent
battery charge limiter (systemd), Super+Esc global hotkey support, and USB
RGB keyboard controller for Gigabyte Aorus / Aero laptops (tested on AORUS 15P XD).

%prep
%setup -q

%build
make build CFLAGS="%{optflags}"

%install
rm -rf %{buildroot}
make install PREFIX=/usr DESTDIR=%{buildroot}

%post
if command -v systemctl >/dev/null 2>&1 && [ -d /run/systemd/system ]; then
    systemctl daemon-reload >/dev/null 2>&1 || true
    systemctl enable aorus-battery.service aorus-hotkeyd.service >/dev/null 2>&1 || true
    systemctl start aorus-battery.service aorus-hotkeyd.service >/dev/null 2>&1 || true
fi
if command -v gtk-update-icon-cache >/dev/null 2>&1; then
    gtk-update-icon-cache -f -t %{_datadir}/icons/hicolor >/dev/null 2>&1 || true
fi
if command -v update-desktop-database >/dev/null 2>&1; then
    update-desktop-database %{_datadir}/applications >/dev/null 2>&1 || true
fi

%preun
if [ $1 -eq 0 ] && command -v systemctl >/dev/null 2>&1 && [ -d /run/systemd/system ]; then
    systemctl disable --now aorus-battery.service aorus-hotkeyd.service >/dev/null 2>&1 || true
fi

%postun
if [ $1 -eq 0 ] && command -v systemctl >/dev/null 2>&1 && [ -d /run/systemd/system ]; then
    systemctl daemon-reload >/dev/null 2>&1 || true
fi

%files
%license LICENSE
%doc README.md
%{_bindir}/p37ec-aorus15g
%{_bindir}/set-fan-mode
%{_bindir}/aorus-fan
%{_bindir}/aorus-fan-gui
%{_bindir}/aorus-rgb-ctl
%{_bindir}/aorus-fan-toggle
%{_bindir}/aorus-fan-setup-shortcut
%{_bindir}/aorus-hotkeyd
%{_datadir}/icons/hicolor/scalable/apps/aorus-fan.svg
%{_datadir}/applications/aorus-fan.desktop
%{_datadir}/polkit-1/actions/org.aorus.fancontrol.policy
/usr/lib/systemd/system/aorus-battery.service
/usr/lib/systemd/system/aorus-hotkeyd.service
/usr/lib/systemd/system-sleep/aorus-battery.sh
%dir %{_sysconfdir}/aorus-fan
%config(noreplace) %{_sysconfdir}/aorus-fan/battery_limit
