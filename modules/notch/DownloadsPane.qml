pragma ComponentBehavior: Bound
import QtQuick
import Quickshell
import Quickshell.Io
import qs.components
import qs.services

ListView {
    id: list
    property string armed: ""
    property string feedback: ""
    Timer {
        id: reset
        interval: 4000
        onTriggered: {
            list.armed = "";
            list.feedback = "";
        }
    }
    Process {
        id: request
        stdout: SplitParser {
            onRead: result => {
                list.feedback = result === "cancelled" ? qsTr("Cancelled by browser")
                    : qsTr("Use Ctrl+J in your browser or check the download extension");
                reset.restart();
            }
        }
        onExited: code => {
            if (code !== 0) {
                list.feedback = qsTr("Could not contact browser. Use Ctrl+J.");
                reset.restart();
            }
        }
    }
    function confirm(job) {
        const id = job.id;
        if (request.running || !job.target || !id.startsWith("browser:"))
            return;
        if (armed !== id) {
            armed = id;
            feedback = "";
            reset.restart();
            return;
        }
        armed = "";
        request.command = ["python3", "-S", Quickshell.shellPath("integrations/browser/bridge.py"), "cancel", id, job.target];
        request.running = true;
    }
    header: Text {
        width: list.width
        text: list.feedback
        visible: text !== ""
        height: visible ? implicitHeight + 6 : 0
        wrapMode: Text.WordWrap
        color: Colours.palette.onSurface
        font: Tokens.font.label.small
    }
    implicitHeight: Math.max(112, Math.min(304, count * 76))
    clip: true
    spacing: 8
    boundsBehavior: Flickable.StopAtBounds
    // Keep delegates and scroll position while the byte counters change.
    model: Transfers.count
    delegate: Rectangle {
        id: row
        required property int index
        readonly property var job: Transfers.active[index] ?? ({})
        width: list.width
        height: 68
        radius: 16
        color: Qt.alpha(Colours.palette.surfaceContainerHighest, 0.62)
        DownloadSegment {
            anchors.fill: parent
            anchors.margins: 8
            anchors.rightMargin: cancel.visible ? cancel.width + 12 : 8
            item: row.job
            detailed: true
        }
        Rectangle {
            id: cancel
            objectName: "cancelDownload"
            visible: row.job.kind === "browser" && !!row.job.target
            readonly property bool armed: list.armed === row.job.id
            enabled: !request.running
            anchors.verticalCenter: parent.verticalCenter
            anchors.right: parent.right
            anchors.rightMargin: 10
            width: 94
            height: 34
            radius: 17
            color: armed ? Colours.palette.error : Colours.palette.errorContainer
            Text {
                anchors.centerIn: parent
                text: cancel.armed ? qsTr("Confirm") : qsTr("Cancel")
                color: cancel.armed ? Colours.palette.onError : Colours.palette.onErrorContainer
                font: Tokens.font.label.small
            }
            StateLayer {
                color: Colours.palette.onSurface
                onClicked: list.confirm(row.job)
            }
        }
    }
    Text {
        visible: !list.count && !list.feedback
        anchors.centerIn: parent
        text: Config.notch.showDownloads ? qsTr("No active downloads") : qsTr("Download tracking is disabled")
        font: Tokens.font.label.medium
        color: Colours.palette.onSurfaceVariant
    }
}
