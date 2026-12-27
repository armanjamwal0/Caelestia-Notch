pragma ComponentBehavior: Bound
import QtQuick
import Quickshell.Io
import qs.services

ListView {
    id: root
    required property var player
    property bool opened: false
    readonly property bool available: count > 0
    readonly property string filename: {
        const title = player?.trackTitle?.trim();
        const artist = player?.trackArtist?.trim();
        if (!title || !player?.positionSupported)
            return "";
        return ((artist ? artist + " - " : "") + title).replace(/[\/\\\x00-\x1f]/g, "_") + ".lrc";
    }
    function parse(source) {
        const rows = [];
        for (const line of source.split(/\r?\n/)) {
            const tags = /^((?:\[\d+:\d{2}(?:[.:]\d{1,3})?\])+)(.*)$/.exec(line);
            if (!tags)
                continue;
            const time = /\[(\d+):(\d{2})(?:[.:](\d{1,3}))?\]/g;
            let m;
            while ((m = time.exec(tags[1])) !== null)
                rows.push({
                    at: Number(m[1]) * 60 + Number(m[2]) + Number("0." + (m[3] || "0")),
                    line: tags[2].trim()
                });
        }
        return rows.sort((a, b) => a.at - b.at);
    }
    FileView {
        id: file
        path: root.filename ? Config.dir + "/caelestia-notch/lyrics/" + root.filename : ""
        printErrors: false
        onPathChanged: {
            root.model = [];
            root.opened = false;
        }
        onLoaded: root.model = root.parse(text())
    }
    readonly property int activeLine: {
        if (!visible || !count)
            return -1;
        const now = player?.position ?? 0;
        let lo = 0, hi = count;
        while (lo < hi) {
            const mid = (lo + hi) >> 1;
            if (model[mid].at <= now)
                lo = mid + 1;
            else
                hi = mid;
        }
        return lo - 1;
    }
    currentIndex: activeLine
    visible: opened && available
    implicitHeight: 140
    clip: true
    interactive: false
    preferredHighlightBegin: 56
    preferredHighlightEnd: 84
    highlightRangeMode: ListView.StrictlyEnforceRange
    highlightMoveDuration: PowerSaving.animations ? 220 : 0
    delegate: Text {
        required property var modelData
        required property int index
        width: root.width
        height: 28
        verticalAlignment: Text.AlignVCenter
        textFormat: Text.PlainText
        elide: Text.ElideRight
        text: modelData.line
        font: Tokens.font.label.medium
        color: index === root.activeLine ? Colours.palette.primary : Colours.palette.onSurfaceVariant
        opacity: index === root.activeLine ? 1 : 0.58
    }
}
