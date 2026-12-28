import QtQuick
import QtTest
import Quickshell
import Quickshell.Io
import qs.components
import qs.services
import qs.modules.notch

ShellRoot {
    Window {
        id: host
        visible: true
        width: 900
        height: 560
        Island {
            id: island
            anchors.fill: parent
            screen: Quickshell.screens[0]
        }
        ShelfTile {
            id: tile
            item: Shelf.items[0] ?? Shelf.entry("", "")
            x: 10
            y: 440
            visible: Shelf.count > 0
        }
        FileView {
            id: report
            path: Config.state + "/report"
            printErrors: false
        }
        TestEvent {
            id: input
        }
        Timer {
            interval: 650
            running: true
            repeat: true
            property int step: 0
            function check(condition, message) {
                if (!condition) {
                    console.error("Failed assertion", message);
                    Qt.quit();
                    throw Error(message);
                }
            }
            function click(x, y) {
                input.mouseClick(island.controls, x + 10, y + 52, Qt.LeftButton, Qt.NoModifier, 10);
            }
            onTriggered: {
                switch (step++) {
                case 0:
                    Config.settings = {
                        showTimer: true,
                        showDownloads: false,
                        showMusic: false
                    };
                    break;
                case 1:
                    input.mouseClick(island, 450, 28, Qt.LeftButton, Qt.NoModifier, 10);
                    break;
                case 2:
                    check(island.controlsOpen, "clock opens timer");
                    if (Quickshell.env("CN_PREVIEW"))
                        host.contentItem.grabToImage(r => r.saveToFile(Quickshell.env("CN_PREVIEW")));
                    break;
                case 3:
                    click(274, 204);
                    break;
                case 4:
                    check(CountdownTimer.durationSecs > 760 && CountdownTimer.durationSecs < 1040, "dial sets duration");
                    click(170, 360);
                    break;
                case 5:
                    check(CountdownTimer.running, "start button");
                    click(205, 34);
                    break;
                case 6:
                    if (Quickshell.env("CN_PREVIEW"))
                        host.contentItem.grabToImage(r => r.saveToFile(Quickshell.env("CN_PREVIEW") + ".watch.png"));
                    check(island.controlMode === 1, "stopwatch tab");
                    click(170, 220);
                    break;
                case 7:
                    check(Stopwatch.running, "start stopwatch");
                    input.keyClick(Qt.Key_Escape, Qt.NoModifier, 10);
                    break;
                case 8:
                    check(!island.controlsOpen && Stopwatch.running && CountdownTimer.running, "close leaves both running");
                    input.mouseClick(island, Math.round(island.pillCenter), 28, Qt.RightButton, Qt.NoModifier, 10);
                    break;
                case 9:
                    check(Shelf.peek, "right click reveals shelf");
                    Shelf.add([Quickshell.shellPath("shell.qml"), Quickshell.shellPath("config/config.json")]);
                    break;
                case 10:
                    check(Shelf.count === 2, "files added");
                    input.mouseClick(island, Math.round(island.pillCenter), 28, Qt.RightButton, Qt.NoModifier, 10);
                    break;
                case 11:
                    check(!Shelf.peek && !island.shelfShown && Shelf.count === 2, "hide without losing files");
                    input.mouseClick(island, Math.round(island.pillCenter), 28, Qt.RightButton, Qt.NoModifier, 10);
                    break;
                case 12:
                    check(Shelf.peek && island.shelfShown, "reopen populated shelf");
                    input.mouseClick(tile, 20, 20, Qt.RightButton, Qt.NoModifier, 10);
                    break;
                case 13:
                    check(Shelf.count === 1 && Shelf.has(Quickshell.shellPath("config/config.json")), "remove only selected tile");
                    report.setText("pass");
                    break;
                case 14:
                    Qt.quit();
                }
            }
        }
    }
}
