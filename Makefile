# Handy commands while working on the widgets (the AUR package doesn't use this file).
WIDGETS := $(wildcard plasmoids/*)

.PHONY: sync check install uninstall reload

# Copy the shared helper into every widget.
sync:
	@for d in $(WIDGETS); do cp shared/Nexus.qml $$d/contents/ui/Nexus.qml; done

check: sync
	sh tests/check.sh

# Install (or update) the widgets for your user only, in ~/.local/share/plasma/plasmoids.
install: sync
	@for d in $(WIDGETS); do kpackagetool6 -t Plasma/Applet -u $$d 2>/dev/null || kpackagetool6 -t Plasma/Applet -i $$d; done

# Remove the copies installed by "make install".
uninstall:
	@for d in $(WIDGETS); do kpackagetool6 -t Plasma/Applet --remove $$(basename $$d) || true; done

# Restart plasmashell so it loads the new QML.
reload:
	systemctl --user restart plasma-plasmashell.service
