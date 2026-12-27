pragma ComponentBehavior: Bound
import QtQuick
import QtQuick.Layouts
import Quickshell.Services.UPower
import qs.components
import qs.services

RowLayout {
    id: root
    required property int mode
    signal chosen(int mode)
    spacing: 4

    Repeater {
        model: [
            {
                mode: 2,
                icon: "music_note",
                title: qsTr("Music")
            },
            {
                mode: 0,
                icon: "timer",
                title: qsTr("Timer")
            },
            {
                mode: 3,
                icon: "folder_open",
                title: qsTr("Files")
            },
            {
                mode: 4,
                icon: "headphones",
                title: qsTr("Devices")
            }
        ]
        Rectangle {
            id: tab
            required property var modelData
            readonly property bool selected: modelData.mode === (root.mode === 1 ? 0 : root.mode)
            objectName: "tab" + modelData.mode
            implicitHeight: 36
            implicitWidth: title.visible ? title.implicitWidth + 48 : 36
            radius: 18
            color: selected ? Colours.palette.primaryContainer : "transparent"
            MaterialIcon {
                anchors.verticalCenter: parent.verticalCenter
                x: tab.titleVisible ? 10 : 8
                width: 20
                clip: true
                text: tab.modelData.icon
                fontStyle: Tokens.icon(20)
                color: tab.selected ? Colours.palette.onPrimaryContainer : Colours.palette.onSurfaceVariant
            }
            readonly property bool titleVisible: selected && root.width >= 300
            Text {
                id: title
                visible: tab.titleVisible
                x: 34
                anchors.verticalCenter: parent.verticalCenter
                text: tab.modelData.title
                font: Tokens.font.label.medium
                color: Colours.palette.onPrimaryContainer
            }
            StateLayer {
                color: Colours.palette.primary
                onClicked: root.chosen(tab.modelData.mode)
            }
        }
    }
    Item {
        Layout.fillWidth: true
    }
    RowLayout {
        id: battery
        visible: root.width > 430 && root.mode !== 4 && Config.notch.showBattery && !!UPower.displayDevice?.isLaptopBattery
        readonly property real level: Math.max(0, Math.min(1, UPower.displayDevice?.percentage ?? 0))
        readonly property bool charging: UPower.displayDevice?.state === UPowerDeviceState.Charging
        spacing: 8
        Rectangle {
            implicitWidth: 27
            implicitHeight: 15
            radius: 4
            color: "transparent"
            border.color: Colours.palette.onSurfaceVariant
            Rectangle {
                anchors.left: parent.right
                anchors.leftMargin: 1
                anchors.verticalCenter: parent.verticalCenter
                width: 2
                height: 6
                radius: 1
                color: Colours.palette.onSurfaceVariant
            }
            Rectangle {
                x: 2
                y: 2
                width: (parent.width - 4) * battery.level
                height: parent.height - 4
                radius: 2
                color: battery.charging ? "#78dc98" : battery.level < 0.2 ? Colours.palette.error : Colours.palette.primary
            }
            MaterialIcon {
                visible: battery.charging
                anchors.centerIn: parent
                text: "bolt"
                fill: 1
                fontStyle: Tokens.icon(14)
                color: battery.level >= 0.5 ? "#13261a" : Colours.palette.onSurface
            }
        }
        Text {
            text: Math.round(battery.level * 100) + "%"
            font: Tokens.font.label.small
            color: Colours.palette.onSurfaceVariant
        }
    }
}
