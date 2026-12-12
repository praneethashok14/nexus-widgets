/*
 * Ask AI widget: type a question and NEXUS answers it in a new AI Chat
 * (`nexus --ask "question" [--provider ID] [--model NAME]`). The provider and model
 * pickers list what `nexus --models` reports; empty means NEXUS's defaults.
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

    // From `nexus --models`: { default_provider, providers: [{ id, name, model, models, error }] }
    property var overview: null
    property bool loadingModels: false
    property string modelsError: ""

    readonly property string provider: Plasmoid.configuration.provider
    readonly property string model: Plasmoid.configuration.model
    // The provider the question goes to: the chosen one, else NEXUS's default.
    readonly property var effectiveProvider: {
        if (!overview) {
            return null;
        }
        const id = provider || overview.default_provider;
        return overview.providers.find(p => p.id === id) || null;
    }

    function loadModels() {
        loadingModels = true;
        nexus.run("command -v nexus >/dev/null 2>&1 || exit 127; timeout 25 nexus --models", (code, out) => {
            loadingModels = false;
            if (code === 127) {
                modelsError = i18n("NEXUS isn't installed. Install the nexus-hub package.");
                return;
            }
            try {
                overview = JSON.parse(out);
                modelsError = "";
            } catch (e) {
                // NEXUS older than 1.0.0 doesn't know --models: asking still works with the defaults.
                overview = null;
                modelsError = i18n("Update NEXUS (nexus-hub 1.0.0 or newer) to pick a model here.");
            }
        });
    }

    function choose(providerId, modelName) {
        Plasmoid.configuration.provider = providerId;
        Plasmoid.configuration.model = modelName;
    }

    function ask(text) {
        const question = text.trim();
        if (!question) {
            return false;
        }
        let args = "--ask " + nexus.quote(question);
        if (provider) {
            args += " --provider " + nexus.quote(provider);
        }
        if (model) {
            args += " --model " + nexus.quote(model);
        }
        nexus.nexus(args);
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

    Component.onCompleted: loadModels()

    fullRepresentation: PlasmaExtras.Representation {
        id: full

        Layout.minimumWidth: Kirigami.Units.gridUnit * 14
        Layout.minimumHeight: Kirigami.Units.gridUnit * 10
        Layout.preferredWidth: Kirigami.Units.gridUnit * 22
        Layout.preferredHeight: Kirigami.Units.gridUnit * 13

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

            RowLayout {
                Layout.fillWidth: true
                spacing: Kirigami.Units.smallSpacing

                PlasmaComponents.ComboBox {
                    id: providerBox
                    Layout.fillWidth: true
                    Layout.preferredWidth: 1
                    textRole: "text"
                    valueRole: "value"
                    enabled: root.overview !== null
                    model: {
                        const items = [];
                        const o = root.overview;
                        const def = o ? o.providers.find(p => p.id === o.default_provider) : null;
                        items.push({ text: def ? i18n("Default (%1)", def.name) : i18n("Default provider"), value: "" });
                        if (o) {
                            for (const p of o.providers) {
                                items.push({ text: p.name, value: p.id });
                            }
                        }
                        if (root.provider && !items.some(i => i.value === root.provider)) {
                            items.push({ text: i18n("%1 (turned off)", root.provider), value: root.provider });
                        }
                        return items;
                    }
                    currentIndex: Math.max(0, indexOfValue(root.provider))
                    onActivated: root.choose(currentValue, "")
                    PlasmaComponents.ToolTip.text: i18n("AI provider")
                    PlasmaComponents.ToolTip.visible: hovered
                }

                PlasmaComponents.ComboBox {
                    id: modelBox
                    Layout.fillWidth: true
                    Layout.preferredWidth: 1
                    editable: true
                    textRole: "text"
                    valueRole: "value"
                    model: {
                        const p = root.effectiveProvider;
                        const items = [{ text: p && p.model ? i18n("Default (%1)", p.model) : i18n("Default model"), value: "" }];
                        if (p) {
                            for (const m of p.models) {
                                items.push({ text: m, value: m });
                            }
                        }
                        if (root.model && !items.some(i => i.value === root.model)) {
                            items.push({ text: root.model, value: root.model });
                        }
                        return items;
                    }
                    currentIndex: Math.max(0, indexOfValue(root.model))
                    onActivated: root.choose(root.provider, currentValue)
                    // A typed model name (one the list doesn't have) counts once you press Enter.
                    onAccepted: {
                        const typed = editText.trim();
                        const i = find(typed);
                        root.choose(root.provider, i > 0 ? valueAt(i) : (i === 0 ? "" : typed));
                    }
                    PlasmaComponents.ToolTip.text: root.effectiveProvider && root.effectiveProvider.error
                        ? root.effectiveProvider.error : i18n("Model (pick one or type a name and press Enter)")
                    PlasmaComponents.ToolTip.visible: hovered
                }

                PlasmaComponents.ToolButton {
                    icon.name: "view-refresh"
                    enabled: !root.loadingModels
                    display: PlasmaComponents.AbstractButton.IconOnly
                    text: i18n("Reload models")
                    PlasmaComponents.ToolTip.text: text
                    PlasmaComponents.ToolTip.visible: hovered
                    onClicked: root.loadModels()
                }
            }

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
                    text: nexus.error || root.modelsError || (root.loadingModels && !root.overview ? i18n("Loading models…") : i18n("Enter to ask, Shift+Enter for a new line"))
                    color: (nexus.error || root.modelsError) ? Kirigami.Theme.negativeTextColor : Kirigami.Theme.disabledTextColor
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
                    if (!root.overview && !root.loadingModels) {
                        root.loadModels();
                    }
                    question.forceActiveFocus();
                }
            }
        }
    }
}
