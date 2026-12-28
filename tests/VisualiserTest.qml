import QtQuick
import QtTest
import Quickshell
import Quickshell.Io
import qs.modules.notch
import qs.services

ShellRoot {
    Window {
        visible: true
        width: 820
        height: 120
        Pill {
            id: pill
            anchors.centerIn: parent
            playing: true
            showClock: true
        }
        PlaybackEdge {
            id: edge
            width: 380
            y: 95
            playing: pill.playing
        }
        TestEvent { id: input }
        FileView {
            id: report
            path: Config.state + "/report"
            printErrors: false
        }
        Timer {
            interval: 600
            running: true
            repeat: true
            property int step: 0
            function check(ok, label) {
                if (!ok) {
                    console.error("Failed assertion", label);
                    Qt.quit();
                    throw Error(label);
                }
            }
            function findBars(item) {
                if (item.objectName === "musicVisualiser")
                    return item;
                for (const child of item.children) {
                    const match = findBars(child);
                    if (match)
                        return match;
                }
                return null;
            }
            onTriggered: {
                const bars = findBars(pill);
                check(bars && bars.visible && bars.width > 0, "visible visualizer");
                switch (step++) {
                case 0:
                    check(pill.showTrack && pill.width >= pill.playbackWidth, "playback width without hover");
                    check(bars.dotted, "dots by default");
                    Audio.values = Array(32).fill(0.25);
                    break;
                case 1:
                    check(bars.values[0] === 0.25, "quiet spectrum");
                    Audio.values = Array(32).fill(0.85);
                    break;
                case 2:
                    check(edge.live && edge.levels[0] > 0.7, "edge follows CAVA");
                    check(bars.values[0] === 0.85, "respond to levels");
                    bars.grabToImage(r => r.saveToFile(Config.state + "/dots.png"));
                    break;
                case 3:
                    input.mouseClick(bars, bars.width / 2, bars.height / 2, Qt.LeftButton, Qt.NoModifier, 10);
                    break;
                case 4:
                    check(!bars.dotted, "click switches to bars");
                    bars.grabToImage(r => r.saveToFile(Config.state + "/bars.png"));
                    break;
                case 5:
                    input.mouseClick(bars, bars.width / 2, bars.height / 2, Qt.LeftButton, Qt.NoModifier, 10);
                    check(bars.dotted, "click returns to dots");
                    pill.playing = false;
                    break;
                case 6:
                    check(!edge.live && !edge.levels.length, "edge stops while paused");
                    check(bars.values[0] === 0.2, "rest after pause");
                    report.setText("pass");
                    break;
                case 7:
                    Qt.quit();
                }
            }
        }
    }
}
