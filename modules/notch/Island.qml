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
    property bool preview: false
    readonly property bool interactive: controlsOpen && !preview
    readonly property bool panelVisible: panel.visible
    onControlModeChanged: if (controlMode < 0)
        preview = false
    function choose(mode) {
        preview = false;
        controlMode = mode;
    }
    function showControls(mode) {
        const wasPinned = interactive;
        preview = false;
        if (mode === -1 && !Config.notch.showTimer) {
            controlMode = controlMode === 5 && wasPinned ? -1 : 5;
            return;
        }
        if ((mode === 6 && controlMode === 6) || (mode === -1 && controlsOpen && controlMode < 2) || (mode === 2 && mediaOpen))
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
        x: (root.panelVisible ? Math.min(root.bodyX, panel.fullX) : root.bodyX) - 48
        width: (root.panelVisible ? Math.max(root.bodyX + root.span, panel.fullX + panel.fullWidth) : root.bodyX + root.span) - x + 48
        clip: true
        y: area.y
        height: (root.panelVisible ? panel.y + panel.layoutHeight - y : root.bodyHeight) + 32
        layer.enabled: visible && !PowerSaving.onBattery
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
            group: root.panelVisible ? blobs : null
            visible: root.panelVisible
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
    PlaybackEdge {
        id: wave
        x: (root.panelVisible ? panel.x : root.bodyX) + 28
        y: (root.panelVisible ? panel.y + panel.height : root.bodyY + root.bodyHeight) - 9
        width: Math.max(0, (root.panelVisible ? panel.width : root.span) - 56)
        visible: root.active && n.inBarProg < 0.001
        playing: n.listen && n.offsetScale < 0.001
    }
    // Mirror actual progress along the island edge. Music keeps its
    // waveform when both activities run and the file retains its own bar.
    Rectangle {
        id: transferEdge
        visible: n.downloadBubble.shown && !wave.live && root.active
        x: wave.x
        y: wave.y + 7
        width: wave.width
        height: 3
        radius: 1.5
        color: Qt.alpha(Colours.palette.primary, 0.22)
        readonly property real fraction: n.download.progress ?? -1
        Rectangle {
            height: parent.height
            width: parent.width * (transferEdge.fraction < 0 ? 1 : Math.min(1, transferEdge.fraction))
            radius: parent.radius
            color: Colours.palette.primary
            opacity: transferEdge.fraction < 0 ? 0.45 : 1
            Behavior on width {
                enabled: PowerSaving.animations && transferEdge.fraction >= 0 && panel.reveal % 1 === 0
                NumberAnimation { duration: 260; easing.type: Easing.OutCubic }
            }
        }
    }
    // The upper lip belongs to Caelestia. Hover elsewhere on the central
    // pill for a passive preview that never grabs the keyboard.
    Item {
        id: center
        x: area.x + n.x
        y: root.bodyY + (edge.enabledHere ? root.bodyHeight / 4 : 0)
        width: n.width
        height: root.bodyHeight + root.bodyY - y
        readonly property bool hovered: over.hovered && over.point.position.x >= root.leftExt
            && over.point.position.x <= root.leftExt + width
            && (!edge.enabledHere || over.point.position.y > edge.height / 4)
        Timer {
            interval: Math.max(350, Config.notch.hoverExpandDelay)
            running: Config.notch.hoverHome && center.hovered && root.acceptsInput && !root.controlsOpen
                && !root.panelVisible && !n.fullscreen && !n.shelfDropping && !Shelf.draggingOut && !n.activityShown && !Shelf.peek
            onTriggered: {
                root.preview = true;
                root.controlMode = 5;
            }
        }
        Timer {
            interval: Math.max(150, Config.notch.collapseDelay)
            running: root.preview && !over.hovered && !overPanel.hovered && !Shelf.draggingOut
            onTriggered: root.controlMode = -1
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
            enabled: !n.fullscreen && root.acceptsInput && !n.shelfDropping && !Shelf.draggingOut
            onHoveredChanged: if (!hovered && enabled && edge.fallback && !root.controlsOpen)
                probe.restart()
        }
        // Dwell on the upper lip also works without reaching the screen edge.
        Timer {
            interval: 240
            running: edge.enabledHere && !root.controlsOpen && over.hovered && over.point.position.y <= edge.height / 4 && !n.screenState.dashboard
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
        // Keep layout and blur textures at their final size. Only the clip
        // and the surface follow the reveal, including when it reverses.
        readonly property real fullX: Math.round(Math.max(area.x, Math.min(area.x + area.width - fullWidth, root.bodyX + (root.span - fullWidth) / 2)))
        property real reveal: root.controlsOpen ? 1 : 0
        readonly property real spread: 1 - (1 - reveal) * (1 - reveal)
        x: root.bodyX + (fullX - root.bodyX) * spread
        y: Math.ceil(root.bodyY + root.bodyHeight)
        property int displayedMode: 5
        readonly property bool timing: displayedMode === 0 || displayedMode === 1
        Connections {
            target: root
            function onControlModeChanged() {
                if (root.controlMode >= 0)
                    panel.displayedMode = root.controlMode;
            }
        }
        property real fullWidth: Math.min(timing && Config.notch.showTimer ? 360 : 540, area.width)
        width: root.span + (fullWidth - root.span) * spread
        readonly property real fullHeight: content.y + (timing ? 376 : Math.max(222, content.implicitHeight)) + Tokens.padding.large
        property real layoutHeight: fullHeight
        height: layoutHeight * reveal
        opacity: Math.min(1, reveal * 2)
        visible: root.active && (root.controlsOpen || height > 0.5)
        enabled: root.controlsOpen
        clip: true
        focus: root.interactive
        HoverHandler { id: overPanel }
        Behavior on reveal {
            enabled: PowerSaving.animations
            NumberAnimation {
                duration: root.controlsOpen ? 330 : 250
                easing.type: Easing.BezierSpline
                easing.bezierCurve: root.controlsOpen ? [0.22, 0.08, 0.20, 1, 1, 1] : [0.36, 0, 0.24, 1, 1, 1]
            }
        }
        Behavior on layoutHeight {
            enabled: panel.reveal === 1 && root.controlsOpen
            NumberAnimation { duration: PowerSaving.animations ? 260 : 0; easing.type: Easing.OutCubic }
        }
        Behavior on fullWidth {
            enabled: panel.reveal === 1 && root.controlsOpen
            NumberAnimation { duration: PowerSaving.animations ? 220 : 0; easing.type: Easing.OutCubic }
        }
        Keys.onEscapePressed: root.controlMode = -1
        Loader {
            anchors.horizontalCenter: parent.horizontalCenter
            width: panel.fullWidth
            height: panel.layoutHeight
            opacity: panel.reveal
            active: panel.visible && Config.notch.showMusic && !!Players.recentPlayer
            sourceComponent: AlbumBackdrop {
                artwork: Players.artwork
            }
        }
        PanelTabs {
            id: tabs
            anchors.horizontalCenter: parent.horizontalCenter
            y: Tokens.padding.medium
            width: panel.fullWidth - 2 * Tokens.padding.large
            mode: panel.displayedMode
            pinned: root.interactive
            onTogglePin: root.preview = !root.preview
            onChosen: mode => root.choose(mode)
        }
        Rectangle {
            y: tabs.y + tabs.height + 8
            x: tabs.x
            width: tabs.width
            height: 1
            color: Qt.alpha(Colours.palette.outlineVariant, 0.6)
        }
        Loader {
            id: content
            anchors.horizontalCenter: parent.horizontalCenter
            y: tabs.y + tabs.height + 20
            width: panel.timing ? Math.min(tabs.width, 308) : tabs.width
            height: panel.timing ? 376 : Math.max(222, implicitHeight)
            active: panel.visible
            focus: true
            // Leave the panel opaque across tab switches. A full fade from
            // zero exposed the background for a frame on each shelf change.
            onLoaded: slideIn.restart()
            NumberAnimation {
                id: slideIn
                target: slide
                property: "y"
                from: 5
                to: 0
                duration: PowerSaving.animations ? 160 : 0
                easing.type: Easing.OutCubic
            }
            transform: Translate { id: slide }
            sourceComponent: panel.displayedMode === 5 ? home : panel.displayedMode === 6 ? transfers : panel.timing ? (Config.notch.showTimer ? clocks : stopwatch) : panel.displayedMode === 2 ? (Players.recentPlayer ? media : emptyMusic) : panel.displayedMode === 3 ? files : devices
        }
        Component {
            id: home
            HomePane { onChosen: mode => root.choose(mode) }
        }
        Component {
            id: transfers
            DownloadsPane {}
        }
        Component {
            id: media
            MediaPane { player: Players.recentPlayer }
        }
        Component {
            id: emptyMusic
            Text {
                verticalAlignment: Text.AlignVCenter
                horizontalAlignment: Text.AlignHCenter
                topPadding: 36
                bottomPadding: 36
                text: qsTr("Play media to see controls here")
                font: Tokens.font.label.medium
                color: Colours.palette.onSurfaceVariant
            }
        }
        Component {
            id: files
            FilesPane {}
        }
        Component {
            id: devices
            DevicesPane {}
        }
        Component {
            id: stopwatch
            StopwatchView {}
        }
        Component {
            id: clocks
            TimerPane {
                mode: panel.displayedMode
                onSwitchMode: index => root.controlMode = index
            }
        }
    }
}
