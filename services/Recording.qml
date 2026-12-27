pragma Singleton
import QtQuick
import Quickshell
import Quickshell.Io

Singleton {
    id: root
    property var session: [0, 0]
    readonly property bool running: session[0] > 0 && Config.notch.enabled && Config.notch.showRecording
    property bool paused
    property int elapsed
    readonly property string elapsedDisplay: {
        const hours = Math.floor(elapsed / 3600);
        const mins = Math.floor((elapsed % 3600) / 60);
        const secs = Math.floor(elapsed % 60).toString().padStart(2, "0");
        return hours > 0 ? `${hours}:${mins.toString().padStart(2, "0")}:${secs}` : `${mins}:${secs}`;
    }
    readonly property string script: Quickshell.shellPath("scripts/record.py")
    function togglePause() {
        control("pause");
    }
    function stopRecording() {
        control("stop");
    }
    function control(action) {
        if (!running || request.running)
            return;
        request.command = ["python3", script, action, String(session[0]), String(session[1])];
        request.running = true;
    }
    Process {
        id: request
        onExited: code => {
            if (code !== 0)
                console.warn("Recorder action failed", code);
            else if (command[2] === "pause" && command[4] === String(root.session[1]))
                root.paused = !root.paused;
        }
    }
    Process {
        running: Config.notch.enabled && Config.notch.showRecording && !!Quickshell.env("CN_GSR")
        command: ["python3", root.script]
        stdout: SplitParser {
            onRead: line => {
                root.session = JSON.parse(line);
                root.elapsed = Math.floor(root.session[2]);
                root.paused = false;
            }
        }
    }
    Timer {
        running: root.running && !root.paused
        interval: 1000
        repeat: true
        onTriggered: root.elapsed++
    }
}
