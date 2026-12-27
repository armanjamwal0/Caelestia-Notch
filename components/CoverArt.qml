// Adapted from Novae components/widgets/CoverArt.qml. Keep the artwork still
// while the 12-lobed mask turns. The mask is generated locally without M3Shapes.
pragma ComponentBehavior: Bound
import QtQuick
import QtQuick.Effects
import QtQuick.Shapes
import qs.services

Item {
    id: root
    property alias source: image.source
    property bool spinning
    readonly property bool animate: visible && spinning && PowerSaving.animations && !PowerSaving.onBattery

    Item {
        id: maskItem
        anchors.fill: parent
        visible: false
        layer.enabled: root.visible
        Shape {
            id: cookie
            anchors.fill: parent
            preferredRendererType: Shape.CurveRenderer
            ShapePath {
                strokeWidth: -1
                fillColor: "white"
                PathSvg {
                    path: {
                        const r = root.width / 2;
                        const point = (i, scale) => {
                            const angle = i * Math.PI / 12;
                            return (r + r * scale * Math.cos(angle)) + " " + (r + r * scale * Math.sin(angle));
                        };
                        let outline = "M " + point(0, 0.92);
                        for (let i = 0; i < 24; i += 2)
                            outline += " Q " + point(i + 1, 1.10) + " " + point(i + 2, 0.92);
                        return outline + " Z";
                    }
                }
            }
        }
        Timer {
            property real last
            interval: PowerSaving.frameMs
            repeat: true
            running: root.animate
            onRunningChanged: last = Date.now()
            onTriggered: {
                const now = Date.now();
                cookie.rotation = (cookie.rotation - (now - last) / 23500 * 360) % 360;
                last = now;
            }
        }
    }
    Rectangle {
        anchors.fill: parent
        color: Colours.palette.surfaceContainerHighest
        layer.enabled: root.visible
        layer.effect: MultiEffect {
            maskEnabled: true
            maskSource: maskItem
            shadowEnabled: !PowerSaving.onBattery
            shadowColor: Colours.palette.outline
            shadowOpacity: 0.3
            blurMax: 1
        }
        MaterialIcon {
            anchors.centerIn: parent
            visible: image.status !== Image.Ready
            text: image.status === Image.Error ? "broken_image" : "art_track"
            fontStyle: Tokens.icon(Math.max(1, root.width * 0.35))
        }
        Image {
            id: image
            anchors.fill: parent
            cache: !source.toString().startsWith("file:")
            asynchronous: true
            sourceSize: Qt.size(96, 96)
            fillMode: Image.PreserveAspectCrop
            opacity: status === Image.Ready ? 1 : 0
            Behavior on opacity {
                Anim {
                    type: Anim.DefaultEffects
                }
            }
        }
    }
}
