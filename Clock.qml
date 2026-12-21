// Clock.qml - horizontal: "19.07"   vertical: stacked digits; ernaast een ring (timer, pomodoro) en een wekkertje (alarm)
import QtQuick
import QtQuick.Layouts
import Quickshell

Item {
    id: root
    implicitWidth: row.implicitWidth
    implicitHeight: row.implicitHeight

    readonly property bool vertical: Config.barPosition === "left" || Config.barPosition === "right"
    readonly property color muted: Qt.rgba(1, 0.95, 0.82, 0.78)
    readonly property string digits: Qt.formatDateTime(clockTimer.now, "HHmm")
    // de timer die het eerst afloopt; alleen gepauzeerde: de eerste daarvan
    readonly property var timer: Timers.timers.filter(t => t.end).sort((a, b) => a.end - b.end)[0] || Timers.timers[0] || null

    Component {
        id: timerComp
        ClockRing {
            running: root.timer !== null && root.timer.end > 0
            fraction: root.timer ? Timers.remaining(root.timer) / Math.max(1, root.timer.total) : 0
        }
    }
    // pomodoro: oranje focus, groen pauze
    Component {
        id: pomoComp
        ClockRing {
            running: Timers.pomoRunning
            tone: Timers.pomo.phase === "focus" ? "#ff9f0a" : "#30d158"
            fraction: Timers.pomoLeft / Math.max(1, Timers.pomoLength(Timers.pomo.phase))
        }
    }
    Component {
        id: alarmComp
        Icon {
            name: "alarm"
            size: Config.iconPx("clock", 20)
        }
    }

    Component {
        id: hclockComp
        Text {
            text: Qt.formatDateTime(clockTimer.now, Config.clockFormat)
            color: Config.fgColor
            font.family: Config.fontFamily
            font.pixelSize: Config.fontPx("clock", 15)
            font.weight: Font.Bold
            font.capitalization: Config.fontCaps
        }
    }
    Component {
        id: vclockComp
        ColumnLayout {
            spacing: 0

            Repeater {
                model: 4
                delegate: Text {
                    required property int index
                    text: root.digits.charAt(index)
                    color: index < 2 ? Config.fgColor : root.muted
                    font.family: Config.fontFamily
                    font.pixelSize: Config.fontPx("clock", 15)
                    font.weight: 900
                    font.bold: true
                    Layout.alignment: Qt.AlignHCenter
                    Layout.bottomMargin: index === 1 ? 8 : 0
                }
            }
        }
    }

    GridLayout {
        id: row
        columns: root.vertical ? 1 : 4
        columnSpacing: 6
        rowSpacing: 4

        // tijd en indicators in de volgorde van Config.clockItems
        Repeater {
            model: Config.clockItems
            delegate: Loader {
                required property string modelData
                visible: ({
                        timer: root.timer !== null,
                        pomodoro: Timers.pomoRunning || Timers.pomo.left > 0,
                        alarm: Timers.alarms.some(a => a.on),
                        clock: true
                    })[modelData]
                sourceComponent: ({
                        timer: timerComp,
                        pomodoro: pomoComp,
                        alarm: alarmComp,
                        clock: root.vertical ? vclockComp : hclockComp
                    })[modelData]
                Layout.alignment: Qt.AlignCenter
            }
        }
    }

    // klik: timers, wekkers en pomodoro
    MouseArea {
        anchors.fill: parent
        cursorShape: Qt.PointingHandCursor
        onClicked: {
            const p = root.mapToItem(null, root.width / 2, root.height / 2);
            BarState.toggle("timer", p.x, p.y, QsWindow.window.screen);
        }
    }

    Timer {
        id: clockTimer
        property date now: new Date()
        interval: 1000
        running: true
        repeat: true
        onTriggered: now = new Date()
    }
}
