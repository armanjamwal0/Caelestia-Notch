pragma Singleton
import Quickshell
import Quickshell.Services.UPower

Singleton {
    readonly property bool onBattery: UPower.onBattery
    readonly property bool pauseVisualisers: PowerProfiles.profile === PowerProfile.PowerSaver
    readonly property bool animations: !pauseVisualisers
    readonly property int fps: !animations ? 10 : onBattery ? 15 : 30
    readonly property int frameMs: Math.round(1000 / fps)
}
