pragma Singleton
import Quickshell
import Quickshell.Io

Singleton {
    id: root
    property var screens: ({})
    property bool available: !!Quickshell.env("CN_CAVA")
    property var values: []
    function getStreamName(stream) {
        return stream.properties["application.name"] || stream.description || stream.name;
    }
    function request(name, enabled) {
        const next = Object.assign({}, screens);
        if (enabled)
            next[name] = true;
        else
            delete next[name];
        screens = next;
    }
    Process {
        running: Object.keys(root.screens).length > 0 && root.available
        command: ["cava", "-p", Quickshell.shellPath("config/cava.conf")]
        stdout: SplitParser {
            onRead: line => root.values = line.split(";").filter(v => v.length).map(v => Number(v) / 100)
        }
        onExited: code => {
            if (code > 0 && code !== 15) {
                root.available = false;
                console.warn("CAVA exited", code);
            }
        }
    }
}
