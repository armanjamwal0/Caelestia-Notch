pragma ComponentBehavior: Bound
import QtQuick
import Quickshell
import Quickshell.Io
import qs.components
import qs.services

Item {
    id: root
    implicitHeight: Shelf.count > grid.columns ? 244 : 142
    readonly property string copier: Quickshell.env("CN_WLCOPY") || ""
    property string feedback: ""
    Process {
        id: copy
        onExited: code => {
            root.feedback = code === 0 ? qsTr("File reference copied") : qsTr("Could not copy file reference");
            reset.restart();
        }
    }
    Timer {
        id: reset
        interval: 2000
        onTriggered: root.feedback = ""
    }
    Text {
        id: hint
        width: parent.width
        elide: Text.ElideRight
        text: root.feedback || (Shelf.count === 0 ? qsTr("Drop files here to keep them on the shelf") : root.copier ? qsTr("Click to copy · Drag to an app · Right-click to remove") : qsTr("Drag to an app · Right-click to remove"))
        color: Colours.palette.onSurfaceVariant
        font: Tokens.font.label.small
    }
    GridView {
        id: grid
        anchors.top: hint.bottom
        anchors.topMargin: 8
        anchors.bottom: parent.bottom
        width: parent.width
        readonly property int columns: Math.max(1, Math.floor(width / 98))
        cellWidth: width / columns
        cellHeight: 102
        model: Shelf.items
        clip: true
        boundsBehavior: Flickable.StopAtBounds
        delegate: Item {
            required property var modelData
            width: grid.cellWidth
            height: grid.cellHeight
            ShelfTile {
                anchors.centerIn: parent
                item: parent.modelData
                showName: true
                size: 60
                width: parent.width - 8
                onCopyRequested: {
                    if (!root.copier || copy.running)
                        return;
                    copy.command = [root.copier, "--type", "text/uri-list", Shelf.uriList([item.path])];
                    copy.running = true;
                }
            }
        }
    }
    Rectangle {
        anchors.fill: grid
        visible: !Shelf.count || dropZone.containsDrag
        radius: 18
        color: Qt.alpha(Colours.palette.primary, dropZone.containsDrag ? 0.24 : 0.06)
        border.color: Qt.alpha(Colours.palette.primary, dropZone.containsDrag ? 1 : 0.35)
        Column {
            anchors.centerIn: parent
            spacing: 8
            MaterialIcon {
                anchors.horizontalCenter: parent.horizontalCenter
                text: dropZone.containsDrag ? "download" : "folder_open"
                fontStyle: Tokens.icon(32)
                color: Colours.palette.primary
            }
            Text {
                text: dropZone.containsDrag ? qsTr("Release to add files") : qsTr("File tray")
                color: Colours.palette.onSurface
                font: Tokens.font.label.medium
            }
        }
    }
    DropArea {
        id: dropZone
        anchors.fill: parent
        enabled: !Shelf.draggingOut
        keys: ["text/uri-list"]
        onDropped: drop => {
            if (drop.hasUrls) {
                Shelf.add(drop.urls);
                drop.accept(Qt.CopyAction);
            }
        }
    }
}
