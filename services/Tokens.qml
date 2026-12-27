pragma Singleton
import QtQuick
import Quickshell

Singleton {
    FontLoader {
        id: bundled
        source: Qt.resolvedUrl("../assets/google-sans-flex/GoogleSansFlex-VariableFont_GRAD,ROND,opsz,slnt,wdth,wght.ttf")
    }
    readonly property var spacing: ({
            extraSmall: 4,
            small: 8,
            medium: 12,
            large: 16,
            extraLarge: 28
        })
    readonly property var padding: spacing
    readonly property var rounding: ({
            small: 8,
            full: 999
        })
    readonly property var sizes: ({
            notifs: {
                badge: 20
            }
        })
    function face(px, weight) {
        return Qt.font({
            family: Config.desktop.appearance?.font?.family?.sans ?? bundled.name,
            pointSize: Math.max(1, Math.floor(px * (Config.desktop.appearance?.font?.scale ?? 1))),
            weight: weight ?? Font.Medium
        });
    }
    function icon(px) {
        return Qt.font({
            family: "Material Symbols Rounded",
            pixelSize: px
        });
    }
    readonly property var font: ({
            label: {
                large: face(14),
                medium: face(12),
                small: face(11, Font.Normal)
            },
            title: {
                small: face(14)
            },
            mono: {
                small: Qt.font({
                    family: "CaskaydiaCove NF",
                    pointSize: 12
                })
            },
            icon: {
                small: icon(20),
                medium: icon(24)
            }
        })
    readonly property var anim: ({
            durations: {
                small: 200,
                normal: 400,
                large: 600,
                extraLarge: 1000,
                expressiveFastSpatial: 350,
                expressiveDefaultSpatial: 500,
                expressiveSlowSpatial: 650,
                expressiveFastEffects: 150,
                expressiveDefaultEffects: 200,
                expressiveSlowEffects: 300
            },
            emphasized: {
                type: Easing.BezierSpline,
                bezierCurve: [0.05, 0, 2.0 / 15.0, 0.06, 1.0 / 6.0, 0.4, 5.0 / 24.0, 0.82, 0.25, 1, 1, 1]
            },
            emphasizedAccel: {
                type: Easing.BezierSpline,
                bezierCurve: [0.3, 0, 0.8, 0.15, 1, 1]
            },
            emphasizedDecel: {
                type: Easing.BezierSpline,
                bezierCurve: [0.05, 0.7, 0.1, 1, 1, 1]
            },
            standard: {
                type: Easing.BezierSpline,
                bezierCurve: [0.2, 0, 0, 1, 1, 1]
            },
            standardAccel: {
                type: Easing.BezierSpline,
                bezierCurve: [0.3, 0, 1, 1, 1, 1]
            },
            standardDecel: {
                type: Easing.BezierSpline,
                bezierCurve: [0, 0, 0, 1, 1, 1]
            },
            expressiveFastSpatial: {
                type: Easing.BezierSpline,
                bezierCurve: [0.42, 1.67, 0.21, 0.9, 1, 1]
            },
            expressiveDefaultSpatial: {
                type: Easing.BezierSpline,
                bezierCurve: [0.38, 1.21, 0.22, 1, 1, 1]
            },
            expressiveSlowSpatial: {
                type: Easing.BezierSpline,
                bezierCurve: [0.39, 1.29, 0.35, 0.98, 1, 1]
            },
            expressiveFastEffects: {
                type: Easing.BezierSpline,
                bezierCurve: [0.31, 0.94, 0.34, 1, 1, 1]
            },
            expressiveDefaultEffects: {
                type: Easing.BezierSpline,
                bezierCurve: [0.34, 0.8, 0.34, 1, 1, 1]
            },
            expressiveSlowEffects: {
                type: Easing.BezierSpline,
                bezierCurve: [0.34, 0.88, 0.34, 1, 1, 1]
            }
        })
}
