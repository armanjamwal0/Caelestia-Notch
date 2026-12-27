pragma Singleton
pragma ComponentBehavior: Bound
import QtQuick
import Quickshell
import Quickshell.Bluetooth
import Quickshell.Services.UPower

Singleton {
    id: root
    property bool ready: false
    property var pending: []
    property var current: null
    readonly property bool shown: !!current
    readonly property bool battery: current?.kind === "battery"
    readonly property string label: current?.label ?? ""
    readonly property real level: current?.level ?? -1
    readonly property string icon: current?.icon ?? ""

    // Establish a baseline before reporting transitions from UPower and BlueZ.
    Timer {
        running: true
        interval: 1800
        onTriggered: root.ready = true
    }
    function enqueue(event) {
        if (!Config.notch.enabled)
            return;
        if (!current || current.key === event.key) {
            current = event;
            expiry.restart();
        } else {
            pending = pending.filter(e => e.key !== event.key).concat([event]).slice(-6);
        }
    }
    function power(unplugged, fraction) {
        if (!Config.notch.showBattery || !Number.isFinite(fraction) || fraction < 0 || fraction > 1)
            return;
        enqueue({key: "power", kind: "battery", level: fraction,
            label: unplugged ? qsTr("Unplugged") : qsTr("Plugged in"),
            icon: unplugged ? "power_off" : "bolt"});
    }
    function connected(device) {
        if (!Config.notch.showBluetooth)
            return;
        enqueue({key: device.address, kind: "bluetooth", level: -1,
            label: device.name || device.deviceName || qsTr("Bluetooth connected"),
            icon: "bluetooth_connected"});
    }
    Timer {
        id: expiry
        interval: Config.notch.deviceDuration
        onTriggered: {
            root.current = root.pending[0] ?? null;
            root.pending = root.pending.slice(1);
            if (root.current)
                restart();
        }
    }
    Connections {
        target: UPower
        function onOnBatteryChanged() {
            const battery = UPower.displayDevice;
            if (root.ready && battery?.ready && battery.isLaptopBattery)
                root.power(UPower.onBattery, battery.percentage);
        }
    }
    Instantiator {
        model: Bluetooth.devices
        delegate: QtObject {
            required property BluetoothDevice modelData
            property bool initialized: false
            property bool linked: modelData?.connected ?? false
            Component.onCompleted: {
                initialized = true;
                if (root.ready && linked)
                    root.connected(modelData);
            }
            onLinkedChanged: if (root.ready && initialized && linked)
                root.connected(modelData)
        }
    }
}
