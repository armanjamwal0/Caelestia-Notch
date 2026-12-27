import QtQuick
import Quickshell
import Quickshell.Io
import qs.services
import qs.modules.notch

ShellRoot {
    Window {
        width: 900
        height: 280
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
        Timer {
            interval: 500
            repeat: true
            running: true
            property int step: 0
            property real original
            function check(ok, name) {
                if (!ok) {
                    console.error("Failed assertion", name);
                    Qt.quit();
                    throw Error(name);
                }
            }
            onTriggered: {
                switch (step++) {
                case 0:
                    Config.settings = {showDownloads:false,deviceDuration:800};
                    break;
                case 1:
                    check(!DeviceEvents.shown, "no startup event");
                    original = island.span;
                    DeviceEvents.power(false, 0.73);
                    break;
                case 2:
                    check(DeviceEvents.battery && DeviceEvents.level === 0.73 && island.span > original, "connected with level");
                    DeviceEvents.power(true, 0.74);
                    DeviceEvents.connected({name:"Headset",address:"test"});
                    break;
                case 3:
                    check(DeviceEvents.icon === "power_off" && DeviceEvents.pending.length === 1, "unplug and queue");
                    break;
                case 4:
                    check(DeviceEvents.label === "Headset" && !DeviceEvents.battery, "Bluetooth name");
                    break;
                case 6:
                    check(!DeviceEvents.shown, "temporary indicator");
                    const wrapper = Array.from(island.children).reduce((all, child) => all.concat(Array.from(child.children)), []).find(child => child instanceof Wrapper);
                    wrapper.hyprMon = {activeWorkspace: {address: "test"}};
                    wrapper.clients = [{mapped: true, fullscreen: 2, workspace: {address:"test"}}];
                    break;
                case 7:
                    check(!island.active, "fullscreen hidden");
                    Shelf.togglePeek();
                    break;
                case 8:
                    check(island.fullscreenShelf && island.active && island.shelfShown, "explicit fullscreen shelf");
                    Shelf.togglePeek();
                    break;
                case 9:
                    check(!island.active, "fullscreen restored");
                    report.setText("pass");
                    break;
                case 10:
                    Qt.quit();
                }
            }
        }
    }
}
