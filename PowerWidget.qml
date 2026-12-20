// PowerWidget.qml - power icon; in text mode "pow [b]": current power profile (power-saver/balanced/performance)
import QtQuick
import Quickshell.Io

PanelIcon {
    id: root
    panel: "power"
    icon: "power"
    textLabel: "pow"
    textValue: profile.charAt(0)

    property string profile: "balanced"

    // shortcut: polls every 3s (profile can also change outside the bar), switch to a D-Bus watch if that matters
    Process {
        id: get
        command: ["powerprofilesctl", "get"]
        stdout: SplitParser {
            onRead: line => {
                if (line.trim() !== "")
                    root.profile = line.trim();
            }
        }
    }
    Timer {
        running: Config.textMode
        repeat: true
        triggeredOnStart: true
        interval: 3000
        onTriggered: get.running = true
    }
}
