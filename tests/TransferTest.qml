import QtQuick
import Quickshell
import Quickshell.Io
import NotchCore
import qs.modules.notch
import qs.services

ShellRoot {
    FileView {
        id: report
        path: Config.state + "/report"
        printErrors: false
    }
    Window {
        width: 360
        height: 54
        visible: true
        DownloadSegment { id: bubble; anchors.fill: parent }
    }
    Timer {
        running: true
        repeat: true
        interval: 950
        property int step: 0
        onTriggered: {
            switch (step++) {
            case 0:
                Downloads.enabled = true;
                break;
            case 1:
                if (bubble.progress !== 0.5 || bubble.name !== "Test.zip" || bubble.remaining !== 65536)
                    console.error("Failed assertion", "browser total", bubble.name, bubble.status);
                Transfers.extra = [{kind: "update", id: "dnf:1", name: "package.rpm", progress: 0.75,
                                    phase: "Downloading", packages: 3, packageCount: 4}];
                break;
            case 2:
                if (Transfers.count !== 2 || bubble.name !== "package.rpm" || bubble.status !== "Downloading · 75% · 3/4 packages")
                    console.error("Failed assertion", "update progress", bubble.name, bubble.status);
                Transfers.extra = [];
                Config.settings = {browserDownloadSizes: false};
                break;
            case 3:
                if (bubble.known || bubble.name !== "test" || Transfers.count !== 1)
                    console.error("Failed assertion", "file-only fallback");
                Transfers.extra = [{kind:"browser", id:"browser:42:1:start", target:Quickshell.env("HOME") + "/Downloads/test",
                                     name:"test", done:65536, total:131072, progress:0.5}];
                if (Transfers.count !== 1 || !bubble.item.target || bubble.progress !== 0.5)
                    console.error("Failed assertion", "one row for an extension and a partial file");
                report.setText("pass");
                break;
            case 4:
                Qt.quit();
            }
        }
    }
}
