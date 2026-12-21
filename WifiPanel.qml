// quickshell/modules/panels/WifiPanel.qml
import QtQuick
import QtQuick.Layouts
import QtQuick.Controls
import Quickshell
import Quickshell.Io
import Quickshell.Networking
import "./Model.js" as Model

TuiPanel {
    id: wifiPanelRoot

    onEscaped: cancelPasswordPrompt()
    // de prompt verdwijnt met de focus erin: haal hem terug zodat de pijltjes blijven werken
    onPasswordSsidChanged: if (passwordSsid === "")
        forceActiveFocus()

    buttons: [
        TuiAction {
            visible: wifiPanelRoot.passwordSsid === ""
            text: "Refresh"
            font.pixelSize: Tui.statusSize
            onClicked: wifiPanelRoot.refresh(true)
        },
        TuiAction {
            visible: wifiPanelRoot.passwordSsid !== ""
            text: "Join"
            font.pixelSize: Tui.statusSize
            onClicked: wifiPanelRoot.submitPassword()
        },
        TuiAction {
            visible: wifiPanelRoot.passwordSsid !== ""
            text: "Cancel"
            font.pixelSize: Tui.statusSize
            onClicked: wifiPanelRoot.cancelPasswordPrompt()
        }
    ]

    // State & Networking
    readonly property bool networkManagerAvailable: Networking.backend === NetworkBackendType.NetworkManager
    readonly property var networkDevices: Networking.devices ? Networking.devices.values : []
    readonly property var wifiDevice: findDevice(DeviceType.Wifi)
    readonly property var wifiNetworkObjects: wifiDevice && wifiDevice.networks ? wifiDevice.networks.values : []
    readonly property var connectedWifiNetwork: findConnectedWifiNetwork()
    readonly property var wiredDevice: findDevice(DeviceType.Wired)

    property var wifiNetworks: []
    property bool scanning: false
    property bool wifiStationAvailable: false

    property string dnsProvider: "DHCP"
    property string actionSsid: ""
    property string actionKind: ""
    property string failureSsid: ""
    property string failureReason: ""
    property string passwordSsid: ""
    property string passwordText: ""
    property string identityText: ""

    readonly property bool busy: actionKind !== ""

    readonly property string kind: {
        if (wiredDevice && wiredDevice.connected)
            return "ethernet";
        if (connectedWifiNetwork)
            return "wifi";
        return "disconnected";
    }

    readonly property int signalStrength: connectedWifiNetwork ? Math.round((connectedWifiNetwork.signalStrength || 0) * 100) : -1

    // Functies
    function cancelPasswordPrompt() {
        passwordSsid = "";
        passwordText = "";
        identityText = "";
    }

    function toggleNetwork() {
        if (!networkManagerAvailable)
            return;
        Networking.wifiEnabled = !Networking.wifiEnabled;
        Qt.callLater(function () {
            wifiPanelRoot.refresh(true);
        });
    }

    function findDevice(type) {
        var devices = networkDevices || [];
        var fallback = null;
        for (var i = 0; i < devices.length; i++) {
            var device = devices[i];
            if (!device || device.type !== type)
                continue;
            if (device.connected)
                return device;
            if (!fallback)
                fallback = device;
        }
        return fallback;
    }

    function findConnectedWifiNetwork() {
        var networks = wifiNetworkObjects || [];
        for (var i = 0; i < networks.length; i++) {
            if (networks[i] && networks[i].connected)
                return networks[i];
        }
        return null;
    }

    function syncWifiNetworks() {
        var nets = [];
        var networks = wifiNetworkObjects || [];

        for (var i = 0; i < networks.length; i++) {
            var network = networks[i];
            if (!network)
                continue;
            checkActionCompletion(network);
            var row = Model.wifiRow(network);
            if (row)
                nets.push(row);
        }
        wifiNetworks = Model.sortWifiRows(nets);
        wifiStationAvailable = !!wifiDevice;
        scanning = false;
    }

    function refresh(scanWifi) {
        if (scanWifi === undefined)
            scanWifi = false;
        if (wifiDevice) {
            if (scanWifi) {
                scanning = true;
                setScannerEnabled(false);
                scanRestart.start();
            } else {
                setScannerEnabled(true);
            }
        }
        syncWifiNetworks();
    }

    property var scannerDevice: null
    function setScannerEnabled(enabled) {
        var nextDevice = wifiDevice;
        if (scannerDevice && scannerDevice !== nextDevice)
            scannerDevice.scannerEnabled = false;
        scannerDevice = nextDevice;
        if (scannerDevice)
            scannerDevice.scannerEnabled = enabled;
    }

    Component.onCompleted: refresh(true)
    Component.onDestruction: {
        if (scannerDevice)
            scannerDevice.scannerEnabled = false;
    }

    onWifiDeviceChanged: {
        setScannerEnabled(true);
        syncWifiNetworks();
    }
    onWifiNetworkObjectsChanged: syncWifiNetworks()

    function requiresCredentials(security) {
        return Model.requiresCredentials(security, WifiSecurityType.Open, WifiSecurityType.Owe);
    }

    function openPasswordPrompt(ssid) {
        if (passwordSsid !== ssid) {
            passwordText = "";
            identityText = "";
        }
        passwordSsid = ssid;
    }

    function isEnterprise(security) {
        return security === WifiSecurityType.Wpa2Eap || security === WifiSecurityType.WpaEap;
    }

    function submitPassword() {
        const net = wifiNetworks.find(n => n.ssid === passwordSsid);
        if (!net || passwordText.length === 0)
            return;
        if (!isEnterprise(net.security))
            connectWithPassphrase(passwordSsid, passwordText);
        else if (identityText.length > 0)
            connectEnterprise(passwordSsid, identityText, passwordText);
    }

    function networkForSsid(ssid) {
        var networks = wifiNetworkObjects || [];
        for (var i = 0; i < networks.length; i++) {
            if (networks[i] && networks[i].name === ssid)
                return networks[i];
        }
        return null;
    }

    function runNetworkAction(kind, network, callback) {
        if (actionKind !== "" || !network)
            return;
        var ssid = network.name || "";
        actionSsid = ssid;
        actionKind = kind;
        failureSsid = "";
        failureReason = "";
        callback(network);
        actionTimeout.restart();
    }

    function clearNetworkAction() {
        actionTimeout.stop();
        if (actionKind === "connect")
            passwordSsid = "";
        failureSsid = "";
        failureReason = "";
        actionSsid = "";
        actionKind = "";
        refresh();
    }

    function checkActionCompletion(network) {
        if (!network || actionKind === "" || actionSsid !== (network.name || ""))
            return;
        if (actionKind === "connect" && network.connected)
            clearNetworkAction();
        else if (actionKind === "disconnect" && !network.connected && !network.stateChanging)
            clearNetworkAction();
        else if (actionKind === "forget" && !network.known && !network.stateChanging)
            clearNetworkAction();
    }

    function connectDirectly(ssid) {
        runNetworkAction("connect", networkForSsid(ssid), function (network) {
            network.connect();
        });
    }

    function connectWithPassphrase(ssid, passphrase) {
        runNetworkAction("connect", networkForSsid(ssid), function (network) {
            network.connectWithPsk(passphrase);
        });
    }

    function connectEnterprise(ssid, identity, passphrase) {
        runNetworkAction("connect", networkForSsid(ssid), function (network) {
            enterpriseConnect.secret = passphrase;
            enterpriseConnect.command = ["bash", "-c", Model.enterpriseConnectScript, "nmcli-eap", ssid, identity];
            enterpriseConnect.running = true;
        });
    }

    // stats for the active connection (wifi or ethernet); polled only while the panel is open
    property var linkStats: Model.connectionStats({})
    property var throughput: ({})

    Process {
        id: statsProc
        command: ["bash", "-c", Model.connectionStatsScript, "stats", wifiPanelRoot.kind]
        stdout: StdioCollector {
            onStreamFinished: {
                const kv = Model.parseKeyValue(text);
                wifiPanelRoot.linkStats = Model.connectionStats(kv);
                wifiPanelRoot.throughput = Model.throughputState(wifiPanelRoot.throughput, kv, Date.now() / 1000);
            }
        }
    }

    Timer {
        interval: 2000
        repeat: true
        triggeredOnStart: true
        running: wifiPanelRoot.visible && wifiPanelRoot.kind !== "disconnected"
        onTriggered: statsProc.running = true
        // a stale sample would show a huge spike on reopen
        onRunningChanged: if (!running)
            wifiPanelRoot.throughput = {}
    }

    // last speed test result: ping (ms), down / up (bytes/s), at (Date) or error; kept until the next run
    property var speedTest: ({})

    Process {
        id: speedTestProc
        command: ["bash", "-c", Model.speedTestScript]
        stdout: SplitParser {
            onRead: line => {
                const kv = Model.parseKeyValue(line);
                wifiPanelRoot.speedTest = Object.assign({}, wifiPanelRoot.speedTest, kv);
            }
        }
        onExited: exitCode => {
            if (exitCode === 0)
                wifiPanelRoot.speedTest = Object.assign({}, wifiPanelRoot.speedTest, {
                    at: new Date()
                });
            else if (!wifiPanelRoot.speedTest.error)
                wifiPanelRoot.speedTest = Object.assign({}, wifiPanelRoot.speedTest, {
                    error: "failed"
                });
        }
    }

    Process {
        id: enterpriseConnect
        property string secret: ""
        stdinEnabled: true
        onStarted: {
            write(secret + "\n");
            secret = "";
        }
    }

    function disconnectRow(ssid) {
        var network = networkForSsid(ssid);
        if (network)
            runNetworkAction("disconnect", network, function (net) {
                net.disconnect();
            });
    }

    function forget(net) {
        var network = net ? networkForSsid(net.ssid) : null;
        if (network)
            runNetworkAction("forget", network, function (n) {
                n.forget();
            });
    }

    Timer {
        id: scanRestart
        interval: 100
        repeat: false
        onTriggered: {
            if (wifiPanelRoot.wifiDevice) {
                wifiPanelRoot.setScannerEnabled(true);
                scanDone.start();
            }
        }
    }

    Timer {
        id: scanDone
        interval: 1500
        repeat: false
        onTriggered: wifiPanelRoot.syncWifiNetworks()
    }

    Timer {
        id: actionTimeout
        interval: 30000
        repeat: false
        onTriggered: {
            if (!wifiPanelRoot.actionKind)
                return;
            wifiPanelRoot.failureSsid = wifiPanelRoot.actionSsid;
            wifiPanelRoot.failureReason = "Timing out";
            wifiPanelRoot.actionSsid = "";
            wifiPanelRoot.actionKind = "";
            wifiPanelRoot.refresh();
        }
    }

    // kop zoals macOS: titel en de schakelaar voor wi-fi
    header: TuiHeader {
        title: "Wi-Fi"
        detail: Networking.wifiEnabled ? "On" : "Off"
        hasSwitch: true
        checked: Networking.wifiEnabled
        onToggled: wifiPanelRoot.toggleNetwork()
    }

    // UI Layout
    TuiPane {
        title: wifiPanelRoot.kind === "disconnected" ? "Not Connected" : "Connected"

        TuiLine {
            visible: wifiPanelRoot.kind === "disconnected"
            numbered: false
            selectable: false
            text: Networking.wifiEnabled ? "Choose a network below" : "Wi-Fi is off"
            textColor: Tui.dim
        }

        ColumnLayout {
            visible: wifiPanelRoot.kind !== "disconnected"
            Layout.fillWidth: true
            spacing: 0

            TuiLine {
                id: connLine
                numbered: false
                icon: wifiPanelRoot.kind === "ethernet" ? "ethernet" : wifiPanelRoot.signalStrength >= 67 ? "wifi" : wifiPanelRoot.signalStrength >= 34 ? "wifi-2" : "wifi-1"
                text: wifiPanelRoot.kind === "ethernet" ? "Ethernet" : (wifiPanelRoot.connectedWifiNetwork ? wifiPanelRoot.connectedWifiNetwork.name : "Wi-Fi")
                current: true
                detail: wifiPanelRoot.kind === "wifi" ? wifiPanelRoot.signalStrength + "%" : (wifiPanelRoot.linkStats.link || "")

                TuiAction {
                    visible: wifiPanelRoot.kind === "wifi"
                    text: "Disconnect"
                    onClicked: {
                        if (wifiPanelRoot.connectedWifiNetwork)
                            wifiPanelRoot.disconnectRow(wifiPanelRoot.connectedWifiNetwork.name);
                    }
                }
                TuiAction {
                    enabled: !speedTestProc.running
                    text: speedTestProc.running ? "Testing…" : "Speed Test"
                    onClicked: {
                        wifiPanelRoot.speedTest = {};
                        speedTestProc.running = true;
                    }
                }


            }

            // details klein en gedimd onder de verbinding
            Text {
                Layout.fillWidth: true
                Layout.leftMargin: 8
                Layout.bottomMargin: 4
                text: {
                    const parts = ["IP " + (wifiPanelRoot.linkStats.ip || "—")];
                    if (wifiPanelRoot.kind === "wifi" && wifiPanelRoot.linkStats.link)
                        parts.push(wifiPanelRoot.linkStats.link);
                    if (wifiPanelRoot.throughput.prevSampleTime)
                        parts.push("↓ " + Model.formatBits(wifiPanelRoot.throughput.downloadRate) + "  ↑ " + Model.formatBits(wifiPanelRoot.throughput.uploadRate));
                    // ethernet actief: sterkte van het wi-fi-netwerk dat klaarstaat
                    if (wifiPanelRoot.kind === "ethernet" && wifiPanelRoot.signalStrength >= 0)
                        parts.push("Wi-Fi " + wifiPanelRoot.signalStrength + "%");
                    return parts.join("  ·  ");
                }
                elide: Text.ElideRight
                color: Tui.dim
                font.family: Tui.family
                font.pixelSize: 13
                font.weight: Tui.dimWeight
            }
            Text {
                readonly property string progress: {
                    const t = wifiPanelRoot.speedTest;
                    if (speedTestProc.running)
                        return !t.ping ? "Measuring ping…" : !t.down ? "Measuring download…" : "Measuring upload…";
                    return t.error ? "couldn't reach Cloudflare" : "";
                }
                visible: text !== ""
                Layout.fillWidth: true
                Layout.leftMargin: 8
                Layout.bottomMargin: 4
                text: Model.speedTestSummary(wifiPanelRoot.speedTest) || progress
                elide: Text.ElideRight
                color: wifiPanelRoot.speedTest.error ? Tui.danger : Tui.text
                font.family: Tui.family
                font.pixelSize: 14
            }
        }
    }

    TuiPane {
        title: wifiPanelRoot.scanning ? "Networks · Scanning…" : "Networks · " + wifiPanelRoot.wifiNetworks.length

        Repeater {
            model: wifiPanelRoot.wifiStationAvailable ? wifiPanelRoot.wifiNetworks : []

            delegate: ColumnLayout {
                id: net
                required property var modelData
                required property int index

                readonly property bool isConnected: modelData && modelData.connected
                readonly property bool isKnown: modelData && modelData.known
                readonly property bool requiresCredentials: modelData ? wifiPanelRoot.requiresCredentials(modelData.security) : false
                readonly property bool isEnterprise: modelData ? wifiPanelRoot.isEnterprise(modelData.security) : false
                readonly property bool isPasswordOpen: wifiPanelRoot.passwordSsid !== "" && wifiPanelRoot.passwordSsid === (modelData ? modelData.ssid : "")
                readonly property bool acting: wifiPanelRoot.actionSsid === modelData.ssid

                function join() {
                    if (requiresCredentials && !isKnown)
                        wifiPanelRoot.openPasswordPrompt(modelData.ssid);
                    else
                        wifiPanelRoot.connectDirectly(modelData.ssid);
                }

                Layout.fillWidth: true
                spacing: 0

                // tussen bekende en overige netwerken
                Rectangle {
                    visible: net.index > 0 && Model.wifiSectionTitle(wifiPanelRoot.wifiNetworks, net.index) !== ""
                    Layout.fillWidth: true
                    Layout.leftMargin: 8
                    Layout.rightMargin: 6
                    Layout.topMargin: 4
                    Layout.bottomMargin: 4
                    implicitHeight: 1
                    color: "#1affffff"
                }

                TuiLine {
                    id: netLine
                    icon: net.modelData.signal >= 67 ? "wifi" : net.modelData.signal >= 34 ? "wifi-2" : "wifi-1"
                    text: net.modelData.ssid || "Hidden Network"
                    textColor: net.modelData.ssid ? Tui.text : Tui.dim
                    current: net.isConnected
                    hint: net.isConnected || net.acting ? "" : "connect"
                    detail: net.acting ? ({
                                connect: "Connecting…",
                                disconnect: "Disconnecting…",
                                forget: "Forgetting…"
                            })[wifiPanelRoot.actionKind] || "" : ""
                    onClicked: {
                        if (!net.isConnected && !net.acting)
                            net.join();
                    }

                    TuiAction {
                        visible: net.isConnected
                        text: "Disconnect"
                        onClicked: wifiPanelRoot.disconnectRow(net.modelData.ssid)
                    }
                    TuiAction {
                        visible: !net.isConnected && !net.acting
                        text: "Join"
                        onClicked: net.join()
                    }
                    TuiAction {
                        visible: net.isKnown && !net.isConnected
                        text: "Forget"
                        onClicked: wifiPanelRoot.forget(net.modelData)
                    }

                    // slotje bij beveiligde netwerken, zoals het wi-fi-menu van macOS
                    trailing: Icon {
                        visible: net.requiresCredentials
                        name: "lock"
                        size: 13
                        color: Tui.dim
                    }
                }

                TuiPrompt {
                    visible: net.isPasswordOpen && net.isEnterprise
                    label: "Identity"
                    placeholder: "user@domain"
                    autoFocus: true
                    text: wifiPanelRoot.identityText
                    onTextChanged: wifiPanelRoot.identityText = text
                }
                TuiPrompt {
                    visible: net.isPasswordOpen
                    label: "Password"
                    password: true
                    autoFocus: !net.isEnterprise
                    text: wifiPanelRoot.passwordText
                    onTextChanged: wifiPanelRoot.passwordText = text
                    onAccepted: wifiPanelRoot.submitPassword()
                }
            }
        }

        TuiLine {
            visible: !wifiPanelRoot.wifiStationAvailable || wifiPanelRoot.wifiNetworks.length === 0
            numbered: false
            selectable: false
            text: "No networks found"
            textColor: Tui.dim
        }
    }
}
