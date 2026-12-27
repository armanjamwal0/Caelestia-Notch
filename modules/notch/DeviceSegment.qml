pragma ComponentBehavior: Bound
import QtQuick
import QtQuick.Layouts
import Quickshell.Services.UPower
import qs.components
import qs.services

RowLayout {
    spacing: Tokens.spacing.small
    Item {
        implicitWidth: 36
        implicitHeight: 36
        CircularProgress {
            anchors.fill: parent
            visible: DeviceEvents.battery
            value: Math.max(0, DeviceEvents.level)
            strokeWidth: 3
            spacing: 1
            hasEndIndicator: false
            fgColour: DeviceEvents.icon === "bolt" ? Colours.palette.tertiary : Colours.palette.primary
        }
        MaterialIcon {
            anchors.centerIn: parent
            text: DeviceEvents.icon
            fontStyle: Tokens.icon(DeviceEvents.battery ? 18 : 24)
            color: DeviceEvents.icon === "bolt" ? Colours.palette.tertiary : Colours.palette.primary
        }
    }
    ColumnLayout {
        spacing: 0
        Text {
            Layout.maximumWidth: 164
            textFormat: Text.PlainText
            elide: Text.ElideRight
            text: DeviceEvents.battery && DeviceEvents.icon === "bolt" && UPower.displayDevice?.state === UPowerDeviceState.Charging ? qsTr("Charging") : DeviceEvents.label
            font: Tokens.font.label.medium
            color: Colours.palette.onSurface
        }
        Text {
            text: DeviceEvents.battery ? (DeviceEvents.icon === "bolt" ? qsTr("Charger connected") : qsTr("On battery")) : qsTr("Connected")
            font: Tokens.font.label.small
            color: Colours.palette.onSurfaceVariant
        }
    }
    Text {
        visible: DeviceEvents.battery
        text: Math.round(DeviceEvents.level * 100) + "%"
        color: Colours.palette.onSurface
        font: Tokens.face(17, Font.DemiBold)
    }
}
