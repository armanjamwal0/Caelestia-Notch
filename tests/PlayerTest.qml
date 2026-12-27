import QtQuick
import QtTest
import Quickshell
import Quickshell.Io
import qs.services
import qs.modules.notch

ShellRoot {
    Window {
        width: 900
        height: 480
        visible: true
        Island {
            id: island
            screen: Quickshell.screens[0]
            anchors.fill: parent
        }
        FileView {
            id: report
            path: Config.state + "/report"
            printErrors: false
        }
        TestEvent { id: input }
        Timer {
            interval: 600
            running: true
            repeat: true
            property int step: 0
            property var initial
            function check(ok, name) {
                if (!ok) {
                    console.error("Failed assertion", name);
                    Qt.quit();
                    throw Error(name);
                }
            }
            function picker(item) {
                if (item instanceof PlayerPicker)
                    return item;
                for (const child of item.children) {
                    const found = picker(child);
                    if (found)
                        return found;
                }
                return null;
            }
            onTriggered: {
                switch (step++) {
                case 0:
                    check(Players.mediaPlayers.length === 3, "MPRIS discovery");
                    initial = Players.recentPlayer;
                    check(initial.isPlaying, "auto selection");
                    island.showControls(2);
                    break;
                case 1:
                    const selector = picker(island);
                    check(selector && selector.visible, "picker appears");
                    input.mouseClick(selector, 14, selector.height / 2, Qt.LeftButton, Qt.NoModifier, 10);
                    check(Players.pinned && Players.recentPlayer !== initial, "manual switch");
                    selector.cycle(-1);
                    check(Players.recentPlayer !== initial && Players.pinned === Players.recentPlayer, "third player");
                    break;
                case 2:
                    const row = picker(island);
                    check(row.current === Players.pinned, "panel follows selection");
                    input.mouseClick(row, row.width - 20, row.height / 2, Qt.LeftButton, Qt.NoModifier, 10);
                    check(!Players.pinned && Players.recentPlayer === initial, "auto restored");
                    report.setText("pass");
                    break;
                case 3:
                    Qt.quit();
                }
            }
        }
    }
}
