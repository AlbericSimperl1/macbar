// PowerPanel.qml - uptime, energieprofiel, sessie (vergrendel, slaap, uitloggen) en systeem (herstart, afsluiten).
// Afsluiten vraagt een tweede keer, met een aftelbalk.
import QtQuick
import QtQuick.Layouts
import Quickshell
import Quickshell.Io

TuiPanel {
    id: powerPanelRoot

    property string currentProfile: "balanced"
    property string uptime: ""
    property bool confirming: false
    property int countdown: 0
    readonly property int confirmSecs: 10

    // Haalt de initiële status op
    Process {
        id: profileProcess
        command: ["powerprofilesctl", "get"]
        running: true
        stdout: SplitParser {
            onRead: line => {
                if (line.trim() !== "")
                    powerPanelRoot.currentProfile = line.trim();
            }
        }
    }

    function setProfile(profile) {
        Quickshell.execDetached(["powerprofilesctl", "set", profile]);
        currentProfile = profile;
    }

    // "4u 12m" of "2d 3u" uit /proc/uptime
    Process {
        id: uptimeProc
        command: ["cat", "/proc/uptime"]
        stdout: StdioCollector {
            onStreamFinished: {
                const s = Math.floor(parseFloat(text));
                if (isNaN(s))
                    return;
                const d = Math.floor(s / 86400), h = Math.floor(s % 86400 / 3600), m = Math.floor(s % 3600 / 60);
                powerPanelRoot.uptime = d > 0 ? d + "d " + h + "h" : h > 0 ? h + "h " + m + "m" : m + "m";
            }
        }
    }
    Timer {
        interval: 60000
        repeat: true
        triggeredOnStart: true
        running: powerPanelRoot.visible
        onTriggered: uptimeProc.running = true
    }

    onVisibleChanged: confirming = false

    function shutdown() {
        if (!confirming) {
            countdown = confirmSecs;
            confirming = true;
            return;
        }
        Quickshell.execDetached(["systemctl", "poweroff"]);
    }
    Timer {
        interval: 1000
        repeat: true
        running: powerPanelRoot.confirming
        onTriggered: {
            powerPanelRoot.countdown--;
            if (powerPanelRoot.countdown <= 0)
                powerPanelRoot.confirming = false;
        }
    }

    header: TuiHeader {
        title: "Power"
        detail: powerPanelRoot.uptime !== "" ? "Up " + powerPanelRoot.uptime : ""
    }

    TuiPane {
        title: "Energy Mode"

        TuiTabs {
            Layout.leftMargin: 8
            Layout.topMargin: 2
            Layout.bottomMargin: 2
            model: [
                {
                    key: "power-saver",
                    label: "Low Power"
                },
                {
                    key: "balanced",
                    label: "Automatic"
                },
                {
                    key: "performance",
                    label: "High Power"
                }
            ]
            current: powerPanelRoot.currentProfile
            onPicked: k => powerPanelRoot.setProfile(k)
        }
    }

    TuiPane {
        title: "Session"

        Repeater {
            model: [
                {
                    name: "Lock Screen",
                    icon: "lock",
                    key: "l",
                    cmd: ["sh", "-c", "~/.config/hypr/scripts/lock.sh"]
                },
                {
                    name: "Sleep",
                    icon: "moon",
                    key: "s",
                    cmd: ["systemctl", "suspend"]
                },
                {
                    name: "Log Out…",
                    icon: "logout",
                    key: "e",
                    cmd: ["uwsm", "stop"]
                }
            ]
            delegate: TuiLine {
                required property var modelData
                required property int index
                number: String(index + 1)
                icon: modelData.icon
                text: modelData.name
                key: modelData.key
                hint: modelData.name
                onClicked: Quickshell.execDetached(modelData.cmd)
            }
        }
    }

    TuiPane {
        title: "System"

        TuiLine {
            number: "4"
            icon: "restart"
            text: "Restart…"
            key: "r"
            hint: "restart"
            onClicked: Quickshell.execDetached(["systemctl", "reboot"])
        }
        TuiLine {
            number: "5"
            icon: "power"
            text: "Shut Down…"
            textColor: Tui.danger
            active: powerPanelRoot.confirming
            selColor: Tui.danger
            selTextColor: "#ffffff"
            detail: powerPanelRoot.confirming ? "Click again" : ""
            hint: powerPanelRoot.confirming ? "shut down" : "confirm"
            onClicked: powerPanelRoot.shutdown()
        }
        RowLayout {
            visible: powerPanelRoot.confirming
            Layout.fillWidth: true
            Layout.leftMargin: 8
            Layout.rightMargin: 8
            Layout.preferredHeight: Tui.lineH
            spacing: 10

            Text {
                text: "In"
                color: Tui.dim
                font.family: Tui.family
                font.pixelSize: 13
                font.weight: Tui.dimWeight
            }
            TuiMeter {
                interactive: false
                color: Tui.danger
                from: 0
                to: powerPanelRoot.confirmSecs
                value: powerPanelRoot.countdown
            }
            Text {
                text: powerPanelRoot.countdown + " s"
                color: Tui.dim
                font.family: Tui.family
                font.pixelSize: 13
                font.weight: Tui.dimWeight
            }
        }
    }
}
