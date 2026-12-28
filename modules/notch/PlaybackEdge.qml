pragma ComponentBehavior: Bound
import QtQuick
import qs.services

// A narrow strip at the lower edge shares the pill's CAVA stream. Only
// the strip repaints, so the panel and the input mask keep their geometry.
Canvas {
    id: root
    required property bool playing
    readonly property bool live: visible && playing && PowerSaving.animations && Audio.values.length > 0
    property real phase: 0
    property var levels: []
    readonly property color accent: Colours.palette.primary
    height: 18
    opacity: live ? 1 : 0
    Behavior on opacity { NumberAnimation { duration: PowerSaving.animations ? 180 : 0 } }
    onLiveChanged: if (!live)
        levels = []

    Timer {
        interval: PowerSaving.frameMs
        running: root.live
        triggeredOnStart: true
        repeat: true
        onTriggered: {
            const values = Audio.values;
            const next = [];
            let peak = 0;
            for (let i = 0; i < values.length; ++i) {
                const v = Math.min(1, Math.max(0, values[i] || 0));
                const old = root.levels[i] || 0;
                const level = old + (v - old) * (v > old ? 0.55 : 0.22);
                next.push(level);
                peak = Math.max(peak, level);
            }
            if (peak < 0.005 && !root.levels.length)
                return;
            root.levels = peak < 0.005 ? [] : next;
            root.phase = (root.phase + interval * 0.004) % (2 * Math.PI);
            root.requestPaint();
        }
    }
    onPaint: {
        const ctx = getContext("2d");
        ctx.clearRect(0, 0, width, height);
        if (!levels.length || width < 2)
            return;
        const base = 8;
        ctx.beginPath();
        ctx.moveTo(0, base);
        for (let x = 0; x <= width; x += 2) {
            const t = x / width;
            const bin = t * (levels.length - 1);
            const i = Math.floor(bin);
            const amplitude = levels[i] + ((levels[i + 1] ?? levels[i]) - levels[i]) * (bin - i);
            const taper = Math.min(1, x / 24, (width - x) / 24);
            const wave = Math.sin(x * 0.16 - phase) + 0.35 * Math.sin(x * 0.29 + phase);
            ctx.lineTo(x, base + taper * amplitude * (2 + 4 * wave));
        }
        ctx.lineTo(width, base);
        ctx.lineWidth = 4;
        ctx.strokeStyle = Qt.alpha(accent, 0.18);
        ctx.stroke();
        ctx.lineWidth = 1.5;
        ctx.strokeStyle = Qt.alpha(accent, 0.86);
        ctx.stroke();
    }
}
