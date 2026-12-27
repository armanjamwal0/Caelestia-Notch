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
    Process {
        id: mutation
        function run(args) {
            command = args;
            running = true;
        }
    }
    Timer {
        property int step: 0
        readonly property string base: Quickshell.env("HOME") + "/Downloads/"
        readonly property string file: base + "test.crdownload"
        interval: 750
        running: true
        repeat: true
        function verify(value, reason) {
            if (!value) {
                console.error("Failed assertion", reason, JSON.stringify(Downloads.active));
                Qt.quit();
                throw Error(reason);
            }
        }
        onTriggered: {
            switch (step++) {
            case 0:
                Downloads.enabled = true;
                verify(!Downloads.busy, "ignore abandoned part at startup");
                mutation.run(["truncate", "-s", "1M", file]);
                break;
            case 1:
                verify(Downloads.count === 1 && Downloads.primary.total === 1048576, "resume in place from idle");
                mutation.run(["dd", "if=/dev/zero", "of=" + file, "bs=1024", "count=1000", "conv=notrunc", "status=none"]);
                break;
            case 2:
                Downloads.refresh();
                verify(Downloads.primary.progress > 0.97 && Downloads.primary.progress < 1, "retain near-complete sparse total");
                verify(Downloads.speed > 0, "growth updates speed");
                mutation.run(["touch", base + "another.part"]);
                break;
            case 3:
                verify(Downloads.count === 2, "multiple simultaneous downloads");
                mutation.run(["mv", file, base + "finished"]);
                break;
            case 4:
                verify(Downloads.count === 1 && Downloads.primary.name === "another", "completed file removed from active set");
                mutation.run(["touch", "-d", "2 minutes ago", base + "another.part"]);
                break;
            case 5:
                break;
            case 6:
                verify(!Downloads.busy, "stalled file retires without deletion");
                mutation.run(["truncate", "-s", "10", base + "another.part"]);
                break;
            case 7:
                verify(Downloads.count === 1, "watch survives retirement");
                mutation.run(["mv", base + "another.part", base + "another"]);
                break;
            case 8:
                verify(!Downloads.busy, "no stale bubble");
                report.setText("pass");
                break;
            case 9:
                Qt.quit();
            }
        }
    }
}
