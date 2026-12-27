// Optional component for the host's services/Notifs.qml. See docs/INTEGRATION.md.
pragma ComponentBehavior: Bound
import QtQuick
import Quickshell
import Quickshell.Io
import qs.services

Scope {
    id: root
    property var rules: ({})
    readonly property var drawers: Quickshell.screens.map(screen => {
        const state = ShellState.forScreen(screen);
        return {
            name: screen.name,
            dashboard: !!state?.dashboard,
            launcher: !!state?.launcher
        };
    })
    onDrawersChanged: publish()
    function publish() {
        if (link.connected) {
            link.write(JSON.stringify({
                screens: drawers
            }) + "\n");
            link.flush();
        }
    }
    function forward(n, popup) {
        if (!popup || !link.connected || !rules.enabled || !rules.apps?.some(a => a && n.appName.toLowerCase().includes(a.toLowerCase())))
            return popup;
        if (drawers.every(s => s.dashboard || s.launcher || !rules.screens?.includes(s.name)))
            return popup;
        link.write(JSON.stringify({
            notification: {
                appName: n.appName,
                appIcon: n.appIcon ?? "",
                image: n.image ?? "",
                summary: n.summary ?? "",
                body: n.body ?? "",
                urgency: n.urgency
            }
        }) + "\n");
        link.flush();
        return !rules.takeOver;
    }
    Socket {
        id: link
        path: Quickshell.env("XDG_RUNTIME_DIR") + "/caelestia-notch-" + Quickshell.env("WAYLAND_DISPLAY") + ".sock"
        onConnectedChanged: {
            root.rules = {};
            if (connected)
                root.publish();
        }
        parser: SplitParser {
            onRead: line => root.rules = JSON.parse(line)
        }
    }
    Timer {
        interval: 10000
        triggeredOnStart: true
        repeat: true
        running: !link.connected
        onTriggered: link.connected = true
    }
}
