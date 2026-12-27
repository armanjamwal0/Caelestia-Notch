import QtQuick
import Quickshell
import Quickshell.Io
import qs.services

ShellRoot {
    FileView {
        id: report
        path: Config.state + "/report"
        printErrors: false
    }
    Timer {
        running: true
        interval: 300
        onTriggered: {
            Config.applyDesktop('{"bar":{"position":"right"}}');
            Config.applyDesktop('{"bar":{"position":{}}}');
            Config.applyDesktop('{"bar":{"entries":[null]}}');
            Config.applyDesktop('{');
            Colours.applyScheme('{"colours":{"surface":"123456","primary":"#abcdef"}}');
            Colours.applyScheme('{"colours":{"primary":"aaaaaa","surface":42}}');
            Colours.applyScheme('{}');
            if (Config.edge !== "right" || Colours.palette.surface !== "#123456" || Colours.palette.primary !== "#abcdef")
                console.error("Failed assertion", "last valid host state");
            else
                report.setText("pass");
            finish.start();
        }
    }
    Timer {
        id: finish
        interval: 200
        onTriggered: Qt.quit()
    }
}
