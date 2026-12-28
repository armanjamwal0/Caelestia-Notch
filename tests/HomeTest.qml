import QtQuick
import QtTest
import Quickshell
import Quickshell.Io
import qs.services
import qs.modules.notch

ShellRoot {
    Window {
        visible: true
        width: 900
        height: 560
        Island {
            id: island
            anchors.fill: parent
            screen: Quickshell.screens[0]
        }
        TestEvent { id: input }
        FileView {
            id: report
            path: Config.state + "/report"
            printErrors: false
        }
        Timer {
            interval: 750
            running: true
            repeat: true
            property int step: 0
            property real filesX: 0
            property real panelHeight: 0
            function check(ok, label) {
                if (!ok) {
                    console.error("Failed assertion", label, island.controlMode, island.preview, island.controls.height);
                    Qt.quit();
                    throw Error(label);
                }
            }
            function move(x, y) {
                input.mouseMove(island, Math.round(x), Math.round(y), 1, Qt.NoButton, Qt.NoModifier);
            }
            function find(name, obj = island.controls) {
                if (obj.objectName === name)
                    return obj;
                for (const child of obj.children) {
                    const item = find(name, child);
                    if (item)
                        return item;
                }
                return null;
            }
            function click(name) {
                const target = find(name);
                check(!!target && target.visible, name);
                input.mouseClick(target, 12, 12, Qt.LeftButton, Qt.NoModifier, 10);
            }
            function capture(name) {
                if (Quickshell.env("CN_PREVIEW"))
                    island.grabToImage(r => r.saveToFile(Quickshell.env("CN_PREVIEW") + name + ".png"));
            }
            onTriggered: {
                switch (step++) {
                case 0:
                    move(island.pillCenter, island.bodyY + island.bodyHeight * 0.7);
                    break;
                case 1:
                    check(island.controlMode === 5 && island.preview && !island.interactive, "passive home");
                    check(!find("tab0") && !!find("tab1") && !find("shortcut0"), "no countdown controls");
                    filesX = find("tab3").x;
                    panelHeight = island.controls.height;
                    capture("home");
                    move(island.controls.x + 60, island.controls.y + 130);
                    break;
                case 2:
                    check(island.preview, "cross into panel");
                    click("pinPanel");
                    move(20, 450);
                    break;
                case 3:
                    check(island.interactive, "pin survives leave");
                    click("shortcut6");
                    break;
                case 4:
                    check(island.controlMode === 6 && !!find("downloadFilename"), "download rows");
                    capture("downloads");
                    click("tab3");
                    break;
                case 5:
                    check(island.controlMode === 3 && island.controls.height === panelHeight && find("tab3").x === filesX, "stable shelf");
                    click("pinPanel");
                    move(20, 450);
                    break;
                case 6:
                    check(!island.panelVisible, "automatic close");
                    Config.settings = {hoverHome: false};
                    move(island.pillCenter, island.bodyY + island.bodyHeight * 0.7);
                    break;
                case 7:
                    check(!island.controlsOpen, "hover disabled");
                    report.setText("pass");
                    break;
                case 8:
                    Qt.quit();
                }
            }
        }
    }
}
