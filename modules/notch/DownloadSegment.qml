pragma ComponentBehavior: Bound

import QtQuick
import NotchCore
import QtQuick.Layouts
import qs.components
import qs.services

Item {
    id: root

    // Fixed space keeps the notch still when the rate or filename changes.
    readonly property int detailWidth: 296
    property bool detailed: false
    property var item: Transfers.primary
    readonly property bool steam: root.item.kind === "steam"
    readonly property real progress: root.item.progress ?? -1
    readonly property bool known: root.progress >= 0
    readonly property int others: Math.max(0, Transfers.count - 1)
    readonly property string name: root.item.name || (root.steam ? qsTr("Steam download") : qsTr("Download"))
    readonly property real received: root.item.done ?? 0
    readonly property real remaining: Math.max(0, (root.item.total ?? 0) - root.received)
    readonly property string rate: root.item.speed > 0 ? qsTr("%1/s").arg(Strings.bytes(root.item.speed)) : ""
    readonly property string status: root.item.kind === "update"
        ? [root.item.phase, root.known ? Math.floor(root.progress * 100) + "%" : "",
            root.item.packageCount ? qsTr("%1/%2 packages").arg(root.item.packages).arg(root.item.packageCount) : ""].filter(Boolean).join(" · ")
        : root.known
        ? qsTr("%1% · %2 done · %3 left").arg(Math.floor(root.progress * 100)).arg(Strings.bytes(root.received)).arg(Strings.bytes(root.remaining))
        : qsTr("%1 downloaded").arg(Strings.bytes(root.received))
    signal dismissed
    signal requested

    IconButton {
        id: dismiss
        visible: !root.detailed
        anchors.left: parent.left
        anchors.leftMargin: Tokens.spacing.small
        anchors.verticalCenter: parent.verticalCenter
        icon: "close"
        type: IconButton.Text
        padding: Tokens.padding.extraSmall / 2
        font: Tokens.font.icon.small
        onClicked: root.dismissed()
    }

    Column {
        anchors.left: root.detailed ? parent.left : dismiss.right
        anchors.leftMargin: Tokens.spacing.extraSmall
        anchors.right: parent.right
        anchors.rightMargin: Tokens.spacing.small
        anchors.verticalCenter: parent.verticalCenter
        spacing: 1
        HoverHandler {
            enabled: !root.detailed
            cursorShape: Qt.PointingHandCursor
        }
        TapHandler {
            enabled: !root.detailed
            onTapped: root.requested()
        }

        RowLayout {
            width: parent.width
            spacing: Tokens.spacing.extraSmall
            Text {
                objectName: "downloadFilename"
                Layout.fillWidth: true
                Layout.minimumWidth: 0
                textFormat: Text.PlainText
                text: root.name
                color: Colours.palette.onSurface
                font: Tokens.face(root.detailed ? 12 : 10, Font.DemiBold)
                maximumLineCount: 1
                elide: Text.ElideMiddle
            }
            Text {
                visible: !root.detailed && root.others > 0
                text: "+" + root.others
                color: Colours.palette.primary
                font: Tokens.face(root.detailed ? 11 : 9)
            }
            Text {
                visible: root.rate !== ""
                text: root.rate
                color: Colours.palette.onSurfaceVariant
                font: Tokens.face(root.detailed ? 11 : 9)
            }
        }

        Rectangle {
            id: track
            width: parent.width
            height: root.detailed ? 6 : 4
            radius: height / 2
            color: Qt.alpha(Colours.palette.outlineVariant, 0.65)

            // Pulse the whole track for activity without inventing a fraction.
            Rectangle {
                anchors.fill: parent
                radius: parent.radius
                visible: !root.known
                color: Colours.palette.primary
                opacity: 0.48
                SequentialAnimation on opacity {
                    running: track.visible && !root.known && PowerSaving.animations
                    loops: Animation.Infinite
                    NumberAnimation { from: 0.32; to: 0.85; duration: 800; easing.type: Easing.InOutSine }
                    NumberAnimation { from: 0.85; to: 0.32; duration: 800; easing.type: Easing.InOutSine }
                }
            }
            Rectangle {
                objectName: "downloadFill"
                width: root.known ? track.width * Math.min(1, root.progress) : 0
                Behavior on width {
                    enabled: root.known && PowerSaving.animations
                    NumberAnimation { duration: 240; easing.type: Easing.OutCubic }
                }
                height: track.height
                radius: track.radius
                color: Colours.palette.primary
            }
        }

        Text {
            width: parent.width
            textFormat: Text.PlainText
            text: root.status
            color: Colours.palette.onSurfaceVariant
            font: Tokens.face(root.detailed ? 11 : 9)
            fontSizeMode: Text.HorizontalFit
            minimumPixelSize: 10
        }
    }
}
