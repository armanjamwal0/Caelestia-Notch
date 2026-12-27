pragma ComponentBehavior: Bound
import QtQuick
import QtQuick.Layouts
import Quickshell.Bluetooth
import Quickshell.Services.UPower
import qs.components
import qs.services

ListView {
    id: root
    property var laptop: UPower.displayDevice
    property var devices: Bluetooth.devices.values.filter(d => d.connected)
    readonly property bool hasBattery: !!laptop?.ready && laptop.isLaptopBattery
    model: (hasBattery ? [laptop] : []).concat(devices)
    implicitHeight: Math.min(232, Math.max(112, count * 60))
    clip: true
    spacing: 6
    boundsBehavior: Flickable.StopAtBounds
    Text {
        anchors.horizontalCenter: parent.horizontalCenter
        y: root.hasBattery ? 74 : 42
        visible: root.devices.length === 0
        text: qsTr("No Bluetooth devices connected")
        color: Colours.palette.onSurfaceVariant
        font: Tokens.font.label.medium
    }
    delegate: Rectangle {
        id: row
        required property var modelData
        readonly property bool local: modelData === root.laptop
        readonly property real level: local ? modelData.percentage : modelData.batteryAvailable ? modelData.battery : -1
        readonly property string kind: modelData.icon ?? ""
        width: root.width
        height: 54
        radius: 16
        color: Qt.alpha(Colours.palette.surfaceContainerHighest, 0.62)
        RowLayout {
            anchors.fill: parent
            anchors.leftMargin: 14
            anchors.rightMargin: 14
            spacing: 12
            MaterialIcon {
                Layout.preferredWidth: 24
                fontStyle: Tokens.icon(22)
                color: Colours.palette.primary
                text: row.local ? "laptop" : row.kind.includes("mouse") ? "mouse" : row.kind.includes("keyboard") ? "keyboard" : row.kind.includes("audio") ? "headphones" : row.kind.includes("phone") ? "smartphone" : "bluetooth"
            }
            ColumnLayout {
                Layout.fillWidth: true
                spacing: 0
                Text {
                    Layout.fillWidth: true
                    textFormat: Text.PlainText
                    elide: Text.ElideRight
                    text: row.local ? qsTr("This computer") : row.modelData.name || row.modelData.deviceName || qsTr("Bluetooth device")
                    color: Colours.palette.onSurface
                    font: Tokens.font.label.medium
                }
                Text {
                    text: row.local ? (UPower.onBattery ? qsTr("On battery") : qsTr("Plugged in")) : qsTr("Connected")
                    color: Colours.palette.onSurfaceVariant
                    font: Tokens.font.label.small
                }
            }
            Rectangle {
                visible: row.level >= 0
                implicitWidth: 36
                implicitHeight: 16
                radius: 5
                color: "transparent"
                border.color: Colours.palette.outline
                Rectangle {
                    x: 3
                    y: 3
                    height: parent.height - 6
                    width: (parent.width - 6) * Math.min(1, Math.max(0, row.level))
                    radius: 2
                    color: row.level < 0.2 ? Colours.palette.error : Colours.palette.primary
                }
            }
            Text {
                visible: row.level >= 0
                text: Math.round(row.level * 100) + "%"
                color: Colours.palette.onSurface
                font: Tokens.font.label.medium
            }
        }
    }
}
