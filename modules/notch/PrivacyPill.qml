pragma ComponentBehavior: Bound

import QtQuick
import NotchCore
import QtQuick.Layouts
import qs.components
import qs.services

// NOTE(fork): what the notch shows for a moment when an app starts or stops using the microphone
// or the camera, laid out like the lock key pill (see LockPill.qml). Who is using what comes from
// services/Privacy.qml.
RowLayout {
    id: root

    readonly property bool camera: NotchIsland.privacyKind === "camera"
    readonly property bool on: NotchIsland.privacyOn
    readonly property string app: NotchIsland.privacyApp

    spacing: Tokens.spacing.medium

    Rectangle {
        Layout.alignment: Qt.AlignVCenter

        implicitWidth: implicitHeight
        implicitHeight: icon.implicitHeight + Tokens.padding.small * 2
        radius: Tokens.rounding.full
        color: root.on ? Colours.palette.primaryContainer : Colours.palette.surfaceContainerHighest

        MaterialIcon {
            id: icon

            anchors.centerIn: parent

            text: root.camera ? (root.on ? "videocam" : "videocam_off") : (root.on ? "mic" : "mic_off")
            color: root.on ? Colours.palette.onPrimaryContainer : Colours.palette.onSurfaceVariant
            fontStyle: Tokens.font.icon.small
        }
    }

    ColumnLayout {
        Layout.alignment: Qt.AlignVCenter

        spacing: 0

        Text {
            textFormat: Text.PlainText
            text: root.camera ? qsTr("Camera") : qsTr("Microphone")
            color: Colours.palette.onSurface
            font: Tokens.font.label.large
        }

        Text {
            textFormat: Text.PlainText
            text: {
                if (root.on)
                    return root.app ? qsTr("In use by %1").arg(root.app) : qsTr("In use", "camera or microphone state");
                return root.app ? qsTr("%1 stopped using it").arg(root.app) : qsTr("No longer in use", "camera or microphone state");
            }
            color: root.on ? Colours.palette.primary : Colours.palette.onSurfaceVariant
            font: Tokens.font.label.small
        }
    }
}
