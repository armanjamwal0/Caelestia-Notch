pragma ComponentBehavior: Bound
import QtQuick
import QtQuick.Effects
import Quickshell
import Quickshell.Io
import NotchCore
import qs.components
import qs.services

Item {
    id: root
    required property ShellScreen screen
    readonly property real insetTop: n.barRef?.insetTop ?? 0
    readonly property real leftExt: Math.max(0, ...[n.downloadBubble, n.recordingBubble, n.shelfBubble].map(b => b.visible ? -b.x * b.prog : 0))
    readonly property real rightExt: Math.max(0, ...[n.timerBubble, n.stopwatchBubble, n.pluginBubbles].map(b => b.visible ? (b.x + b.width - n.width) * b.prog : 0))
    readonly property real bodyX: area.x + n.x - leftExt
    readonly property real bodyY: area.y + n.bgY
    readonly property real span: n.width + leftExt + rightExt
    readonly property real bodyHeight: n.height
    readonly property bool fullscreenShelf: n.fullscreen && n.shelfCalled
    readonly property bool active: n.visible && (!n.fullscreen || fullscreenShelf)
    readonly property bool acceptsInput: active && !n.screenState.dashboard
    readonly property bool shelfShown: n.shelfShown
    readonly property real pillCenter: area.x + n.x + n.width / 2
    readonly property bool mediaOpen: controlMode === 2
    readonly property bool mediaAvailable: n.hasRecent && (n.trackActive || (n.musicShown && n.persistent))
    onMediaAvailableChanged: if (!mediaAvailable && mediaOpen)
        controlMode = -1
    property int controlMode: -1
    readonly property bool controlsOpen: controlMode >= 0 && active
    readonly property alias controls: panel
    function showControls(mode) {
        if ((mode === -1 && controlsOpen && !mediaOpen) || (mode === 2 && mediaOpen))
            controlMode = -1;
        else
            controlMode = mode >= 0 ? mode : (!CountdownTimer.active && Stopwatch.active ? 1 : 0);
    }
    Connections {
        target: n
        function onShouldBeActiveChanged() {
            if (!n.shouldBeActive)
                root.controlMode = -1;
        }
    }
    Item {
        id: background
        visible: root.active && n.inBarProg < 0.999
        x: (root.controlsOpen ? Math.min(root.bodyX, panel.x) : root.bodyX) - 48
        width: (root.controlsOpen ? Math.max(root.bodyX + root.span, panel.x + panel.width) : root.bodyX + root.span) - x + 48
        clip: true
        y: area.y
        height: (root.controlsOpen ? panel.y + panel.height - y : root.bodyHeight) + 32
        layer.enabled: !PowerSaving.onBattery
        layer.effect: MultiEffect {
            shadowEnabled: true
            blurMax: 15
            shadowColor: Qt.alpha("black", 0.7)
        }
        property color surface: Colours.palette.surface
        Behavior on surface {
            CAnim {}
        }
        BlobGroup {
            id: blobs
            color: background.surface
            smoothing: 20
        }
        BlobRect {
            group: blobs
            x: root.bodyX - background.x
            y: n.bgY
            width: root.span
            height: root.bodyHeight
            radius: 28
            deformScale: 0.00001
        }
        BlobRect {
            group: root.controlsOpen ? blobs : null
            visible: root.controlsOpen
            x: panel.x - background.x
            y: panel.y - background.y - 8
            width: panel.width
            height: panel.height + 8
            radius: 24
            deformScale: 0.00001
        }
        BlobRect {
            group: blobs
            width: parent.width
            height: 50
            y: -50
            radius: 0
        }
    }
    Item {
        id: area
        x: n.barRef?.insetLeft ?? 0
        y: root.insetTop
        width: root.width - x - (n.barRef?.insetRight ?? 0)
        height: root.height - y
        Wrapper {
            id: n
            onControlsRequested: mode => root.showControls(mode)
            screen: root.screen
            morph: root.controlsOpen || emptyWorkspace || !Config.bar || Config.bar.onBottom || barActiveWindowShown ? 1 : 0
            Behavior on morph {
                Anim {
                    type: Anim.DefaultEffects
                }
            }
        }
    }
    // Crossing the top border opens Caelestia's own dashboard. Release the
    // mask before the pointer travels back down through the island.
    Item {
        id: edge
        x: root.bodyX
        y: root.bodyY
        width: root.span
        height: root.bodyHeight
        readonly property bool enabledHere: Config.integrated && Config.desktop.dashboard?.enabled !== false && Config.desktop.dashboard?.showOnHover !== false
        readonly property bool fallback: enabledHere && !Bridge.screens[root.screen?.name]
        onFallbackChanged: if (!fallback)
            n.dashboardOpen = false

        HoverHandler {
            id: over
            enabled: edge.enabledHere && !n.fullscreen && root.acceptsInput && !root.controlsOpen && !n.shelfDropping && !Shelf.draggingOut
            onHoveredChanged: if (!hovered && enabled && edge.fallback)
                probe.restart()
        }
        // Dwell on the upper lip also works without reaching the screen edge.
        Timer {
            interval: 240
            running: over.hovered && over.point.position.y <= edge.height / 4 && !n.screenState.dashboard
            onTriggered: {
                Bridge.open("dashboard");
                if (edge.fallback)
                    probe.restart();
            }
        }
        Timer {
            id: probe
            interval: n.dashboardOpen ? 350 : 100
            onTriggered: if (edge.fallback && !query.running)
                query.running = true
        }
        Process {
            id: query
            command: ["qs", "ipc", "-c", "caelestia", "call", "drawers", "isOpen", "dashboard"]
            stdout: StdioCollector {
                onStreamFinished: {
                    n.dashboardOpen = edge.fallback && text.trim() === "1";
                    if (n.dashboardOpen)
                        probe.restart();
                }
            }
        }
    }

    DropArea {
        x: root.bodyX
        y: root.bodyY
        width: root.span
        height: root.bodyHeight
        enabled: root.active && !Shelf.draggingOut
        onEntered: drag => {
            if (drag.hasUrls)
                n.fileDragNear = true;
        }
        onExited: n.fileDragNear = false
        onDropped: drop => {
            if (drop.hasUrls) {
                Shelf.add(drop.urls);
                drop.accept(Qt.CopyAction);
            }
            n.fileDragNear = false;
        }
    }

    Item {
        id: panel
        x: Math.round(Math.max(area.x, Math.min(area.x + area.width - width, root.bodyX + (root.span - width) / 2)))
        y: Math.ceil(root.bodyY + root.bodyHeight)
        width: Math.min(340, area.width)
        height: root.mediaOpen ? content.implicitHeight + 2 * Tokens.padding.large : 408
        visible: root.controlsOpen
        focus: visible
        Keys.onEscapePressed: root.controlMode = -1
        Component {
            id: media
            MediaPane {
                player: Players.recentPlayer
                onCloseRequested: root.controlMode = -1
            }
        }
        Loader {
            id: content
            anchors.fill: parent
            anchors.margins: Tokens.padding.large
            active: root.controlsOpen
            focus: true
            sourceComponent: root.mediaOpen ? media : clocks
        }
        Component {
            id: clocks
            TimerPane {
                mode: root.controlMode
                onSwitchMode: index => root.controlMode = index
                onCloseRequested: root.controlMode = -1
            }
        }
    }
}
