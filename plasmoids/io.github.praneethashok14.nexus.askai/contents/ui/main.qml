/*
 * Ask AI widget: type a question and NEXUS answers it in a new AI Chat,
 * using your default provider and model (`nexus --ask "question"`).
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

    function ask(text) {
        const question = text.trim();
        if (!question) {
            return false;
        }
        nexus.nexus("--ask " + nexus.quote(question));
        if (!onDesktop) {
            expanded = false;
        }
        return true;
    }

    Plasmoid.icon: "dialog-messages"
    toolTipMainText: i18n("Ask AI")
    toolTipSubText: i18n("Ask NEXUS a question. The answer opens in AI Chat.")
    switchWidth: Kirigami.Units.gridUnit * 12
    switchHeight: Kirigami.Units.gridUnit * 7

    Nexus { id: nexus }

    fullRepresentation: PlasmaExtras.Representation {
        id: full

        Layout.minimumWidth: Kirigami.Units.gridUnit * 14
        Layout.minimumHeight: Kirigami.Units.gridUnit * 8
        Layout.preferredWidth: Kirigami.Units.gridUnit * 22
        Layout.preferredHeight: Kirigami.Units.gridUnit * 11

        collapseMarginsHint: false

        header: PlasmaExtras.PlasmoidHeading {
            RowLayout {
                anchors.fill: parent
                Kirigami.Icon {
                    source: "nexus"
                    Layout.preferredWidth: Kirigami.Units.iconSizes.smallMedium
                    Layout.preferredHeight: Kirigami.Units.iconSizes.smallMedium
                }
                PlasmaExtras.Heading {
                    Layout.fillWidth: true
                    level: 3
                    text: i18n("Ask AI")
                    elide: Text.ElideRight
                }
                PlasmaComponents.ToolButton {
                    icon.name: "window-new"
                    text: i18n("Open AI Chat")
                    display: full.width > Kirigami.Units.gridUnit * 18 ? PlasmaComponents.AbstractButton.TextBesideIcon : PlasmaComponents.AbstractButton.IconOnly
                    PlasmaComponents.ToolTip.text: i18n("Open AI Chat in NEXUS")
                    PlasmaComponents.ToolTip.visible: hovered && display === PlasmaComponents.AbstractButton.IconOnly
                    onClicked: {
                        nexus.nexus("--section chat");
                        if (!root.onDesktop) {
                            root.expanded = false;
                        }
                    }
                }
            }
        }

        contentItem: ColumnLayout {
            spacing: Kirigami.Units.smallSpacing

            PlasmaComponents.ScrollView {
                Layout.fillWidth: true
                Layout.fillHeight: true

                PlasmaComponents.TextArea {
                    id: question
                    placeholderText: i18n("Ask anything…")
                    wrapMode: TextEdit.Wrap
                    focus: true
                    Keys.onPressed: (event) => {
                        // Enter sends; Shift+Enter adds a new line.
                        if ((event.key === Qt.Key_Return || event.key === Qt.Key_Enter)
                                && !(event.modifiers & Qt.ShiftModifier)) {
                            if (root.ask(question.text)) {
                                question.clear();
                            }
                            event.accepted = true;
                        }
                    }
                }
            }

            RowLayout {
                Layout.fillWidth: true
                PlasmaComponents.Label {
                    Layout.fillWidth: true
                    text: nexus.error || i18n("Enter to ask, Shift+Enter for a new line")
                    color: nexus.error ? Kirigami.Theme.negativeTextColor : Kirigami.Theme.disabledTextColor
                    font: Kirigami.Theme.smallFont
                    elide: Text.ElideRight
                }
                PlasmaComponents.Button {
                    icon.name: "document-send"
                    text: i18n("Ask")
                    enabled: question.text.trim().length > 0
                    onClicked: {
                        if (root.ask(question.text)) {
                            question.clear();
                        }
                    }
                }
            }
        }

        Connections {
            target: root
            function onExpandedChanged() {
                if (root.expanded) {
                    question.forceActiveFocus();
                }
            }
        }
    }
}
