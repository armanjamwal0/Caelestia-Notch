pragma Singleton
import QtQuick
import Quickshell
import Quickshell.Io

Singleton {
    id: root
    readonly property string home: Quickshell.env("HOME")
    readonly property string dir: Quickshell.env("XDG_CONFIG_HOME") || home + "/.config"
    readonly property string stateRoot: Quickshell.env("XDG_STATE_HOME") || home + "/.local/state"
    readonly property string state: stateRoot + "/caelestia-notch"
    readonly property var defaults: JSON.parse(base.text())
    property var settings: ({})
    readonly property var notch: Object.assign({}, defaults, settings)
    readonly property bool integrated: notch.mode === "caelestia" || (notch.mode === "auto" && Quickshell.env("CN_CAEL") === "1")
    property var desktop: ({})
    readonly property var entries: {
        const items = desktop.bar?.entries;
        if (!integrated)
            return [];
        return Array.isArray(items) ? items : [
            {
                id: "activeWindow",
                enabled: true
            }
        ];
    }
    readonly property string edge: {
        const pos = desktop.bar?.position ?? "left";
        return typeof pos === "number" ? ["left", "right", "top", "bottom"][pos] : pos.toLowerCase();
    }
    readonly property int thickness: desktop.border?.thickness ?? 10
    readonly property int band: (desktop.bar?.sizes?.innerWidth ?? 40) + 2 * Math.max(8, thickness)
    readonly property var bar: !integrated ? null : ({
            vertical: edge === "left" || edge === "right",
            onLeft: edge === "left",
            onBottom: edge === "bottom",
            insetLeft: edge === "left" ? band : thickness,
            insetRight: edge === "right" ? band : thickness,
            insetTop: edge === "top" ? band : thickness,
            insetBottom: edge === "bottom" ? band : thickness
        })
    function barFor(monitor) {
        if (!bar || !Array.isArray(monitor?.reserved) || monitor.reserved.length !== 4)
            return bar;
        const [left, top, right, bottom] = monitor.reserved;
        return Object.assign({}, bar, {
            insetLeft: left,
            insetTop: top,
            insetRight: right,
            insetBottom: bottom
        });
    }
    FileView {
        id: base
        path: Quickshell.shellPath("config/config.json")
        blockLoading: true
    }
    FileView {
        path: root.dir + "/caelestia-notch/config.json"
        watchChanges: true
        printErrors: false
        onFileChanged: reload()
        onLoaded: {
            try {
                // Validate before swapping the shared settings object.
                const obj = JSON.parse(text());
                if (obj.mode !== undefined && !["standalone", "caelestia", "auto"].includes(obj.mode))
                    throw Error("Invalid mode");
                if (obj.visualiserStyle !== undefined && !["dots", "bars"].includes(obj.visualiserStyle))
                    throw Error("Invalid visualiserStyle");
                if (obj.align !== undefined && !["start", "center", "end"].includes(obj.align))
                    throw Error("Invalid alignment");
                for (const k of Object.keys(obj)) {
                    if (!(k in root.defaults) || typeof obj[k] !== typeof root.defaults[k] || (typeof obj[k] === "number" && obj[k] < 0) || (k === "notifApps" && (!Array.isArray(obj[k]) || !obj[k].every(a => typeof a === "string"))))
                        throw Error("Invalid " + k);
                }
                root.settings = obj;
            } catch (e) {
                console.warn("Keeping previous notch config", e);
            }
        }
    }
    FileView {
        path: root.integrated ? root.dir + "/caelestia/shell.json" : ""
        watchChanges: true
        printErrors: false
        onFileChanged: reload()
        onLoaded: root.applyDesktop(text())
    }
    function applyDesktop(raw) {
        try {
            const next = JSON.parse(raw);
            if (!next || typeof next !== "object" || Array.isArray(next))
                throw Error("Invalid shell configuration");
            const pos = next.bar?.position ?? "left";
            if (!(typeof pos === "string" && ["left", "right", "top", "bottom"].includes(pos.toLowerCase())) &&
                !(Number.isInteger(pos) && pos >= 0 && pos < 4))
                throw Error("Unknown bar position");
            if (next.bar?.entries !== undefined && (!Array.isArray(next.bar.entries) || next.bar.entries.some(e => !e || typeof e.id !== "string")))
                throw Error("Unknown bar entries");
            for (const value of [next.bar?.sizes?.innerWidth, next.border?.thickness, next.appearance?.font?.scale])
                if (value !== undefined && (!Number.isFinite(value) || value < 0))
                    throw Error("Unsupported shell size");
            const family = next.appearance?.font?.family?.sans;
            if (family !== undefined && typeof family !== "string")
                throw Error("Unsupported shell font");
            root.desktop = next;
        } catch (e) {
            console.warn("Keeping previous Caelestia layout", e);
        }
    }
}
