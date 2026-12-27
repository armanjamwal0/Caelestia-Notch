import QtQuick
import QtQuick.Effects

Item {
    id: root
    property real radius: width / 2
    layer.enabled: visible
    layer.effect: MultiEffect {
        maskEnabled: true
        maskSource: Rectangle {
            width: root.width
            height: root.height
            radius: root.radius
            visible: false
            layer.enabled: true
        }
    }
}
