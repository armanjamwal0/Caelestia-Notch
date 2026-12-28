import QtQuick
import Quickshell
import Quickshell.Io
import NotchCore

ShellRoot {
    FileView {
        id: report
        path: Quickshell.env("XDG_STATE_HOME") + "/caelestia-notch/report"
        printErrors: false
    }
    Component.onCompleted: Downloads.enabled = true
    Connections {
        target: Downloads
        property bool observed: false
        function onPackagesChanged() {
            const rows = Downloads.packages;
            if (rows.length === 1 && rows[0].name === "example" && rows[0].progress === 0.45)
                observed = true;
            if (!rows.length && observed) {
                report.setText("pass");
                finish.start();
            }
        }
    }
    Timer { id: finish; interval: 200; onTriggered: Qt.quit() }
}
