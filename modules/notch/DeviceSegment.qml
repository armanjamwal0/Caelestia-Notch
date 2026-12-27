pragma ComponentBehavior: Bound
import QtQuick
import QtQuick.Layouts
import qs.components
import qs.services

RowLayout {
    spacing: Tokens.spacing.small
    Item {
        implicitWidth: 32
        implicitHeight: 32
        CircularProgress {
            anchors.fill: parent
            visible: DeviceEvents.battery
            value: Math.max(0, DeviceEvents.level)
            strokeWidth: 3
            spacing: 1
            hasEndIndicator: false
        }
        MaterialIcon {
            anchors.centerIn: parent
            text: DeviceEvents.icon
            fontStyle: Tokens.icon(DeviceEvents.battery ? 18 : 24)
            color: Colours.palette.primary
        }
    }
    ColumnLayout {
        spacing: 0
        Text {
            Layout.maximumWidth: 164
            textFormat: Text.PlainText
            elide: Text.ElideRight
            text: DeviceEvents.battery ? Math.round(DeviceEvents.level * 100) + "%" : DeviceEvents.label
            font: Tokens.font.label.large
            color: Colours.palette.onSurface
        }
        Text {
            text: DeviceEvents.battery ? DeviceEvents.label : qsTr("Connected")
            font: Tokens.font.label.small
            color: Colours.palette.onSurfaceVariant
        }
    }
}
