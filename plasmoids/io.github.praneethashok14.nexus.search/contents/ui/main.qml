/*
 * Nexus Search widget: a panel button or a desktop search bar that opens
 * Nexus Search (the same window as Meta+Space).
 *
 * SPDX-License-Identifier: MIT
 */
import QtQuick
import QtQuick.Layouts
import org.kde.plasma.plasmoid
import org.kde.plasma.core as PlasmaCore
import org.kde.plasma.components as PlasmaComponents
import org.kde.kirigami as Kirigami

PlasmoidItem {
    id: root

    readonly property bool onDesktop: Plasmoid.formFactor === PlasmaCore.Types.Planar
        || Plasmoid.formFactor === PlasmaCore.Types.MediaCenter

    function openSearch() {
        nexus.nexus("--search");
    }

    Plasmoid.icon: "nexus"
    toolTipMainText: i18n("Nexus Search")
    toolTipSubText: nexus.error || i18n("Find apps, files and settings, run a command or ask AI (Meta+Space)")
    preferredRepresentation: compactRepresentation
    activationTogglesExpanded: false

    Nexus { id: nexus }

    // The widget's own keyboard shortcut (set in its settings) opens search too.
    Connections {
        target: Plasmoid
        function onActivated() {
            root.openSearch();
        }
    }

    compactRepresentation: Item {
        id: compact

        Layout.minimumWidth: root.onDesktop ? Kirigami.Units.gridUnit * 10 : -1
        Layout.minimumHeight: root.onDesktop ? Kirigami.Units.gridUnit * 2 : -1
        Layout.preferredWidth: root.onDesktop ? Kirigami.Units.gridUnit * 18 : -1
        Layout.preferredHeight: root.onDesktop ? Kirigami.Units.gridUnit * 2.5 : -1

        // Panel: just the NEXUS icon.
        Kirigami.Icon {
            anchors.fill: parent
            visible: !root.onDesktop
            source: "nexus"
            active: mouse.containsMouse
        }

        // Desktop: a search bar that opens Nexus Search when clicked.
        Rectangle {
            id: bar
            anchors.left: parent.left
            anchors.right: parent.right
            anchors.verticalCenter: parent.verticalCenter
            height: Math.min(parent.height, Kirigami.Units.gridUnit * 3)
            visible: root.onDesktop
            radius: height / 2
            color: Kirigami.Theme.backgroundColor
            opacity: mouse.containsMouse ? 1 : 0.92
            border.width: 1
            border.color: mouse.containsMouse ? Kirigami.Theme.highlightColor
                : Qt.rgba(Kirigami.Theme.textColor.r, Kirigami.Theme.textColor.g, Kirigami.Theme.textColor.b, 0.2)

            Kirigami.Theme.colorSet: Kirigami.Theme.View
            Kirigami.Theme.inherit: false

            RowLayout {
                anchors.fill: parent
                anchors.leftMargin: bar.radius * 0.6
                anchors.rightMargin: bar.radius * 0.6
                spacing: Kirigami.Units.smallSpacing * 2

                Kirigami.Icon {
                    source: "nexus"
                    Layout.preferredWidth: Math.min(bar.height * 0.6, Kirigami.Units.iconSizes.medium)
                    Layout.preferredHeight: Layout.preferredWidth
                }
                PlasmaComponents.Label {
                    Layout.fillWidth: true
                    text: nexus.error || i18n("Search apps, files, settings or ask AI…")
                    color: nexus.error ? Kirigami.Theme.negativeTextColor : Kirigami.Theme.disabledTextColor
                    elide: Text.ElideRight
                }
                PlasmaComponents.Label {
                    visible: bar.width > Kirigami.Units.gridUnit * 14
                    text: i18nc("keyboard shortcut", "Meta+Space")
                    color: Kirigami.Theme.disabledTextColor
                    font: Kirigami.Theme.smallFont
                }
            }
        }

        MouseArea {
            id: mouse
            anchors.fill: root.onDesktop ? bar : parent
            hoverEnabled: true
            cursorShape: Qt.PointingHandCursor
            onClicked: root.openSearch()
        }
    }

    fullRepresentation: Item {}
}
