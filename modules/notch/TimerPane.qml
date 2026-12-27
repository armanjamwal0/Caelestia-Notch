pragma ComponentBehavior: Bound

import QtQuick
import QtQuick.Layouts
import qs.components
import qs.services

// Novae's two notch-related timer tabs, hosted locally below the clock.
ColumnLayout {
    id: root
    property int mode: 0
    signal closeRequested
    signal switchMode(int index)
    spacing: Tokens.spacing.medium

    RowLayout {
        Layout.fillWidth: true
        spacing: Tokens.spacing.extraSmall
        Repeater {
            model: [qsTr("Timer"), qsTr("Stopwatch")]
            ActionButton {
                required property int index
                required property string modelData
                Layout.fillWidth: true
                text: modelData
                selected: root.mode === index
                onClicked: {
                    root.forceActiveFocus();
                    root.switchMode(index);
                }
            }
        }
        IconButton {
            icon: "close"
            padding: Tokens.padding.small
            onClicked: root.closeRequested()
        }
    }

    Item {
        Layout.fillWidth: true
        Layout.fillHeight: true

        TimerView {
            anchors.fill: parent

            opacity: root.mode === 0 ? 1 : 0
            visible: opacity > 0.01
            enabled: opacity === 1

            // A translate rather than an x of its own: the view is anchored to fill the stack, and
            // anchors own x
            transform: Translate {
                x: (0 - root.mode) * 48

                Behavior on x {
                    Anim {
                        type: Anim.DefaultSpatial
                    }
                }
            }

            Behavior on opacity {
                Anim {
                    type: Anim.DefaultEffects
                }
            }
        }

        StopwatchView {
            anchors.fill: parent

            opacity: root.mode === 1 ? 1 : 0
            visible: opacity > 0.01
            enabled: opacity === 1

            // A translate rather than an x of its own: the view is anchored to fill the stack, and
            // anchors own x
            transform: Translate {
                x: (1 - root.mode) * 48

                Behavior on x {
                    Anim {
                        type: Anim.DefaultSpatial
                    }
                }
            }

            Behavior on opacity {
                Anim {
                    type: Anim.DefaultEffects
                }
            }
        }
    }
}
