// BarState.qml
pragma Singleton
import QtQuick
import Quickshell
import Quickshell.Io
import Quickshell.Hyprland

Singleton {
    id: root
    property bool panelOpen: false
    property string activePanel: "none"
    property real clickX: 0
    property real clickY: 0
    // name of the screen the panel opened on; only that screen's bar shows it
    property string screenName: ""
    // geopend met een klik op een widget: het panel hangt dan aan de bar en de widget wordt onderstreept;
    // anders (sneltoets/IPC, melding) opent het midden op het scherm
    property bool fromBar: false
    // Liquid Glass van het Bedieningspaneel: aan, en de momentopname van het scherm die het glas breekt (gezet door shell.qml)
    property bool glassLiquid: false
    property Item glassBackdrop: null

    // Keep Awake (Bedieningspaneel): houdt idle en slaap tegen zolang dit loopt; hypridle respecteert systemd-inhibit
    property bool keepAwake: false
    Process {
        running: root.keepAwake
        command: ["systemd-inhibit", "--what=idle:sleep", "--who=macmac", "--why=Keep Awake", "sleep", "infinity"]
    }

    // van workspace wisselen sluit het open panel
    Connections {
        target: Hyprland
        function onRawEvent(event) {
            if (event.name === "workspace")
                root.close();
        }
    }

    function toggle(panel, x, y, screen, centered) {
        if (panelOpen && activePanel === panel && screenName === (screen ? screen.name : "")) {
            panelOpen = false;
            activePanel = "none";
        } else {
            clickX = x !== undefined ? x : 0;
            clickY = y !== undefined ? y : 0;
            screenName = screen ? screen.name : "";
            fromBar = !centered;
            activePanel = panel;
            panelOpen = true;
        }
    }

    // qs -p ~/macmac ipc call bar toggle settings
    IpcHandler {
        target: "bar"
        function toggle(panel: string): void {
            root.fromKeys(panel, root.focusedScreen());
        }
    }

    // Liquid Glass bij openen zonder de bar (sneltoets, melding): eerst een verse momentopname van het scherm laten nemen
    // (shell.qml luistert naar grabRequested), pas daarna het panel tonen, zodat het niet in zijn eigen glas staat
    signal grabRequested(string screenName)
    property var _pending: null
    Timer {
        id: openDelay
        interval: 120
        onTriggered: {
            const p = root._pending;
            root._pending = null;
            if (p && !root.panelOpen)
                root.toggle(p.panel, p.s.width / 2, p.s.height / 2, p.s, true);
        }
    }
    function fromKeys(panel, s) {
        if (!panelOpen && Config.glassStyle === "liquid") {
            _pending = {
                panel: panel,
                s: s
            };
            grabRequested(s.name);
            openDelay.restart();
            return;
        }
        toggle(panel, s.width / 2, s.height / 2, s, true);
    }

    function focusedScreen() {
        const m = Hyprland.focusedMonitor;
        return Quickshell.screens.find(x => m && x.name === m.name) || Quickshell.screens[0];
    }

    // opent (sluit nooit) een panel op de gefocuste monitor, bv. vanuit een melding
    function show(panel) {
        const s = focusedScreen();
        if (!(panelOpen && activePanel === panel && screenName === s.name))
            fromKeys(panel, s);
    }

    // wisselt het open panel op dezelfde plek (bv. vanuit Bedieningspaneel naar wi-fi)
    function open(panel) {
        activePanel = panel;
    }

    function close() {
        panelOpen = false;
        activePanel = "none";
    }
}
