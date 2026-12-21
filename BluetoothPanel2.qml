// bar/horizontaal/BluetoothPanel.qml
// Native Quickshell.Bluetooth (BlueZ) - no Rust backend needed
import QtQuick
import QtQuick.Layouts
import QtQml
import Quickshell
import Quickshell.Io
import Quickshell.Bluetooth

TuiPanel {
    id: root

    // ------------------------------------------------------------------
    // State
    // ------------------------------------------------------------------
    readonly property var adapter: Bluetooth.defaultAdapter
    readonly property bool powered: adapter ? adapter.enabled : false

    property var entries: []          // [{ title, kind, devs, base }], één pane per groep
    property int deviceCount: 0
    property int connectedCount: 0
    property string _sig: ""

    property string connectingAddr: ""
    property string failedAddr: ""
    property bool sawConnecting: false
    property int retries: 0

    // ------------------------------------------------------------------
    // Helpers
    // ------------------------------------------------------------------
    function labelOf(d) {
        return String(d.name || d.deviceName || "").trim();
    }

    function isNamed(d) {
        const n = labelOf(d);
        if (n === "")
            return false;
        return !/^([0-9a-f]{2}[-:]){5}[0-9a-f]{2}$/i.test(n);
    }

    function scheduleRebuild() {
        Qt.callLater(root.rebuild);
    }

    function rebuild() {
        const devs = adapter ? adapter.devices.values : [];
        const conn = [], known = [], avail = [];

        for (let i = 0; i < devs.length; i++) {
            const d = devs[i];
            if (!d)
                continue;
            if (d.connected) {
                conn.push(d);
            } else if (isNamed(d)) {
                if (d.paired || d.trusted)
                    known.push(d);
                else
                    avail.push(d);
            }
        }

        const byName = (a, b) => labelOf(a).toLowerCase().localeCompare(labelOf(b).toLowerCase());
        conn.sort(byName);
        known.sort(byName);
        avail.sort(byName);

        const out = [];
        if (powered) {
            let base = 0;
            const add = (title, kind, list) => {
                out.push({
                    title,
                    kind,
                    devs: list,
                    base
                });
                base += list.length;
            };
            if (conn.length || known.length)
                add("devices", "known", conn.concat(known));
            add("nearby", "available", avail);
            connectedCount = conn.length;
            deviceCount = base;
        }

        const sig = out.map(e => e.kind + e.devs.map(d => d.address).join(",")).join("|");
        if (sig !== _sig) {
            _sig = sig;
            entries = out;
        }
    }

    // ------------------------------------------------------------------
    // Scanning — altijd aan zolang het paneel zichtbaar is
    // ------------------------------------------------------------------
    function startScan() {
        if (adapter && powered)
            adapter.discovering = true;
    }

    function stopScan() {
        if (adapter && adapter.discovering)
            adapter.discovering = false;
    }

    function togglePower() {
        if (!adapter)
            return;
        adapter.enabled = !adapter.enabled;
    }

    function connectDevice(d) {
        if (!d || d.connected)
            return;
        failedAddr = "";
        retries = 0;
        sawConnecting = false;
        connectingAddr = d.address;
        connectTimeout.restart();
        if (!d.paired) {
            d.trusted = true;
            d.pair();
        } else {
            if (!d.trusted)
                d.trusted = true;
            d.connect();
        }
    }

    function disconnectDevice(d) {
        if (d)
            d.disconnect();
    }

    function forgetDevice(d) {
        if (d)
            d.forget();
    }

    // ------------------------------------------------------------------
    // Wiring
    // ------------------------------------------------------------------
    Component.onCompleted: {
        rebuild();
        startScan();
    }

    onAdapterChanged: {
        scheduleRebuild();
        startScan();
    }

    onPoweredChanged: {
        scheduleRebuild();
        if (powered)
            startScan();
    }

    onVisibleChanged: {
        if (visible)
            startScan();
        else
            stopScan();
    }

    Connections {
        target: root.adapter ? root.adapter.devices : null
        function onValuesChanged() {
            root.scheduleRebuild();
        }
    }

    Instantiator {
        model: root.adapter ? root.adapter.devices : null
        delegate: Connections {
            required property var modelData
            target: modelData

            function onConnectedChanged() {
                if (modelData.connected && root.connectingAddr === modelData.address) {
                    root.connectingAddr = "";
                    connectTimeout.stop();
                }
                root.scheduleRebuild();
            }

            function onPairedChanged() {
                if (modelData.paired && root.connectingAddr === modelData.address && !modelData.connected) {
                    modelData.trusted = true;
                    modelData.connect();
                }
                root.scheduleRebuild();
            }

            function onStateChanged() {
                if (root.connectingAddr !== modelData.address)
                    return;
                if (modelData.state === BluetoothDeviceState.Connecting) {
                    root.sawConnecting = true;
                } else if (modelData.state === BluetoothDeviceState.Disconnected && root.sawConnecting && !modelData.connected) {
                    root.sawConnecting = false;
                    if (root.retries < 1) {
                        root.retries++;
                        Qt.callLater(function () {
                            modelData.connect();
                        });
                    } else {
                        root.failedAddr = modelData.address;
                        root.connectingAddr = "";
                        connectTimeout.stop();
                        failTimer.restart();
                    }
                }
            }

            function onTrustedChanged() {
                root.scheduleRebuild();
            }
            function onNameChanged() {
                root.scheduleRebuild();
            }
            function onDeviceNameChanged() {
                root.scheduleRebuild();
            }
        }
        onObjectAdded: root.scheduleRebuild()
        onObjectRemoved: root.scheduleRebuild()
    }

    Timer {
        id: connectTimeout
        interval: 20000
        repeat: false
        onTriggered: {
            if (root.connectingAddr !== "") {
                root.failedAddr = root.connectingAddr;
                root.connectingAddr = "";
                failTimer.restart();
            }
        }
    }

    Timer {
        id: failTimer
        interval: 4000
        repeat: false
        onTriggered: root.failedAddr = ""
    }

    // ------------------------------------------------------------------
    // UI
    // ------------------------------------------------------------------
    header: TuiHeader {
        title: "Bluetooth"
        detail: root.powered ? "On" : "Off"
        hasSwitch: !!root.adapter
        checked: root.powered
        onToggled: root.togglePower()
    }

    TuiLine {
        visible: !root.powered
        numbered: false
        selectable: false
        text: root.adapter ? "Bluetooth is off" : "No adapter found"
        textColor: Tui.dim
    }

    Repeater {
        model: root.entries
        delegate: TuiPane {
            id: group
            required property var modelData
            title: modelData.kind === "available" ? "Nearby Devices" + (root.adapter && root.adapter.discovering ? " · Searching…" : "") : "My Devices" + (root.connectedCount > 0 ? " · " + root.connectedCount + " connected" : "")

            Repeater {
                model: group.modelData.devs
                delegate: ColumnLayout {
                    id: device
                    required property var modelData
                    required property int index
                    readonly property var d: modelData
                    readonly property string kind: d && d.connected ? "connected" : group.modelData.kind
                    // d wordt null zodra BlueZ het apparaat weghaalt, nog voor de lijst is herbouwd
                    readonly property bool busy: d ? (root.connectingAddr === d.address || d.state === BluetoothDeviceState.Connecting || d.pairing === true) : false
                    readonly property bool failed: d ? root.failedAddr === d.address : false
                    Layout.fillWidth: true
                    spacing: 0

                    TuiLine {
                        number: String(group.modelData.base + device.index + 1)
                        icon: device.d ? BtIcons.lineIconFor(device.d) : ""
                        text: device.d ? root.labelOf(device.d) : ""
                        current: device.kind === "connected"
                        hint: device.kind === "connected" || device.busy ? "" : (device.kind === "available" ? "pair" : "connect")
                        detail: device.busy ? "Connecting…" : device.failed ? "Failed" : device.d ? (device.kind === "known" && !device.d.connected ? "Not Connected" : device.d.connected ? "Connected" : BtIcons.kindFor(device.d)) : ""
                        detailColor: device.failed && !device.busy ? Tui.danger : Tui.dim
                        onClicked: {
                            if (device.d && !device.d.connected && !device.busy)
                                root.connectDevice(device.d);
                        }
                        TuiAction {
                            visible: device.kind === "connected"
                            text: "Disconnect"
                            onClicked: root.disconnectDevice(device.d)
                        }
                        TuiAction {
                            visible: device.kind !== "connected" && !device.busy
                            text: device.kind === "available" ? "pair" : "connect"
                            onClicked: root.connectDevice(device.d)
                        }
                        TuiAction {
                            visible: device.kind === "known"
                            text: "Forget"
                            onClicked: root.forgetDevice(device.d)
                        }
                    }

                    // batterij van een verbonden apparaat
                    RowLayout {
                        visible: device.kind === "connected" && device.d && device.d.batteryAvailable
                        Layout.fillWidth: true
                        Layout.leftMargin: 68
                        Layout.rightMargin: 8
                        Layout.preferredHeight: 22
                        spacing: 10
                        Text {
                            text: "Battery"
                            color: Tui.dim
                            font.family: Tui.family
                            font.pixelSize: 13
                            font.weight: Tui.dimWeight
                        }
                        TuiMeter {
                            interactive: false
                            color: device.d && device.d.battery < 0.2 ? Tui.danger : Tui.on
                            value: device.d ? device.d.battery * 100 : 0
                        }
                        Text {
                            text: device.d ? Math.round(device.d.battery * 100) + "%" : ""
                            color: Tui.dim
                            font.family: Tui.family
                            font.pixelSize: 13
                            font.weight: Tui.dimWeight
                        }
                    }
                }
            }
            TuiLine {
                visible: group.modelData.kind === "available" && group.modelData.devs.length === 0
                numbered: false
                selectable: false
                text: root.adapter && root.adapter.discovering ? "Searching for devices…" : "No devices found"
                textColor: Tui.dim
            }
        }
    }
}
