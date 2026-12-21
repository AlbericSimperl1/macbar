// TimerPanel.qml - klik op de klok: timers, wekkers en pomodoro zoals de Klok-app van macOS (en de timer/wekker-tegels van
// lickintosh). Timers en wekkers hebben een titel. De stand zelf staat in Timers.qml, zodat alles doorloopt als het panel dicht is.
import QtQuick
import QtQuick.Layouts
import QtQuick.Controls
import QtQuick.Shapes

TuiPanel {
    id: root

    property string tab: "timers"
    readonly property var tabs: [
        {
            key: "timers",
            label: "Timers"
        },
        {
            key: "alarms",
            label: "Alarms"
        },
        {
            key: "pomodoro",
            label: "Pomodoro"
        }
    ]
    onTabbed: d => {
        const i = tabs.findIndex(t => t.key === tab);
        Tui.keys = true;
        tab = tabs[(i + d + tabs.length) % tabs.length].key;
    }
    onTabChanged: if (Tui.keys)
        Qt.callLater(focusBody)

    // concept van een nieuwe timer / wekker
    property real draftMs: 5 * 60000
    property string draftRepeat: "once"
    readonly property var presets: [["1m", 1], ["3m", 3], ["5m", 5], ["10m", 10], ["15m", 15], ["30m", 30], ["1h", 60]]

    function startTimer() {
        const ms = Timers.parse(durField.text) || draftMs;
        Timers.addTimer(timerTitle.text.trim(), ms);
        timerTitle.text = "";
        root.forceActiveFocus();
    }
    function addAlarm() {
        if (!alarmTime.acceptable)
            return;
        const p = alarmTime.text.split(":");
        Timers.addAlarm((p[0].length < 2 ? "0" : "") + p[0] + ":" + p[1], alarmTitle.text.trim(), draftRepeat);
        alarmTitle.text = "";
        root.forceActiveFocus();
    }

    // invoerregel met label; een tuiStop, enter in het veld voert uit
    component Input: RowLayout {
        id: inp
        property string label
        property alias text: fld.text
        property alias placeholder: fld.placeholderText
        property alias validator: fld.validator
        readonly property bool acceptable: fld.acceptableInput && fld.text !== ""
        property real fieldWidth: -1
        signal accepted
        readonly property bool tuiStop: true
        readonly property string hint: "edit"
        function activate() {
            fld.forceActiveFocus();
            fld.selectAll();
        }
        Layout.fillWidth: true
        Layout.leftMargin: 8
        Layout.rightMargin: 4
        Layout.preferredHeight: Tui.lineH + 2
        spacing: 8
        SLbl {
            Layout.fillWidth: inp.fieldWidth > 0
            text: inp.label
            selected: Tui.isCursor(inp)
        }
        TextField {
            id: fld
            Layout.fillWidth: inp.fieldWidth < 0
            Layout.preferredWidth: inp.fieldWidth
            Layout.preferredHeight: 28
            padding: 0
            leftPadding: 10
            rightPadding: 10
            color: Tui.text
            placeholderTextColor: Tui.dim
            font.family: Tui.family
            font.pixelSize: Tui.size
            selectByMouse: true
            background: Rectangle {
                radius: 7
                color: "#12ffffff"
                border.width: 1
                border.color: fld.activeFocus || Tui.isCursor(inp) ? "#38ffffff" : "#1affffff"
            }
            onAccepted: inp.accepted()
        }
    }

    // grote cijfers zoals de Klok-app
    component Digits: Text {
        color: Tui.text
        font.family: Tui.family
        font.pixelSize: 30
        font.weight: Font.Light
        font.features: ({
                "tnum": 1
            })
    }

    header: RowLayout {
        Layout.fillWidth: true
        Layout.leftMargin: 8
        Layout.rightMargin: 6
        Layout.preferredHeight: 40
        spacing: 6
        Text {
            Layout.fillWidth: true
            text: "clock"
            color: Tui.text
            font.family: Tui.family
            font.pixelSize: 22
            font.bold: true
        }
        TuiTabs {
            model: root.tabs
            current: root.tab
            onPicked: k => root.tab = k
        }
    }

    // ════════ TIMERS ════════
    TuiPane {
        visible: root.tab === "timers" && Timers.timers.length > 0
        title: "Running · " + Timers.timers.length

        Repeater {
            model: Timers.timers
            delegate: RowLayout {
                id: trow
                required property var modelData
                readonly property real remain: Timers.remaining(modelData)
                Layout.fillWidth: true
                Layout.leftMargin: 10
                Layout.rightMargin: 4
                Layout.preferredHeight: 64
                spacing: 10

                // ring: wat er nog over is
                Item {
                    Layout.preferredWidth: 40
                    Layout.preferredHeight: 40
                    Shape {
                        anchors.fill: parent
                        preferredRendererType: Shape.CurveRenderer
                        ShapePath {
                            strokeColor: "#24ffffff"
                            strokeWidth: 4
                            fillColor: "transparent"
                            PathAngleArc {
                                centerX: 20
                                centerY: 20
                                radiusX: 17
                                radiusY: 17
                                startAngle: 0
                                sweepAngle: 360
                            }
                        }
                        ShapePath {
                            strokeColor: trow.modelData.end ? "#ff9f0a" : Tui.dim
                            strokeWidth: 4
                            fillColor: "transparent"
                            capStyle: ShapePath.RoundCap
                            PathAngleArc {
                                centerX: 20
                                centerY: 20
                                radiusX: 17
                                radiusY: 17
                                startAngle: -90
                                sweepAngle: 360 * trow.remain / Math.max(1, trow.modelData.total)
                            }
                        }
                    }
                }
                ColumnLayout {
                    Layout.fillWidth: true
                    spacing: -2
                    Digits {
                        text: Timers.fmt(trow.remain)
                        opacity: trow.modelData.end ? 1 : 0.55
                    }
                    Text {
                        Layout.fillWidth: true
                        text: (trow.modelData.title || "Timer") + " · " + Timers.fmt(trow.modelData.total)
                        elide: Text.ElideRight
                        color: Tui.dim
                        font.family: Tui.family
                        font.pixelSize: 11
                        font.weight: Tui.dimWeight
                    }
                }
                SIconBtn {
                    icon: trow.modelData.end ? "pause" : "play"
                    onActivated: Timers.toggleTimer(trow.modelData.id)
                }
                SIconBtn {
                    icon: "x"
                    onActivated: Timers.removeTimer(trow.modelData.id)
                }
            }
        }
    }

    TuiPane {
        visible: root.tab === "timers"
        title: "New timer"

        Flow {
            Layout.fillWidth: true
            Layout.leftMargin: 4
            spacing: 2
            Repeater {
                model: root.presets
                delegate: SChip {
                    required property var modelData
                    label: modelData[0]
                    sel: root.draftMs === modelData[1] * 60000 && durField.text === Timers.fmt(root.draftMs)
                    height: Tui.lineH - 4
                    onActivated: {
                        root.draftMs = modelData[1] * 60000;
                        durField.text = Timers.fmt(root.draftMs);
                    }
                }
            }
        }
        Input {
            id: durField
            label: "Duration"
            fieldWidth: 120
            text: "5:00"
            placeholder: "25, 1:30, 1h30m"
            onAccepted: root.startTimer()
        }
        Input {
            id: timerTitle
            label: "Title"
            placeholder: "pasta, laundry…"
            onAccepted: root.startTimer()
        }
        RowLayout {
            Layout.fillWidth: true
            Layout.rightMargin: 4
            Layout.preferredHeight: Tui.lineH + 4
            Text {
                Layout.fillWidth: true
                Layout.leftMargin: 8
                text: Timers.parse(durField.text) > 0 ? Timers.fmt(Timers.parse(durField.text)) : "unreadable duration"
                color: Timers.parse(durField.text) > 0 ? Tui.dim : Tui.danger
                font.family: Tui.family
                font.pixelSize: 11
                font.weight: Tui.dimWeight
            }
            TuiAction {
                text: "Start"
                enabled: Timers.parse(durField.text) > 0
                onClicked: root.startTimer()
            }
        }
    }

    // ════════ WEKKERS ════════
    TuiPane {
        visible: root.tab === "alarms" && Timers.alarms.length > 0
        title: "Alarms · " + Timers.alarms.filter(a => a.on).length + " on"

        Repeater {
            model: Timers.alarms
            delegate: RowLayout {
                id: arow
                required property var modelData
                Layout.fillWidth: true
                Layout.leftMargin: 12
                Layout.rightMargin: 4
                Layout.preferredHeight: 60
                spacing: 10
                opacity: modelData.on ? 1 : 0.5
                Behavior on opacity {
                    NumberAnimation {
                        duration: 200
                    }
                }
                ColumnLayout {
                    Layout.fillWidth: true
                    spacing: -2
                    Digits {
                        text: arow.modelData.time
                    }
                    Text {
                        Layout.fillWidth: true
                        text: (arow.modelData.title || "Alarm") + " · " + Timers.repeatLabel(arow.modelData)
                        elide: Text.ElideRight
                        color: Tui.dim
                        font.family: Tui.family
                        font.pixelSize: 11
                        font.weight: Tui.dimWeight
                    }
                }
                TuiSwitch {
                    checked: arow.modelData.on
                    onToggled: Timers.toggleAlarm(arow.modelData.id)
                }
                SIconBtn {
                    icon: "x"
                    onActivated: Timers.removeAlarm(arow.modelData.id)
                }
            }
        }
    }

    TuiPane {
        visible: root.tab === "alarms"
        title: "New alarm"

        Input {
            id: alarmTime
            label: "Time"
            fieldWidth: 90
            text: "07:30"
            placeholder: "07:30"
            validator: RegularExpressionValidator {
                regularExpression: /^([01]?\d|2[0-3]):[0-5]\d$/
            }
            onAccepted: root.addAlarm()
        }
        Input {
            id: alarmTitle
            label: "Title"
            placeholder: "wake up, meeting…"
            onAccepted: root.addAlarm()
        }
        RowLayout {
            Layout.leftMargin: 8
            Layout.preferredHeight: Tui.lineH + 4
            spacing: 6
            SLbl {
                text: "Repeat"
            }
            TuiTabs {
                model: Timers.repeats
                current: root.draftRepeat
                onPicked: k => root.draftRepeat = k
            }
        }
        RowLayout {
            Layout.fillWidth: true
            Layout.rightMargin: 4
            Layout.preferredHeight: Tui.lineH + 4
            Item {
                Layout.fillWidth: true
            }
            TuiAction {
                text: "Add alarm"
                enabled: alarmTime.acceptable
                onClicked: root.addAlarm()
            }
        }
    }

    // ════════ POMODORO ════════
    TuiPane {
        visible: root.tab === "pomodoro"
        title: Timers.phaseNames[Timers.pomo.phase] + " · round " + Timers.pomo.round + " of " + Timers.pomo.rounds

        Item {
            Layout.fillWidth: true
            Layout.preferredHeight: 200
            // ring zoals de Klok-app: oranje voor focus, groen voor pauze
            Shape {
                id: ring
                readonly property real r: 82
                readonly property color tone: Timers.pomo.phase === "focus" ? "#ff9f0a" : "#30d158"
                width: 2 * r + 12
                height: width
                anchors.centerIn: parent
                preferredRendererType: Shape.CurveRenderer
                ShapePath {
                    strokeColor: "#1fffffff"
                    strokeWidth: 8
                    fillColor: "transparent"
                    PathAngleArc {
                        centerX: ring.width / 2
                        centerY: ring.height / 2
                        radiusX: ring.r
                        radiusY: ring.r
                        startAngle: 0
                        sweepAngle: 360
                    }
                }
                ShapePath {
                    strokeColor: ring.tone
                    strokeWidth: 8
                    fillColor: "transparent"
                    capStyle: ShapePath.RoundCap
                    PathAngleArc {
                        centerX: ring.width / 2
                        centerY: ring.height / 2
                        radiusX: ring.r
                        radiusY: ring.r
                        startAngle: -90
                        sweepAngle: 360 * Timers.pomoLeft / Math.max(1, Timers.pomoLength(Timers.pomo.phase))
                    }
                }
            }
            Column {
                anchors.centerIn: parent
                spacing: 2
                Digits {
                    anchors.horizontalCenter: parent.horizontalCenter
                    text: Timers.fmt(Timers.pomoLeft)
                    font.pixelSize: 40
                    opacity: Timers.pomoRunning ? 1 : 0.6
                }
                Text {
                    anchors.horizontalCenter: parent.horizontalCenter
                    width: Math.min(implicitWidth, 130)
                    horizontalAlignment: Text.AlignHCenter
                    text: Timers.pomo.phase === "focus" && Timers.pomo.title ? Timers.pomo.title : Timers.phaseNames[Timers.pomo.phase]
                    elide: Text.ElideRight
                    color: ring.tone
                    font.family: Tui.family
                    font.pixelSize: 13
                    font.weight: Font.DemiBold
                }
                // rondes als stipjes
                Row {
                    anchors.horizontalCenter: parent.horizontalCenter
                    spacing: 5
                    topPadding: 4
                    Repeater {
                        model: Timers.pomo.rounds
                        delegate: Rectangle {
                            required property int index
                            width: 6
                            height: 6
                            radius: 3
                            color: index < Timers.pomo.round - (Timers.pomo.phase === "focus" ? 1 : 0) ? "#ff9f0a" : "#33ffffff"
                        }
                    }
                }
            }
        }
        Row {
            Layout.alignment: Qt.AlignHCenter
            Layout.bottomMargin: 6
            spacing: 14
            SIconBtn {
                icon: "rotate"
                onActivated: Timers.pomoReset()
            }
            SIconBtn {
                big: true
                icon: Timers.pomoRunning ? "pause" : "play"
                iconSize: 20
                onActivated: Timers.pomoStartPause()
            }
            SIconBtn {
                icon: "next"
                onActivated: Timers.pomoSkip()
            }
        }
        Input {
            label: "Working on"
            placeholder: "what you focus on"
            text: Timers.pomo.title
            onAccepted: {
                Timers.setPomo("title", text.trim());
                root.forceActiveFocus();
            }
        }
    }

    TuiPane {
        visible: root.tab === "pomodoro"
        title: "Settings"
        SSlider {
            label: "Focus"
            from: 5
            to: 120
            suffix: "min"
            value: Timers.pomo.focus
            onMoved: v => Timers.setPomo("focus", Math.round(v))
        }
        SSlider {
            label: "Short break"
            from: 1
            to: 30
            suffix: "min"
            value: Timers.pomo.short
            onMoved: v => Timers.setPomo("short", Math.round(v))
        }
        SSlider {
            label: "Long break"
            from: 5
            to: 60
            suffix: "min"
            value: Timers.pomo.long
            onMoved: v => Timers.setPomo("long", Math.round(v))
        }
        SSlider {
            label: "Long break every"
            suffix: "rounds"
            from: 2
            to: 8
            value: Timers.pomo.rounds
            onMoved: v => Timers.setPomo("rounds", Math.round(v))
        }
        SToggle {
            label: "Start next phase automatically"
            value: Timers.pomo.auto
            onToggled: v => Timers.setPomo("auto", v)
        }
    }
}
