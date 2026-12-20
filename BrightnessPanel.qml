// quickshell/modules/panels/BrightnessPanel.qml
import QtQuick
import QtQuick.Layouts
import Quickshell

TuiPanel {
    id: brightnessPanelRoot

    readonly property int currentBrightness: Math.max(0, Osd.brightness)
    property bool nightlightActive: false
    property bool scheduleActive: false

    function toggleForceNightlight() {
        nightlightActive = !nightlightActive;
        Quickshell.execDetached(["sh", "-c", "~/.config/hypr/scripts/nightlight.sh " + (nightlightActive ? "force" : "off")]);
    }

    function toggleScheduleNightlight() {
        scheduleActive = !scheduleActive;
        Quickshell.execDetached(["sh", "-c", "~/.config/hypr/scripts/nightlight.sh " + (scheduleActive ? "schedule" : "off")]);
    }

    header: TuiHeader {
        title: "Display"
        detail: brightnessPanelRoot.currentBrightness + "%"
    }

    TuiPane {
        title: "Brightness"

        RowLayout {
            Layout.fillWidth: true
            Layout.preferredHeight: 34
            Layout.leftMargin: 8
            Layout.rightMargin: 4
            spacing: 10

            Icon {
                name: "sun"
                size: 16
                color: Tui.text
            }
            TuiMeter {
                from: 0
                to: 100
                value: brightnessPanelRoot.currentBrightness
                wheelStep: 5
                label: brightnessPanelRoot.currentBrightness + "%"
                onMoved: v => Osd.setBrightness(v)
            }
        }
    }

    TuiPane {
        title: "Night Shift"

        TuiLine {
            number: "1"
            icon: "moon"
            text: "Always On"
            hasSwitch: true
            checked: brightnessPanelRoot.nightlightActive
            hint: "toggle"
            onClicked: brightnessPanelRoot.toggleForceNightlight()
        }
        TuiLine {
            number: "2"
            icon: "sun"
            text: "Scheduled"
            hasSwitch: true
            checked: brightnessPanelRoot.scheduleActive
            hint: "toggle"
            onClicked: brightnessPanelRoot.toggleScheduleNightlight()
        }
    }
}
