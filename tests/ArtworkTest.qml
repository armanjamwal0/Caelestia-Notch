// Wayland-only test. Render a fixed-size panel with no pointer events.
import QtQuick
import Quickshell
import Quickshell.Wayland
import qs.modules.notch
import qs.services

ShellRoot {
    PanelWindow {
        implicitWidth: 1
        implicitHeight: 1
        color: "transparent"
        exclusionMode: ExclusionMode.Ignore
        WlrLayershell.layer: WlrLayer.Bottom
        mask: Region { width: 0; height: 0 }
        Rectangle {
            id: panel
            x: 4
            width: 360
            height: 240
            color: "#141318"
            AlbumBackdrop {
                anchors.fill: parent
                artwork: Players.artwork
            }
        }
        Timer {
            running: true
            repeat: true
            interval: 650
            property int step: 0
            function capture(name) {
                panel.grabToImage(r => r.saveToFile(Quickshell.shellPath(name + ".png")));
            }
            onTriggered: {
                switch (step++) {
                case 0:
                    Players.artUrl = "file://" + Quickshell.shellPath("a.ppm");
                    break;
                case 1: capture("first"); break;
                case 2: Players.artUrl = "file://" + Quickshell.shellPath("b.ppm"); break;
                case 3: capture("second"); break;
                case 4: Players.refreshTrackArt(); break;
                case 5: capture("reused"); break;
                case 6: Players.artUrl = ""; break;
                case 7: capture("empty"); break;
                case 8: Qt.quit();
                }
            }
        }
    }
}
