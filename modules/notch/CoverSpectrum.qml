// Radial layout adapted from Caelestia modules/dashboard/media/CoverVisualiser.qml.
pragma ComponentBehavior: Bound
import QtQuick
import qs.components
import qs.services

Item {
    id: root
    required property url source
    required property bool playing
    readonly property real size: Math.min(width, height)
    readonly property bool live: visible && playing && Audio.available && !PowerSaving.pauseVisualisers && (!PowerSaving.onBattery || Config.notch.notchVisualiserOnBattery)
    property var levels: []
    onLiveChanged: if (!live)
        levels = []

    // Share the pill's analyzer and cap updates at the current power profile's rate.
    Timer {
        interval: PowerSaving.frameMs
        running: root.live && Audio.values.length > 0
        repeat: true
        triggeredOnStart: true
        onTriggered: root.levels = Audio.values
        onRunningChanged: if (!running)
            root.levels = []
    }
    Repeater {
        model: root.levels.length
        Rectangle {
            required property int index
            readonly property real level: Math.max(0, Math.min(1, root.levels[index] || 0))
            x: root.width / 2 + root.size * 0.369
            y: (root.height - height) / 2
            width: height + level * root.size * 0.098
            height: Math.max(2, root.size * 0.021)
            radius: height / 2
            color: Colours.palette.primary
            opacity: 0.56 + 0.44 * level
            transform: Rotation {
                origin.x: -root.size * 0.369
                origin.y: root.size * 0.0105
                angle: index * 360 / Math.max(1, root.levels.length)
            }
            Behavior on width {
                NumberAnimation { duration: PowerSaving.frameMs; easing.type: Easing.OutQuad }
            }
        }
    }
    CoverArt {
        anchors.centerIn: parent
        width: root.size * (root.levels.length ? 0.66 : 0.8)
        height: width
        source: root.source
        Behavior on width {
            NumberAnimation { duration: PowerSaving.animations ? 180 : 0 }
        }
    }
}
