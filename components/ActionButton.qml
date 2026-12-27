import QtQuick
import qs.services

Rectangle {
    id: root
    property alias text: label.text
    property alias font: label.font
    property bool selected: true
    property int verticalPadding: Tokens.padding.small
    signal clicked

    implicitHeight: label.implicitHeight + 2 * verticalPadding
    implicitWidth: label.implicitWidth + 2 * Tokens.padding.medium
    radius: height / 2
    color: selected ? Colours.palette.primary : Colours.palette.surfaceContainerHighest
    Behavior on color {
        CAnim {}
    }
    Text {
        id: label
        anchors.centerIn: parent
        color: root.selected ? Colours.palette.onPrimary : Colours.palette.onSurface
        font: Tokens.font.label.medium
    }
    StateLayer {
        color: label.color
        onClicked: root.clicked()
    }
}
