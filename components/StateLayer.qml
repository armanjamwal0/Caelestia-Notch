import QtQuick

Rectangle {
    signal clicked
    anchors.fill: parent
    radius: height / 2
    opacity: tap.pressed ? 0.18 : hover.hovered ? 0.1 : 0
    Behavior on opacity {
        Anim {
            type: Anim.FastEffects
        }
    }
    HoverHandler {
        id: hover
        cursorShape: Qt.PointingHandCursor
    }
    TapHandler {
        id: tap
        onTapped: parent.clicked()
    }
}
