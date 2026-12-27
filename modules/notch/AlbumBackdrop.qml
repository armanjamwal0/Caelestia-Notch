pragma ComponentBehavior: Bound
import QtQuick
import QtQuick.Effects
import qs.services

Item {
    id: root
    required property url artwork

    // Blur a small copy of the cover. The mask fades into the curved neck
    // and keeps the panel corners transparent without sampling the desktop.
    Image {
        id: cover
        visible: false
        width: Math.max(1, root.width / 3)
        height: Math.max(1, root.height / 3)
        source: root.artwork
        cache: !root.artwork.toString().startsWith("file:")
        sourceSize: Qt.size(96, 96)
        asynchronous: true
        fillMode: Image.PreserveAspectCrop
        layer.enabled: true
    }
    Rectangle {
        id: shape
        visible: false
        anchors.fill: parent
        radius: 24
        layer.enabled: true
        gradient: Gradient {
            GradientStop { position: 0; color: "transparent" }
            GradientStop { position: 0.28; color: "#aaffffff" }
            GradientStop { position: 1; color: "white" }
        }
    }
    // Rebuild the blur textures when a new asynchronous image is ready.
    // A track change must refresh even when the panel never moves or resizes.
    Loader {
        id: effect
        anchors.fill: parent
        active: false
        function refresh() {
            active = false;
            Qt.callLater(attach);
        }
        function attach() {
            active = cover.status === Image.Ready;
        }
        Component.onCompleted: refresh()
        Connections {
            target: cover
            function onStatusChanged() { effect.refresh(); }
            function onSourceChanged() { effect.refresh(); }
        }
        sourceComponent: MultiEffect {
            source: cover
            autoPaddingEnabled: false
            blurEnabled: true
            blurMax: 48
            blur: 1
            saturation: 0.45
            maskEnabled: true
            maskThresholdMin: 0.5
            maskSpreadAtMin: 1
            maskSource: shape
            opacity: 0
            Component.onCompleted: opacity = 0.29
            Behavior on opacity {
                NumberAnimation { duration: PowerSaving.animations ? 240 : 0 }
            }
        }
    }
}
