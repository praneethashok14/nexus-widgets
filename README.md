# NEXUS Widgets for KDE Plasma 6

Desktop and panel widgets for [NEXUS](https://github.com/praneethashok14/nexus-hub).
They are a companion to NEXUS: each one hands its work to the NEXUS you already have
(same settings, AI providers and history), so there is no second app to set up.

| Widget | On the desktop | In a panel | What it talks to |
|---|---|---|---|
| **Nexus Search** | a search bar | the NEXUS icon | opens Nexus Search (`nexus --search`), the same window as Meta+Space |
| **Ask AI** | a question box with provider and model pickers | an icon with a pop-up | sends your question to a new NEXUS AI Chat (`nexus --ask "…" --provider … --model …`); "Default" uses NEXUS's default provider and model |
| **System Monitor** | CPU, memory, swap, disk, temperature, network | small CPU and RAM meters | Plasma's system sensors; *Open in NEXUS* opens the NEXUS System Monitor |
| **Clipboard** | your clipboard history | an icon with a pop-up | reads the history NEXUS keeps; click an entry to copy it again; *Open in NEXUS* to pin or delete |

![Nexus Search on the desktop](screenshots/search-desktop.png)
![Ask AI](screenshots/ask-ai.png)
![System Monitor](screenshots/monitor.png)
![Clipboard](screenshots/clipboard.png)

In a panel the System Monitor shrinks to two meters (horizontal panel, or stacked in a
vertical one) and opens the full view when clicked:

![System Monitor in a panel](screenshots/monitor-panel.png)

## Install

From the AUR:

```sh
yay -S nexus-widgets      # or paru -S …
```

Then right-click the desktop or a panel → **Add Widgets…** → search for "NEXUS" and drag
the ones you want onto the desktop or a panel. You may need to log out and back in once
(or run `systemctl --user restart plasma-plasmashell`) before they show up.

Needs NEXUS **0.1.1 or newer** (`nexus-hub`), which added `nexus --ask`.

## Tips

- Every widget can have its own keyboard shortcut: right-click it → *Configure…* →
  *Keyboard Shortcuts*. For Nexus Search that shortcut opens the search window.
- The Clipboard widget only reads NEXUS's history (in `~/.local/share/nexus/nexus.db`,
  or `$NEXUS_DATA_DIR`). NEXUS has to have run at least once, and it records copies while
  it's running. Copying goes through Plasma's clipboard (Klipper), like NEXUS itself.
- The System Monitor uses Plasma's own sensors (`ksystemstats`), so it works even while
  NEXUS is closed. Temperature shows when your CPU reports one.
- If a widget says NEXUS isn't installed, install `nexus-hub`.

## Working on the widgets

```sh
make install     # install/update them for your user only (~/.local/share/plasma/plasmoids)
make reload      # restart plasmashell to load your changes
make check       # the same checks the package runs
plasmawindowed io.github.praneethashok14.nexus.askai   # try one in its own window
```

`shared/Nexus.qml` is the small helper every widget uses to run NEXUS. Edit it there and
run `make sync` (or `make check`, which syncs first) to copy it into each widget.

Layout:

```
plasmoids/io.github.praneethashok14.nexus.search/     metadata.json + contents/ui/main.qml
plasmoids/io.github.praneethashok14.nexus.askai/
plasmoids/io.github.praneethashok14.nexus.monitor/
plasmoids/io.github.praneethashok14.nexus.clipboard/
shared/Nexus.qml        runs commands and starts NEXUS (copied into each widget)
tests/check.sh          metadata, QML syntax and kpackagetool6 install checks
aur/PKGBUILD, .SRCINFO  the AUR package
```

## License

MIT
