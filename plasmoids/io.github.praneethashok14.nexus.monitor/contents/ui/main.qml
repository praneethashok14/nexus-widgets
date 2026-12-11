/*
 * System Monitor widget: CPU, memory, swap, disk, temperature and network at a
 * glance, read from Plasma's system sensors. "Open in NEXUS" shows the full
 * NEXUS System Monitor.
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
import org.kde.ksysguard.sensors as Sensors

PlasmoidItem {
    id: root

    readonly property bool onDesktop: Plasmoid.formFactor === PlasmaCore.Types.Planar
        || Plasmoid.formFactor === PlasmaCore.Types.MediaCenter
    readonly property bool vertical: Plasmoid.formFactor === PlasmaCore.Types.Vertical
    readonly property int rate: 1500

    function percent(sensor) {
        const v = Number(sensor.value);
        return isFinite(v) ? Math.max(0, Math.min(100, v)) : 0;
    }

    function openMonitor() {
        nexus.nexus("--section monitor");
        if (!onDesktop) {
            expanded = false;
        }
    }

    Plasmoid.icon: "utilities-system-monitor"
    toolTipMainText: i18n("System Monitor")
    toolTipSubText: i18n("CPU %1%  ·  Memory %2%", Math.round(percent(cpu)), Math.round(percent(memory)))
    switchWidth: Kirigami.Units.gridUnit * 10
    switchHeight: Kirigami.Units.gridUnit * 8

    Nexus { id: nexus }

    Sensors.Sensor { id: cpu; sensorId: "cpu/all/usage"; updateRateLimit: root.rate }
    Sensors.Sensor { id: memory; sensorId: "memory/physical/usedPercent"; updateRateLimit: root.rate }
    Sensors.Sensor { id: memoryUsed; sensorId: "memory/physical/used"; updateRateLimit: root.rate }
    Sensors.Sensor { id: memoryTotal; sensorId: "memory/physical/total"; updateRateLimit: 60000 }
    Sensors.Sensor { id: swap; sensorId: "memory/swap/usedPercent"; updateRateLimit: root.rate }
    Sensors.Sensor { id: swapTotal; sensorId: "memory/swap/total"; updateRateLimit: 60000 }
    Sensors.Sensor { id: disk; sensorId: "disk/all/usedPercent"; updateRateLimit: 10000 }
    Sensors.Sensor { id: temperature; sensorId: "cpu/all/averageTemperature"; updateRateLimit: root.rate }
    Sensors.Sensor { id: download; sensorId: "network/all/download"; updateRateLimit: root.rate }
    Sensors.Sensor { id: upload; sensorId: "network/all/upload"; updateRateLimit: root.rate }

    component Bar: Rectangle {
        property real value: 0 // 0..100
        implicitHeight: Math.max(3, Kirigami.Units.smallSpacing)
        radius: height / 2
        color: Qt.rgba(Kirigami.Theme.textColor.r, Kirigami.Theme.textColor.g, Kirigami.Theme.textColor.b, 0.15)
        Rectangle {
            width: parent.width * parent.value / 100
            height: parent.height
            radius: parent.radius
            color: parent.value >= 90 ? Kirigami.Theme.negativeTextColor
                : parent.value >= 75 ? Kirigami.Theme.neutralTextColor
                : Kirigami.Theme.highlightColor
            Behavior on width { NumberAnimation { duration: Kirigami.Units.longDuration } }
        }
    }

    // A small labelled meter for the panel.
    component Meter: ColumnLayout {
        id: meter
        property string name
        property var sensor
        spacing: 2
        Layout.preferredWidth: root.vertical ? -1 : Kirigami.Units.gridUnit * 3
        Layout.fillWidth: root.vertical
        PlasmaComponents.Label {
            Layout.alignment: Qt.AlignHCenter
            text: meter.name + " " + Math.round(root.percent(meter.sensor)) + "%"
            font.pixelSize: Kirigami.Theme.smallFont.pixelSize
            font.features: { "tnum": 1 }
        }
        Bar {
            Layout.fillWidth: true
            value: root.percent(meter.sensor)
        }
    }

    // One line of the details view: name, extra detail, percentage and a bar.
    component StatRow: ColumnLayout {
        id: row
        property string name
        property var sensor
        property string detail
        Layout.fillWidth: true
        spacing: Kirigami.Units.smallSpacing
        RowLayout {
            Layout.fillWidth: true
            PlasmaComponents.Label {
                text: row.name
                font.bold: true
            }
            PlasmaComponents.Label {
                Layout.fillWidth: true
                text: row.detail
                color: Kirigami.Theme.disabledTextColor
                elide: Text.ElideRight
            }
            PlasmaComponents.Label {
                text: Math.round(root.percent(row.sensor)) + "%"
                font.features: { "tnum": 1 }
            }
        }
        Bar {
            Layout.fillWidth: true
            implicitHeight: Kirigami.Units.smallSpacing * 1.5
            value: root.percent(row.sensor)
        }
    }

    // Panel: two small meters (CPU and memory). Click for the details.
    compactRepresentation: MouseArea {
        id: compact

        Layout.minimumWidth: root.vertical ? -1 : meters.implicitWidth
        Layout.preferredWidth: Layout.minimumWidth
        Layout.minimumHeight: root.vertical ? meters.implicitHeight : -1
        Layout.preferredHeight: Layout.minimumHeight

        hoverEnabled: true
        onClicked: root.expanded = !root.expanded

        GridLayout {
            id: meters
            anchors.centerIn: parent
            width: root.vertical ? parent.width - Kirigami.Units.smallSpacing * 2 : implicitWidth
            columns: root.vertical ? 1 : 2
            rowSpacing: Kirigami.Units.smallSpacing
            columnSpacing: Kirigami.Units.smallSpacing * 2

            Meter { name: i18nc("short for processor", "CPU"); sensor: cpu }
            Meter { name: i18nc("short for memory", "RAM"); sensor: memory }
        }
    }

    fullRepresentation: PlasmaExtras.Representation {
        id: full

        Layout.minimumWidth: Kirigami.Units.gridUnit * 13
        Layout.minimumHeight: Kirigami.Units.gridUnit * 10
        Layout.preferredWidth: Kirigami.Units.gridUnit * 18
        Layout.preferredHeight: Kirigami.Units.gridUnit * 14

        collapseMarginsHint: false

        header: PlasmaExtras.PlasmoidHeading {
            RowLayout {
                anchors.fill: parent
                Kirigami.Icon {
                    source: "utilities-system-monitor"
                    Layout.preferredWidth: Kirigami.Units.iconSizes.smallMedium
                    Layout.preferredHeight: Kirigami.Units.iconSizes.smallMedium
                }
                PlasmaExtras.Heading {
                    Layout.fillWidth: true
                    level: 3
                    text: i18n("System")
                    elide: Text.ElideRight
                }
                PlasmaComponents.ToolButton {
                    icon.name: "nexus"
                    text: i18n("Open in NEXUS")
                    display: full.width > Kirigami.Units.gridUnit * 15 ? PlasmaComponents.AbstractButton.TextBesideIcon : PlasmaComponents.AbstractButton.IconOnly
                    PlasmaComponents.ToolTip.text: i18n("Open the NEXUS System Monitor")
                    PlasmaComponents.ToolTip.visible: hovered && display === PlasmaComponents.AbstractButton.IconOnly
                    onClicked: root.openMonitor()
                }
            }
        }

        contentItem: ColumnLayout {
            spacing: Kirigami.Units.largeSpacing

            StatRow { name: i18n("CPU"); sensor: cpu; detail: Number(temperature.value) > 0 ? temperature.formattedValue : "" }
            StatRow { name: i18n("Memory"); sensor: memory; detail: memoryTotal.value > 0 ? memoryUsed.formattedValue + " / " + memoryTotal.formattedValue : "" }
            StatRow { name: i18n("Swap"); sensor: swap; visible: Number(swapTotal.value) > 0 }
            StatRow { name: i18n("Disk"); sensor: disk }

            RowLayout {
                Layout.fillWidth: true
                PlasmaComponents.Label {
                    text: i18n("Network")
                    font.bold: true
                }
                Item { Layout.fillWidth: true }
                PlasmaComponents.Label {
                    text: "↓ " + (download.formattedValue || "–") + "   ↑ " + (upload.formattedValue || "–")
                    font.features: { "tnum": 1 }
                }
            }

            PlasmaComponents.Label {
                Layout.fillWidth: true
                visible: nexus.error.length > 0
                text: nexus.error
                color: Kirigami.Theme.negativeTextColor
                wrapMode: Text.Wrap
            }

            Item { Layout.fillHeight: true }
        }
    }
}
