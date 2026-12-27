pragma ComponentBehavior: Bound

import QtQuick
import NotchCore
import qs.components
import qs.services

// NOTE(fork): one file on the drop shelf (services/Shelf.qml): its thumbnail or icon, dragged out
// to hand the file to whatever it is dropped on. Hovering it uncovers a cross to take it off the
// shelf. Shared by the notch's shelf bubble and the desktop shelf card.
Item {
    id: root

    required property var item
    // The name under the tile, where there is room for one
    signal copyRequested
    property bool showName
    property real size: 40

    readonly property bool hovered: hover.hovered

    implicitWidth: root.size
    implicitHeight: root.size + (root.showName ? nameText.implicitHeight + Tokens.spacing.extraSmall : 0)

    // A real drag out of the shell, as a file manager's would be: it carries the file's uri, and
    // only ever offers a copy, so nothing that takes it can move the file out from under the shelf
    Drag.active: drag.active
    Drag.dragType: Drag.Automatic
    Drag.supportedActions: Qt.CopyAction
    Drag.proposedAction: Qt.CopyAction
    Drag.mimeData: ({
            "text/uri-list": Shelf.uriList([root.item.path]),
            "text/plain": root.item.path
        })
    Drag.imageSource: root.item.isImage ? Shelf.uriFor(root.item.path) : ""
    Drag.onDragStarted: Shelf.draggingOut = true
    Drag.onDragFinished: Shelf.draggingOut = false

    HoverHandler {
        id: hover

        cursorShape: drag.active ? Qt.ClosedHandCursor : Qt.OpenHandCursor
    }

    TapHandler {
        acceptedButtons: Qt.RightButton
        onTapped: Shelf.remove(root.item.path)
    }

    DragHandler {
        id: drag

        target: null
    }

    Rectangle {
        id: plate

        width: root.size
        height: root.size
        anchors.horizontalCenter: parent.horizontalCenter
        radius: Tokens.rounding.small
        color: root.hovered ? Colours.palette.surfaceContainerHighest : "transparent"
        clip: true

        TapHandler {
            enabled: root.showName
            acceptedButtons: Qt.LeftButton
            onTapped: root.copyRequested()
        }

        // A picture is shown as itself; anything else, or a picture that would not load, as a glyph
        Image {
            id: thumb

            anchors.fill: parent

            visible: root.item.isImage && status !== Image.Error
            asynchronous: true
            fillMode: Image.PreserveAspectCrop
            sourceSize.width: root.size * 2
            sourceSize.height: root.size * 2
            source: root.item.isImage ? Shelf.uriFor(root.item.path) : ""
            opacity: drag.active ? 0.4 : 1
        }

        MaterialIcon {
            anchors.centerIn: parent

            visible: !thumb.visible
            text: Shelf.glyphFor(root.item)
            color: Colours.palette.primary
            fill: 1
            opacity: drag.active ? 0.4 : 1
            fontStyle: Tokens.icon(Math.max(14, root.size / 2))
        }
    }

    Rectangle {
        anchors.top: plate.top
        anchors.right: plate.right
        anchors.margins: -2

        visible: root.hovered && !drag.active
        implicitWidth: 16
        implicitHeight: 16
        radius: Tokens.rounding.full
        color: Colours.palette.errorContainer

        MaterialIcon {
            anchors.centerIn: parent
            text: "close"
            color: Colours.palette.onErrorContainer
            fontStyle: Tokens.icon(12)
        }

        TapHandler {
            onTapped: Shelf.remove(root.item.path)
        }
    }

    Text {
        id: nameText
        textFormat: Text.PlainText

        anchors.top: plate.bottom
        anchors.topMargin: Tokens.spacing.extraSmall
        anchors.horizontalCenter: parent.horizontalCenter

        visible: root.showName
        width: Math.max(root.size, root.width)
        horizontalAlignment: Text.AlignHCenter
        text: root.item.name
        elide: Text.ElideMiddle
        maximumLineCount: 1
        color: Colours.palette.onSurface
        font: Tokens.font.label.small
    }
}
