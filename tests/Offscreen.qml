import QtQuick
import Quickshell
import Quickshell.Io
import qs.services
import qs.modules.notch
import NotchCore

ShellRoot {
    Window {
        id: host
        visible: true
        width: 900
        height: 160
        Island {
            id: island
            anchors.fill: parent
            screen: Quickshell.screens[0]
        }
        FileView {
            id: report
            path: Config.state + "/report"
            printErrors: false
        }
        Timer {
            interval: 650
            running: true
            repeat: true
            property int step: 0
            function check(value, description) {
                if (!value) {
                    console.error("Failed assertion", description);
                    Qt.quit();
                    throw Error(description);
                }
            }
            onTriggered: {
                switch (step++) {
                case 0:
                    check(island.active && island.span > 0 && island.bodyHeight > 0, "standing pill");
                    check(Downloads.count === 1, "browser part detected");
                    CountdownTimer.start(90);
                    Stopwatch.start();
                    Shelf.add([Quickshell.shellPath("shell.qml"), Quickshell.shellPath("config/config.json")]);
                    break;
                case 1:
                    check(CountdownTimer.running && Stopwatch.running && Shelf.count === 2, "simultaneous activities");
                    NotchIsland.timerTucked = true;
                    NotchIsland.flashPrivacy("camera", true, "");
                    break;
                case 2:
                    check(NotchIsland.activity === "privacy" && CountdownTimer.running, "privacy and tuck");
                    check(!NotchIsland.wantsApp("unlisted"), "filter");
                    Bridge.notified({
                        appName: "Test Runner",
                        summary: "Activity priority",
                        body: "",
                        image: "",
                        appIcon: "",
                        urgency: 1
                    }, true);
                    break;
                case 3:
                    check(NotchIsland.activity === "notif" && !NotchIsland.privacyShown, "notification priority");
                    CountdownTimer.reset();
                    Stopwatch.reset();
                    Shelf.clear();
                    break;
                case 4:
                    check(!NotchIsland.hasActivity && !NotchIsland.timerTucked && !Shelf.count, "expiry and reset");
                    NotchIsland.flashLock("caps", true);
                    break;
                case 5:
                    check(NotchIsland.activity === "keylock", "key lock");
                    Config.settings = Object.assign({}, Config.settings, {
                        enabled: false
                    });
                    break;
                case 6:
                    check(!Downloads.enabled && !Downloads.busy && !island.active, "disabled releases watcher and surface");
                    Config.settings = Object.assign({}, Config.settings, {
                        enabled: true,
                        compact: false
                    });
                    break;
                case 7:
                    check(Downloads.enabled && Downloads.count === 1 && island.active, "reenable and rescan");
                    report.setText("pass");
                    break;
                case 8:
                    Qt.quit();
                }
            }
        }
    }
}
