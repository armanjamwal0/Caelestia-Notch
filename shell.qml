pragma ComponentBehavior: Bound
import QtQuick
import Quickshell
import Quickshell.Io
import Quickshell.Hyprland
import Quickshell.Wayland
import qs.services
import qs.modules.notch
import NotchCore

ShellRoot {
    IpcHandler {
        target: "notch"
        function timer(seconds: int): void {
            if (seconds > 0)
                CountdownTimer.start(seconds);
        }
        function toggleTimer(): void {
            CountdownTimer.toggle();
        }
        function resetTimer(): void {
            CountdownTimer.reset();
        }
        function stopwatch(): void {
            Stopwatch.toggle();
        }
        function lap(): void {
            Stopwatch.lap();
        }
        function resetStopwatch(): void {
            Stopwatch.reset();
        }
        function status(): string {
            return JSON.stringify({
                activity: NotchIsland.activity,
                timer: CountdownTimer.active,
                stopwatch: Stopwatch.active,
                downloads: Transfers.count,
                shelf: Shelf.count,
                visualiser: {
                    style: Audio.style,
                    available: Audio.available,
                    receiving: Audio.values.length > 0,
                    playing: Players.recentPlayer?.isPlaying === true,
                    onBattery: PowerSaving.onBattery,
                    batteryEnabled: Config.notch.notchVisualiserOnBattery,
                    powerSaver: PowerSaving.pauseVisualisers
                },
                mode: Config.integrated ? "caelestia" : "standalone",
                enabled: Config.notch.enabled
            });
        }
        function reload(): void {
            Quickshell.reload(false);
        }
        function quit(): void {
            Qt.quit();
        }
    }
    Variants {
        model: Quickshell.screens
        PanelWindow {
            id: win
            required property var modelData
            screen: modelData
            color: "transparent"
            anchors {
                top: true
                left: true
                right: true
            }
            exclusionMode: ExclusionMode.Ignore
            WlrLayershell.namespace: "caelestia-notch"
            WlrLayershell.layer: island.fullscreenShelf ? WlrLayer.Overlay : WlrLayer.Top
            WlrLayershell.keyboardFocus: island.interactive ? WlrKeyboardFocus.OnDemand : WlrKeyboardFocus.None
            // Hyprland clears this grab on an outside click. Release it during
            // outbound file drags so other applications can receive the drop.
            HyprlandFocusGrab {
                windows: [win]
                active: island.interactive && !Shelf.draggingOut
                onCleared: {
                    if (island.interactive && !Shelf.draggingOut)
                        island.controlMode = -1;
                }
            }
            implicitHeight: island.panelVisible ? island.controls.y + Math.max(468, island.controls.fullHeight, island.controls.height) + 12 : Math.ceil(island.insetTop + Math.max(1, island.bodyHeight) + 32)
            // Inscribe a capsule in the visible surface. Shadows, shoulders and the rest
            // of this layer surface pass through to the window underneath.
            readonly property int diameter: island.acceptsInput ? Math.max(0, Math.floor(Math.min(island.span, island.bodyHeight)) - 2) : 0
            readonly property int startX: Math.ceil(island.bodyX) + 1
            readonly property int endX: Math.floor(island.bodyX + island.span) - 1
            readonly property int startY: Math.ceil(island.bodyY) + 1
            mask: Region {
                // Include the straight edges of the panel in the grab, keeping
                // the transparent corners outside the input area.
                Region {
                    x: island.controls.x + 24
                    y: island.controls.y
                    width: island.controlsOpen ? island.controls.width - 48 : 0
                    height: island.controlsOpen ? island.controls.height : 0
                }
                Region {
                    x: island.controls.x
                    y: island.controls.y + 24
                    width: island.controlsOpen ? island.controls.width : 0
                    height: island.controlsOpen ? Math.max(0, island.controls.height - 48) : 0
                }
                Region {
                    x: island.controls.x + 8
                    y: island.controls.y + 8
                    width: island.controlsOpen ? island.controls.width - 16 : 0
                    height: island.controlsOpen ? Math.max(0, island.controls.height - 16) : 0
                }
                x: win.startX + Math.floor(win.diameter / 2)
                y: win.startY
                width: Math.max(0, win.endX - win.startX - win.diameter)
                height: win.diameter
                Region {
                    shape: RegionShape.Ellipse
                    x: win.startX
                    y: win.startY
                    width: win.diameter
                    height: win.diameter
                }
                Region {
                    shape: RegionShape.Ellipse
                    x: win.endX - win.diameter
                    y: win.startY
                    width: win.diameter
                    height: win.diameter
                }
            }
            Island {
                id: island
                anchors.fill: parent
                screen: win.screen
            }
        }
    }
}
