import QtQuick
import QtTest
import Quickshell
import Quickshell.Io
import qs.services
import qs.modules.notch

ShellRoot {
    Window {
        id: host
        visible: true
        width: 840
        height: 580
        Island {
            id: island
            anchors.fill: parent
            screen: Quickshell.screens[0]
        }
        QtObject {
            id: timing
            property string trackArtist: "Test"
            property string trackTitle: "Timing"
            property bool positionSupported: true
            property real position: 0.5
        }
        LyricsView {
            id: lyrics
            width: 240
            y: 405
            player: timing
        }
        TestEvent {
            id: input
        }
        DevicesPane {
            id: accessories
            width: 500
            height: 160
            y: 400
            laptop: null
            devices: [
                {
                    name: "Headset",
                    icon: "audio-headset",
                    batteryAvailable: true,
                    battery: 0.78
                },
                {
                    name: "Keyboard",
                    icon: "input-keyboard",
                    batteryAvailable: false
                }
            ]
        }
        FileView {
            id: report
            path: Config.state + "/report"
            printErrors: false
        }
        Timer {
            interval: 550
            running: true
            repeat: true
            property int step: 0
            function check(value, label) {
                if (!value) {
                    console.error("Failed assertion", label);
                    Qt.quit();
                    throw Error(label);
                }
            }
            function tab(mode) {
                const tabs = Array.from(island.controls.children).find(o => o instanceof PanelTabs);
                const item = Array.from(tabs.children).find(o => o.objectName === "tab" + mode);
                input.mouseClick(item, 14, 16, Qt.LeftButton, Qt.NoModifier, 10);
                check(island.controlMode === mode, "tab " + mode);
            }
            function capture(name) {
                if (Quickshell.env("CN_PREVIEW"))
                    island.grabToImage(r => r.saveToFile(Quickshell.env("CN_PREVIEW") + name + ".png"));
            }
            onTriggered: {
                switch (step++) {
                case 0:
                    Config.settings = {
                        showTimer: true,
                        showDownloads: false
                    };
                    check(accessories.count === 2 && accessories.itemAtIndex(0).level === 0.78 && accessories.itemAtIndex(1).level === -1, "Bluetooth level and missing level");
                    check(lyrics.available, "local timestamps read");
                    lyrics.opened = true;
                    island.showControls(0);
                    break;
                case 1:
                    check(lyrics.activeLine === 0, "first timestamp");
                    timing.position = 1.5;
                    Shelf.add([Quickshell.shellPath("shell.qml"), Quickshell.shellPath("config/config.json")]);
                    capture("timer");
                    break;
                case 2:
                    check(lyrics.activeLine === 1, "position sync");
                    timing.trackTitle = "Unknown";
                    tab(3);
                    break;
                case 3:
                    check(!lyrics.available && !lyrics.opened, "track change clears lyrics");
                    check(island.controls.height > 200 && Shelf.count === 2, "file grid");
                    capture("files");
                    break;
                case 4:
                    tab(4);
                    break;
                case 5:
                    check(island.controls.height > 150, "device list");
                    capture("devices");
                    break;
                case 6:
                    tab(2);
                    break;
                case 7:
                    check(island.controls.height > 130, "music pane");
                    capture("music");
                    break;
                case 8:
                    tab(0);
                    DeviceEvents.power(false, 0.57);
                    break;
                case 9:
                    check(island.controlsOpen && DeviceEvents.shown, "power with timer");
                    capture("power");
                    report.setText("pass");
                    break;
                case 10:
                    Qt.quit();
                }
            }
        }
    }
}
