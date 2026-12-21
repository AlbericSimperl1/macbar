// CalendarPanel.qml - maandkalender, de gekozen dag met een invoerregel voor reminders, en alle actieve reminders.
// Opent via de datum (links: "calendar", rechts: "reminders"); beide tonen hetzelfde panel.
import QtQuick
import QtQuick.Layouts
import QtQuick.Controls

TuiPanel {
    id: root

    readonly property var loc: Qt.locale(Config.dateLocale)
    readonly property string today: Reminders.key(Reminders.now)
    property int year: 2026
    property int month: 0
    property string sel: today
    property bool adding: false
    property string slot: "uur"   // uur, ochtend, middag, avond of dag
    property var draftNotify: []

    function pick(k) {
        const d = Reminders.parse(k);
        year = d.getFullYear();
        month = d.getMonth();
        sel = k;
        adding = false;
    }
    function shiftMonth(n) {
        const d = new Date(year, month + n, 1);
        year = d.getFullYear();
        month = d.getMonth();
    }
    function startAdd() {
        timeField.text = "09:00";
        slot = "uur";
        draftNotify = ["1d", "at"];
        adding = true;
    }
    function save() {
        Reminders.add(sel, slot === "uur" ? timeField.text : "", titleField.text.trim() || "reminder", draftNotify, slot === "uur" || slot === "dag" ? "" : slot);
        adding = false;
        titleField.text = "";
        forceActiveFocus();
    }

    onVisibleChanged: {
        if (!visible)
            return;
        pick(Reminders.focusDate || today);
        Reminders.focusDate = "";
    }
    onEscaped: adding = false

    readonly property var marked: {
        const m = {};
        Reminders.items.forEach(r => m[r.date] = true);
        return m;
    }
    readonly property var cells: {
        const first = new Date(year, month, 1);
        const off = (first.getDay() + 6) % 7;   // week begint op maandag
        const len = new Date(year, month + 1, 0).getDate();
        const out = [];
        for (let i = 0; i < Math.ceil((off + len) / 7) * 7; i++) {
            const d = new Date(year, month, 1 - off + i);
            out.push({
                k: Reminders.key(d),
                n: d.getDate(),
                inMonth: d.getMonth() === month,
                weekend: d.getDay() === 0 || d.getDay() === 6
            });
        }
        return out;
    }
    readonly property var dayItems: Reminders.items.filter(r => r.date === sel)
    readonly property var groups: {
        const names = ["vandaag", "morgen", "deze week", "later"];
        const g = [[], [], [], []];
        Reminders.items.forEach(r => {
            const n = Reminders.daysUntil(r.date);
            g[n <= 0 ? 0 : n === 1 ? 1 : n <= 7 ? 2 : 3].push(r);
        });
        return names.map((label, i) => ({
                    label: label,
                    items: g[i]
                })).filter(x => x.items.length > 0);
    }

    component Small: Text {
        color: Tui.dim
        font.family: Tui.family
        font.pixelSize: 12
        font.weight: Tui.dimWeight
    }
    component Field: TextField {
        Layout.preferredHeight: 30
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
            border.color: parent.activeFocus ? "#38ffffff" : "#1affffff"
        }
    }

    header: RowLayout {
        Layout.fillWidth: true
        Layout.leftMargin: 8
        Layout.rightMargin: 6
        Layout.preferredHeight: 38
        spacing: 6

        Text {
            text: root.loc.monthName(root.month, Locale.LongFormat).toLowerCase()
            color: Tui.text
            font.family: Tui.family
            font.pixelSize: 22
            font.bold: true
        }
        Text {
            Layout.fillWidth: true
            text: root.year
            color: Tui.dim
            font.family: Tui.family
            font.pixelSize: 21
            font.weight: Tui.dimWeight
        }
        SChip {
            label: "vandaag"
            color: "#1affffff"
            onActivated: root.pick(root.today)
        }
        SIconBtn {
            Layout.preferredWidth: 30
            Layout.preferredHeight: 28
            icon: "chevron-left"
            iconSize: 16
            color: "#1affffff"
            onActivated: root.shiftMonth(-1)
        }
        SIconBtn {
            Layout.preferredWidth: 30
            Layout.preferredHeight: 28
            icon: "chevron-right"
            iconSize: 16
            color: "#1affffff"
            onActivated: root.shiftMonth(1)
        }
    }

    // ── maand ──
    GridLayout {
        Layout.fillWidth: true
        Layout.leftMargin: 6
        Layout.rightMargin: 6
        columns: 7
        columnSpacing: 2
        rowSpacing: 2

        Repeater {
            model: 7
            delegate: Small {
                required property int index
                Layout.fillWidth: true
                Layout.preferredWidth: 1
                Layout.preferredHeight: 24
                horizontalAlignment: Text.AlignHCenter
                verticalAlignment: Text.AlignVCenter
                text: root.loc.dayName((index + 1) % 7, Locale.ShortFormat).replace(/\./g, "").toLowerCase()
            }
        }

        Repeater {
            model: root.cells
            delegate: Rectangle {
                id: cell
                required property var modelData
                readonly property bool isSel: modelData.k === root.sel
                readonly property bool dimmed: !isSel && !isToday && (!modelData.inMonth || modelData.weekend)
                readonly property bool isToday: modelData.k === root.today
                readonly property bool tuiStop: true
                function activate() {
                    root.pick(modelData.k);
                }

                Layout.fillWidth: true
                Layout.preferredWidth: 1
                Layout.preferredHeight: 38
                radius: 10
                color: isSel ? Tui.blue : (cellMa.containsMouse ? Tui.hover : "transparent")
                border.width: Tui.isCursor(cell) ? 2 : 0
                border.color: Qt.alpha(Tui.blue, 0.7)

                Text {
                    anchors.centerIn: parent
                    anchors.verticalCenterOffset: -1
                    text: cell.modelData.n
                    color: cell.isSel ? "#ffffff" : cell.isToday ? Tui.danger : !cell.modelData.inMonth ? Qt.alpha(Tui.text, 0.5) : cell.modelData.weekend ? Tui.dim : Tui.text
                    font.family: Tui.family
                    font.pixelSize: Tui.size - (cell.dimmed ? 1 : 0)
                    font.weight: cell.dimmed ? Tui.dimWeight : cell.isSel || cell.isToday ? Font.Bold : Font.Normal
                }
                Rectangle {
                    visible: !!root.marked[cell.modelData.k]
                    anchors.horizontalCenter: parent.horizontalCenter
                    anchors.bottom: parent.bottom
                    anchors.bottomMargin: 4
                    width: 4
                    height: 4
                    radius: 2
                    color: cell.isSel ? "#ffffff" : Tui.dim
                }
                MouseArea {
                    id: cellMa
                    anchors.fill: parent
                    hoverEnabled: true
                    cursorShape: Qt.PointingHandCursor
                    onClicked: cell.activate()
                }
            }
        }
    }

    // ── de gekozen dag ──
    TuiPane {
        title: {
            const d = Reminders.parse(root.sel);
            return root.loc.dayName(d.getDay(), Locale.LongFormat) + " " + d.getDate() + " " + root.loc.monthName(d.getMonth(), Locale.LongFormat);
        }

        Small {
            visible: root.dayItems.length === 0
            Layout.leftMargin: 8
            Layout.preferredHeight: Tui.lineH
            verticalAlignment: Text.AlignVCenter
            text: "Niets gepland"
            font.pixelSize: 13
        }

        Repeater {
            model: root.dayItems
            delegate: ReminderRow {
                required property var modelData
                lead: modelData.time || modelData.part || "hele dag"
                title: modelData.title
                sub: Reminders.scheduleLabel(modelData)
                rel: Reminders.scheduleLabel(modelData)
                onDone: Reminders.complete(modelData.id)
            }
        }

        // invoerregel: wat, tijd, knop; de rest verschijnt zodra je typt
        RowLayout {
            Layout.fillWidth: true
            Layout.topMargin: 6
            Layout.leftMargin: 2
            Layout.rightMargin: 2
            Layout.bottomMargin: 2
            spacing: 8

            Field {
                id: titleField
                Layout.fillWidth: true
                placeholderText: "herinner me aan…"
                onActiveFocusChanged: if (activeFocus && !root.adding)
                    root.startAdd()
                onAccepted: root.save()
            }
            Field {
                id: timeField
                visible: root.slot === "uur"
                Layout.preferredWidth: 84
                text: "09:00"
                inputMethodHints: Qt.ImhTime
                validator: RegularExpressionValidator {
                    regularExpression: /^([01]?\d|2[0-3]):[0-5]\d$/
                }
            }
            SChip {
                label: "toevoegen"
                sel: true
                enabled: titleField.text.trim() !== "" && (root.slot !== "uur" || timeField.acceptableInput)
                opacity: enabled ? 1 : 0.4
                onActivated: root.save()
            }
        }

        TuiTabs {
            visible: root.adding
            Layout.leftMargin: 2
            Layout.topMargin: 4
            model: [
                {
                    key: "uur",
                    label: "uur"
                },
                {
                    key: "ochtend",
                    label: "ochtend"
                },
                {
                    key: "middag",
                    label: "middag"
                },
                {
                    key: "avond",
                    label: "avond"
                },
                {
                    key: "dag",
                    label: "hele dag"
                }
            ]
            current: root.slot
            onPicked: k => root.slot = k
        }

        Flow {
            visible: root.adding
            Layout.fillWidth: true
            Layout.leftMargin: 2
            Layout.topMargin: 4
            Layout.bottomMargin: 4
            spacing: 4

            Small {
                height: Tui.lineH
                verticalAlignment: Text.AlignVCenter
                rightPadding: 6
                text: "melden"
                font.pixelSize: 13
            }
            Repeater {
                model: Reminders.notifyOptions
                delegate: SChip {
                    required property var modelData
                    label: modelData.label
                    sel: root.draftNotify.indexOf(modelData.key) >= 0
                    onActivated: root.draftNotify = sel ? root.draftNotify.filter(k => k !== modelData.key) : root.draftNotify.concat([modelData.key])
                }
            }
        }
    }

    // ── alle actieve reminders ──
    TuiPane {
        title: "Herinneringen · " + Reminders.items.length + " actief"

        Small {
            visible: Reminders.items.length === 0
            Layout.leftMargin: 8
            Layout.preferredHeight: Tui.lineH
            verticalAlignment: Text.AlignVCenter
            text: "Geen actieve herinneringen"
            font.pixelSize: 13
        }

        Repeater {
            model: root.groups
            delegate: ColumnLayout {
                id: group
                required property var modelData
                Layout.fillWidth: true
                spacing: 0

                Small {
                    Layout.leftMargin: 8
                    Layout.topMargin: 4
                    Layout.preferredHeight: 20
                    verticalAlignment: Text.AlignVCenter
                    text: group.modelData.label
                }

                Repeater {
                    model: group.modelData.items
                    delegate: ReminderRow {
                        required property var modelData
                        readonly property int days: Reminders.daysUntil(modelData.date)
                        title: modelData.title
                        sub: Reminders.whenLabel(modelData)
                        rel: days <= 0 ? (modelData.time || modelData.part || "vandaag") : days === 1 ? "morgen" : Reminders.whenLabel(modelData)
                        hint: "toon dag"
                        onDone: Reminders.complete(modelData.id)
                        onOpened: root.pick(modelData.date)
                    }
                }
            }
        }
    }
}
