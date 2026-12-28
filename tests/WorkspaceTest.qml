import QtQuick
import Quickshell
import Quickshell.Io
import qs.modules.notch
import qs.services

ShellRoot {
    Window {
        visible: true
        width: 900
        height: 360
        Wrapper {
            id: wrapper
            screen: Quickshell.screens[0]
            clientsKnown: true
            hyprMon: ({ activeWorkspace: {address:"main"}, x:0, y:0 })
        }
        DownloadsPane {
            id: pane
            width: 500
            y: 100
        }
        FileView {
            id: report
            path: Config.state + "/report"
            printErrors: false
        }
        Timer {
            property int step: 0
            interval: 690
            running: true
            repeat: true
            function check(ok, label) {
                if (!ok) {
                    console.error("Failed assertion", label);
                    Qt.quit();
                }
            }
            function client(ws, floating, hidden) {
                return {workspace: {address:ws}, mapped:true, floating:floating, hidden:hidden};
            }
            onTriggered: {
                switch (step++) {
                case 0:
                    check(wrapper.downloadsShown && wrapper.visible, "browser on empty workspace");
                    pane.confirm({id:"browser:42:1:start", target:"/tmp/test"});
                    check(pane.armed === "browser:42:1:start", "first click only arms");
                    wrapper.clients = [client("main", false, false)];
                    break;
                case 1:
                    check(!wrapper.downloadsShown && !wrapper.visible && Transfers.busy, "hide with tiled window");
                    wrapper.clients = [client("main", true, false)];
                    break;
                case 2:
                    check(!wrapper.downloadsShown && !wrapper.visible, "hide with floating window");
                    wrapper.clients = [client("other", false, false), client("main", false, true)];
                    break;
                case 3:
                    check(wrapper.visible && wrapper.downloadsShown, "return to empty workspace");
                    report.setText("pass");
                    break;
                case 4:
                    Qt.quit();
                }
            }
        }
    }
}
