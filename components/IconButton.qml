import QtQuick
import qs.services

Item {
    id: root
    enum Type {
        Text
    }
    property int type
    property bool isToggle
    property bool optimistic
    property bool checked
    property alias icon: glyph.text
    property alias font: glyph.fontStyle
    property real padding
    property color inactiveOnColour: Colours.palette.primary
    signal clicked
    implicitWidth: glyph.implicitWidth + 2 * padding
    implicitHeight: glyph.implicitHeight + 2 * padding
    MaterialIcon {
        id: glyph
        anchors.centerIn: parent
        color: root.inactiveOnColour
    }
    StateLayer {
        color: root.inactiveOnColour
        onClicked: root.clicked()
    }
}
