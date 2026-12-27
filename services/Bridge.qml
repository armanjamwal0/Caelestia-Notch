pragma Singleton
import QtQuick
import Quickshell
import Quickshell.Io

Singleton {
    id: root
    property var screens: ({})
    property var available: ({})
    function setAvailable(name, value) {
        const next = Object.assign({}, available);
        if (value)
            next[name] = true;
        else
            delete next[name];
        available = next;
    }
    SocketServer {
        active: Config.integrated
        path: Quickshell.env("XDG_RUNTIME_DIR") + "/caelestia-notch-" + Quickshell.env("WAYLAND_DISPLAY") + ".sock"
        handler: Socket {
            id: peer
            readonly property string rules: JSON.stringify({
                enabled: Config.notch.enabled && Config.notch.showNotifs,
                apps: Config.notch.notifApps,
                takeOver: Config.notch.notifsTakeOver,
                screens: Object.keys(root.available)
            })
            function send() {
                if (connected) {
                    write(rules + "\n");
                    flush();
                }
            }
            onRulesChanged: send()
            onConnectedChanged: if (connected)
                send()
            else
                root.screens = {}
            parser: SplitParser {
                onRead: line => {
                    const event = JSON.parse(line);
                    if (event.screens) {
                        const map = {};
                        for (const item of event.screens)
                            map[item.name] = item;
                        root.screens = map;
                        peer.send();
                    }
                    if (event.notification)
                        root.notified(event.notification, true);
                }
            }
        }
    }
    property bool keyboard
    property bool capsLock
    property bool numLock
    signal notified(var notif, bool popup)

    function open(name) {
        if (Config.integrated)
            Quickshell.execDetached(["sh", "-c", '[ "$(qs ipc -c caelestia call drawers isOpen "$1")" = 0 ] && exec qs ipc -c caelestia call drawers toggle "$1"', "notch", name]);
    }
    Process {
        running: Config.notch.enabled && Config.notch.showKeyLocks
        command: ["python3", Quickshell.shellPath("scripts/locks.py")]
        stdout: SplitParser {
            onRead: line => {
                const state = JSON.parse(line);
                root.capsLock = state[0];
                root.numLock = state[1];
                root.keyboard = true;
            }
        }
    }
}
