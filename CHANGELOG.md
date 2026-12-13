# Changelog

## 1.1.1 (2026-12-13)

- All four widgets use the NEXUS logo as their icon (in Add Widgets and the panel).

## 1.1.0 (2026-12-12)

- **Ask AI**: pick the AI provider and model right in the widget. The lists come from
  NEXUS (`nexus --models`, only the providers you turned on), you can type any other
  model name, and the widget remembers your choice. "Default" keeps using NEXUS's
  default provider and model. Needs NEXUS 1.0.0 or newer.

## 1.0.0 (2026-12-11)

First release, for KDE Plasma 6 and NEXUS 0.1.1 or newer.

- **Nexus Search**: a search bar on the desktop or the NEXUS icon in a panel; opens
  Nexus Search. The widget's own keyboard shortcut opens it too.
- **Ask AI**: type a question, press Enter, and NEXUS answers it in a new AI Chat with
  your default provider and model. Shift+Enter for a new line; *Open AI Chat* button.
- **System Monitor**: CPU (with temperature), memory, swap, disk and network from
  Plasma's sensors; two compact meters in a panel; *Open in NEXUS* for the full monitor.
- **Clipboard**: the NEXUS clipboard history, pinned items first, with a filter box.
  Click an entry to copy it again (text is copied exactly, newlines included).
