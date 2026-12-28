pragma Singleton
import QtQuick
import Quickshell
import Quickshell.Io
import NotchCore

Singleton {
    id: root
    readonly property bool watching: Downloads.enabled && Quickshell.env("CN_TRANSFER_WATCH") === "1"
    readonly property string helper: Quickshell.shellPath("scripts/transfers.py")
    property var extra: []
    property var metadata: ({})
    readonly property var pending: Downloads.active.filter(d => d.kind === "browser" && d.id.endsWith(".crdownload")).map(d => d.id.slice(5))
    readonly property string lookupKey: watching && Config.notch.browserDownloadSizes ? JSON.stringify(pending) : "[]"
    readonly property var active: {
        const browser = root.watching ? root.extra.filter(job => job.kind === "browser" && job.target) : [];
        const rows = Array.from(Downloads.active).filter(item => {
            if (!item.id.endsWith(".crdownload"))
                return true;
            const path = item.id.slice(5, -11);
            return !browser.some(job => job.target === path || (/^Unconfirmed [0-9]+$/.test(item.name)
                && job.target.slice(0, job.target.lastIndexOf("/")) === path.slice(0, path.lastIndexOf("/"))));
        }).map(item => {
            const meta = root.metadata[item.id];
            if (!meta || !Config.notch.browserDownloadSizes)
                return item;
            const row = Object.assign({}, item, {name: meta.name || item.name});
            if (meta.total > 0 && meta.total >= item.done && !item.total) {
                row.total = meta.total;
                row.progress = item.done / meta.total;
            }
            return row;
        });
        if (root.watching)
            for (const job of root.extra.concat(Downloads.packages))
                if (!rows.some(d => d.id === job.id))
                    rows.push(job);
        return rows;
    }
    readonly property bool browserActive: active.some(item => item.kind === "browser")
    readonly property var nonBrowser: active.reduce((best, item) =>
        item.kind !== "browser" && (!best.id || item.progress > best.progress) ? item : best, ({}))
    readonly property int count: active.length
    readonly property bool busy: count > 0
    readonly property var primary: active.reduce((best, item) => item.progress > best.progress ? item : best, active[0] ?? ({}))

    Process {
        running: root.watching
        command: ["python3", "-S", root.helper]
        stdout: SplitParser {
            onRead: data => root.extra = JSON.parse(data)
        }
        onExited: code => {
            root.extra = [];
            if (root.watching)
                console.warn("Terminal and package observer stopped", code);
        }
    }

    // Retry briefly while Chromium commits a new record. Never query on
    // every byte update and never retain metadata after a transfer ends.
    onLookupKeyChanged: {
        root.metadata = {};
        lookup.attempt = 0;
        retry.stop();
        if (lookupKey !== "[]")
            retry.restart();
    }
    Timer {
        id: retry
        interval: lookup.attempt === 0 ? 180 : 1600
        onTriggered: {
            if (lookup.running)
                return;
            lookup.key = root.lookupKey;
            if (lookup.key === "[]")
                return;
            lookup.command = ["python3", "-S", root.helper, ...root.pending];
            lookup.running = true;
        }
    }
    Process {
        id: lookup
        property string key
        property int attempt: 0
        stdout: SplitParser {
            onRead: data => {
                if (lookup.key === root.lookupKey)
                    root.metadata = JSON.parse(data);
            }
        }
        onExited: code => {
            if (code !== 0)
                console.warn("Browser size lookup failed", code);
            if (root.lookupKey === "[]")
                return;
            if (key !== root.lookupKey || (++attempt < 4 && root.pending.some(p => !root.metadata["file:" + p]?.total)))
                retry.restart();
        }
    }
}
