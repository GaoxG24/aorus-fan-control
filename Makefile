PREFIX ?= /usr/local
BINDIR ?= $(PREFIX)/bin
SYSCONFDIR ?= /etc
SYSTEMD_UNITDIR ?= /usr/lib/systemd/system
SYSTEMD_SLEEPDIR ?= /usr/lib/systemd/system-sleep
DATADIR ?= /usr/share

CC ?= gcc
CFLAGS ?= -O2 -Wall -Wextra

TARGET = p37ec-aorus15g

.PHONY: all build install uninstall clean

all: build

build: $(TARGET)

$(TARGET): p37ec-aorus15g.c
	$(CC) $(CFLAGS) p37ec-aorus15g.c -o $(TARGET) -lm

install: build
	install -d $(DESTDIR)$(BINDIR)
	install -m 0755 $(TARGET) $(DESTDIR)$(BINDIR)/p37ec-aorus15g
	install -m 0755 set-fan-mode.sh $(DESTDIR)$(BINDIR)/set-fan-mode
	install -m 0755 aorus-fan $(DESTDIR)$(BINDIR)/aorus-fan
	install -m 0755 aorus-fan-gui $(DESTDIR)$(BINDIR)/aorus-fan-gui
	install -m 0755 aorus-rgb-ctl $(DESTDIR)$(BINDIR)/aorus-rgb-ctl
	install -m 0755 aorus-fan-toggle $(DESTDIR)$(BINDIR)/aorus-fan-toggle
	install -m 0755 aorus-fan-setup-shortcut $(DESTDIR)$(BINDIR)/aorus-fan-setup-shortcut
	install -m 0755 aorus-hotkeyd $(DESTDIR)$(BINDIR)/aorus-hotkeyd

	install -d $(DESTDIR)$(DATADIR)/icons/hicolor/scalable/apps
	install -m 0644 aorus-fan.svg $(DESTDIR)$(DATADIR)/icons/hicolor/scalable/apps/aorus-fan.svg

	install -d $(DESTDIR)$(DATADIR)/applications
	install -m 0644 aorus-fan.desktop $(DESTDIR)$(DATADIR)/applications/aorus-fan.desktop

	install -d $(DESTDIR)$(DATADIR)/polkit-1/actions
	install -m 0644 polkit/org.aorus.fancontrol.policy $(DESTDIR)$(DATADIR)/polkit-1/actions/org.aorus.fancontrol.policy

	install -d $(DESTDIR)$(SYSTEMD_UNITDIR)
	install -m 0644 aorus-battery.service $(DESTDIR)$(SYSTEMD_UNITDIR)/aorus-battery.service
	install -m 0644 aorus-hotkeyd.service $(DESTDIR)$(SYSTEMD_UNITDIR)/aorus-hotkeyd.service

	install -d $(DESTDIR)$(SYSTEMD_SLEEPDIR)
	install -m 0755 packaging/common/aorus-battery-sleep.sh $(DESTDIR)$(SYSTEMD_SLEEPDIR)/aorus-battery.sh

	install -d $(DESTDIR)$(SYSCONFDIR)/aorus-fan
	if [ ! -f "$(DESTDIR)$(SYSCONFDIR)/aorus-fan/battery_limit" ]; then \
		echo "80" > "$(DESTDIR)$(SYSCONFDIR)/aorus-fan/battery_limit"; \
		chmod 0644 "$(DESTDIR)$(SYSCONFDIR)/aorus-fan/battery_limit"; \
	fi

uninstall:
	rm -f $(DESTDIR)$(BINDIR)/p37ec-aorus15g
	rm -f $(DESTDIR)$(BINDIR)/set-fan-mode
	rm -f $(DESTDIR)$(BINDIR)/aorus-fan
	rm -f $(DESTDIR)$(BINDIR)/aorus-fan-gui
	rm -f $(DESTDIR)$(BINDIR)/aorus-rgb-ctl
	rm -f $(DESTDIR)$(BINDIR)/aorus-fan-toggle
	rm -f $(DESTDIR)$(BINDIR)/aorus-fan-setup-shortcut
	rm -f $(DESTDIR)$(BINDIR)/aorus-hotkeyd
	rm -f $(DESTDIR)$(DATADIR)/icons/hicolor/scalable/apps/aorus-fan.svg
	rm -f $(DESTDIR)$(DATADIR)/applications/aorus-fan.desktop
	rm -f $(DESTDIR)$(DATADIR)/polkit-1/actions/org.aorus.fancontrol.policy
	rm -f $(DESTDIR)$(SYSTEMD_UNITDIR)/aorus-battery.service
	rm -f $(DESTDIR)$(SYSTEMD_UNITDIR)/aorus-hotkeyd.service
	rm -f $(DESTDIR)$(SYSTEMD_SLEEPDIR)/aorus-battery.sh

clean:
	rm -f $(TARGET)
