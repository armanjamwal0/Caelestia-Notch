pragma Singleton
import Quickshell

Singleton {
    readonly property var activities: Builds.enabled ? ({
            builds: {
                shown: Builds.notchWanted,
                urgent: Builds.flashing,
                bubble: Qt.resolvedUrl("../modules/notch/BuildBubble.qml")
            }
        }) : ({})
    function fail(name, message) {
        console.warn(name, message);
    }
}
