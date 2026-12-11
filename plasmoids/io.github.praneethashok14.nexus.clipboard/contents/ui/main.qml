/*
 * Clipboard widget: shows the clipboard history NEXUS keeps (pinned items
 * first) and copies an entry again when you click it. It only reads the NEXUS
 * database; pinning, deleting and clearing stay in NEXUS ("Open in NEXUS").
 *
 * SPDX-License-Identifier: MIT
 */
import QtQuick
import QtQuick.Layouts
import org.kde.plasma.plasmoid
import org.kde.plasma.core as PlasmaCore
import org.kde.plasma.components as PlasmaComponents
import org.kde.plasma.extras as PlasmaExtras
import org.kde.kirigami as Kirigami

PlasmoidItem {
    id: root

    readonly property bool onDesktop: Plasmoid.formFactor === PlasmaCore.Types.Planar
        || Plasmoid.formFactor === PlasmaCore.Types.MediaCenter

    // Same place NEXUS keeps its data (NEXUS_DATA_DIR, else ~/.local/share/nexus).
    readonly property string dbVar: 'db="${NEXUS_DATA_DIR:-${XDG_DATA_HOME:-$HOME/.local/share}/nexus}/nexus.db"; '

    // "loading", "ok", "nodb" (NEXUS hasn't run yet), "nosqlite", "error"
    property string loadState: "loading"
    property string message: ""
    property int copiedId: -1
    property string copyError: ""

    function refresh() {
        nexus.run(dbVar + '[ -f "$db" ] || exit 3; command -v sqlite3 >/dev/null || exit 127; '
            + 'sqlite3 -json -cmd ".timeout 2000" "$db" '
            + '"SELECT id, substr(content, 1, 400) AS text, pinned FROM clipboard ORDER BY pinned DESC, last_used DESC LIMIT 100"',
            (code, out, err) => {
                if (code === 3) {
                    root.loadState = "nodb";
                    history.clear();
                    return;
                }
                if (code === 127) {
                    root.loadState = "nosqlite";
                    return;
                }
                if (code !== 0) {
                    root.loadState = "error";
                    root.message = err.trim();
                    return;
                }
                let rows = [];
                try {
                    rows = out.trim() ? JSON.parse(out) : [];
                } catch (e) {
                    root.loadState = "error";
                    root.message = String(e);
                    return;
                }
                history.clear();
                for (const r of rows) {
                    history.append({ entryId: Number(r.id), content: String(r.text), pinned: Number(r.pinned) === 1 });
                }
                root.loadState = "ok";
            });
    }

    // Copy one entry, by id, through Klipper (the Plasma clipboard), the same way NEXUS does.
    // The trailing "x" keeps any newlines at the end of the text.
    function copy(id) {
        nexus.run(dbVar + 'v=$(sqlite3 -newline "" -cmd ".timeout 2000" "$db" "SELECT content FROM clipboard WHERE id=' + Number(id) + '"; printf x) && v=${v%x} && '
            + 'qdbus6 org.kde.klipper /klipper org.kde.klipper.klipper.setClipboardContents "$v" >/dev/null',
            (code, out, err) => {
                if (code === 0) {
                    root.copyError = "";
                    root.copiedId = id;
                    copiedTimer.restart();
                    if (!root.onDesktop) {
                        root.expanded = false;
                    }
                } else {
                    root.copyError = i18n("Couldn't copy. Is the Plasma clipboard running?");
                }
            });
    }

    Plasmoid.icon: "edit-paste"
    toolTipMainText: i18n("Clipboard")
    toolTipSubText: i18n("Your NEXUS clipboard history")
    switchWidth: Kirigami.Units.gridUnit * 12
    switchHeight: Kirigami.Units.gridUnit * 10

    onExpandedChanged: {
        if (root.expanded) {
            refresh();
        }
    }
    Component.onCompleted: refresh()

    Nexus { id: nexus }
    ListModel { id: history }

    // Keep the list current while you can see it.
    Timer {
        interval: 3000
        repeat: true
        running: root.expanded || root.onDesktop
        onTriggered: root.refresh()
    }
    Timer {
        id: copiedTimer
        interval: 1500
        onTriggered: root.copiedId = -1
    }

    fullRepresentation: PlasmaExtras.Representation {
        id: full

        Layout.minimumWidth: Kirigami.Units.gridUnit * 14
        Layout.minimumHeight: Kirigami.Units.gridUnit * 12
        Layout.preferredWidth: Kirigami.Units.gridUnit * 20
        Layout.preferredHeight: Kirigami.Units.gridUnit * 22

        collapseMarginsHint: true

        header: PlasmaExtras.PlasmoidHeading {
            ColumnLayout {
                anchors.fill: parent
                RowLayout {
                    Layout.fillWidth: true
                    Kirigami.Icon {
                        source: "edit-paste"
                        Layout.preferredWidth: Kirigami.Units.iconSizes.smallMedium
                        Layout.preferredHeight: Kirigami.Units.iconSizes.smallMedium
                    }
                    PlasmaExtras.Heading {
                        Layout.fillWidth: true
                        level: 3
                        text: i18n("Clipboard")
                        elide: Text.ElideRight
                    }
                    PlasmaComponents.ToolButton {
                        icon.name: "nexus"
                        text: i18n("Open in NEXUS")
                        display: full.width > Kirigami.Units.gridUnit * 16 ? PlasmaComponents.AbstractButton.TextBesideIcon : PlasmaComponents.AbstractButton.IconOnly
                        PlasmaComponents.ToolTip.text: i18n("Pin, delete or search everything in NEXUS")
                        PlasmaComponents.ToolTip.visible: hovered
                        onClicked: {
                            nexus.nexus("--section clipboard");
                            if (!root.onDesktop) {
                                root.expanded = false;
                            }
                        }
                    }
                }
                PlasmaExtras.SearchField {
                    id: filter
                    Layout.fillWidth: true
                    visible: root.loadState === "ok" && history.count > 0
                    focus: true
                }
            }
        }

        contentItem: PlasmaComponents.ScrollView {
            id: scroll

            ListView {
                id: list
                clip: true
                model: history
                spacing: 0
                highlightMoveDuration: 0
                keyNavigationEnabled: true

                delegate: PlasmaComponents.ItemDelegate {
                    id: entry
                    required property int index
                    required property int entryId
                    required property string content
                    required property bool pinned
                    readonly property string needle: filter.text.toLowerCase()
                    readonly property bool matches: needle.length === 0 || content.toLowerCase().indexOf(needle) !== -1

                    width: ListView.view.width
                    height: matches ? implicitHeight : 0
                    visible: matches

                    contentItem: RowLayout {
                        spacing: Kirigami.Units.smallSpacing
                        Kirigami.Icon {
                            source: root.copiedId === entry.entryId ? "dialog-ok-apply" : (entry.pinned ? "pin" : "edit-paste")
                            Layout.preferredWidth: Kirigami.Units.iconSizes.small
                            Layout.preferredHeight: Kirigami.Units.iconSizes.small
                            opacity: entry.pinned || root.copiedId === entry.entryId ? 1 : 0.5
                        }
                        PlasmaComponents.Label {
                            Layout.fillWidth: true
                            text: root.copiedId === entry.entryId ? i18n("Copied") : entry.content.replace(/\s+/g, " ").trim()
                            maximumLineCount: 2
                            wrapMode: Text.Wrap
                            elide: Text.ElideRight
                            textFormat: Text.PlainText
                        }
                    }

                    PlasmaComponents.ToolTip.text: entry.content.length > 60 ? entry.content.substring(0, 400) : ""
                    PlasmaComponents.ToolTip.visible: hovered && entry.content.length > 60
                    PlasmaComponents.ToolTip.delay: Kirigami.Units.toolTipDelay

                    onClicked: root.copy(entry.entryId)
                }

                PlasmaExtras.PlaceholderMessage {
                    anchors.centerIn: parent
                    width: parent.width - Kirigami.Units.gridUnit * 2
                    visible: root.loadState !== "ok" || history.count === 0
                    iconName: root.loadState === "error" || root.loadState === "nosqlite" ? "dialog-warning" : "edit-paste"
                    text: {
                        switch (root.loadState) {
                        case "loading": return i18n("Loading…");
                        case "nodb": return i18n("No clipboard history yet");
                        case "nosqlite": return i18n("sqlite3 is missing");
                        case "error": return i18n("Couldn't read the clipboard history");
                        default: return i18n("No clipboard history yet");
                        }
                    }
                    explanation: {
                        switch (root.loadState) {
                        case "nodb": return i18n("Start NEXUS once. It saves what you copy while it runs.");
                        case "nosqlite": return i18n("Install the sqlite package.");
                        case "error": return root.message;
                        case "ok": return i18n("NEXUS saves what you copy while it runs.");
                        default: return "";
                        }
                    }
                }
            }
        }

        footer: PlasmaComponents.Label {
            visible: text.length > 0
            text: nexus.error || root.copyError
            color: Kirigami.Theme.negativeTextColor
            wrapMode: Text.Wrap
            padding: Kirigami.Units.smallSpacing
        }
    }
}
