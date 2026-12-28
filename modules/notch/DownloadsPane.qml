pragma ComponentBehavior: Bound
import QtQuick
import NotchCore
import qs.services

ListView {
    id: list
    implicitHeight: Math.max(112, Math.min(304, count * 76))
    clip: true
    spacing: 8
    boundsBehavior: Flickable.StopAtBounds
    // Keep delegates and scroll position while the byte counters change.
    model: Transfers.count
    delegate: Rectangle {
        required property int index
        width: list.width
        height: 68
        radius: 16
        color: Qt.alpha(Colours.palette.surfaceContainerHighest, 0.62)
        DownloadSegment {
            anchors.fill: parent
            anchors.margins: 8
            item: Transfers.active[parent.index] ?? ({})
            detailed: true
        }
    }
    Text {
        visible: !list.count
        anchors.centerIn: parent
        text: Config.notch.showDownloads ? qsTr("No active downloads") : qsTr("Download tracking is disabled")
        font: Tokens.font.label.medium
        color: Colours.palette.onSurfaceVariant
    }
}
