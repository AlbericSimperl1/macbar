// Ws.qml - workspace indicator, Config.workspaceStyle:
//   pills     - bars, active longest
//   box       - active number cut out of a full-thickness square (the bar shows through); hover: same, box at lower alpha
//   squircle  - macOS-style: one translucent soft square that glides to the active number; hover: fainter square
//   underline - numbers, active one underlined; hover: underline at lower alpha
//   brackets  - plain numbers, active one as [n]; hover: (n) with dim parentheses
import QtQuick
import Quickshell
import Quickshell.Hyprland
import Quickshell.Io

Item {
    id: root
    implicitWidth: flow.implicitWidth
    // horizontaal altijd de hele barhoogte, zodat de pills op het midden van de bar staan en niet op dat van de zone
    implicitHeight: !vertical ? Config.barHeight : flow.implicitHeight

    readonly property bool vertical: Config.barPosition === "left" || Config.barPosition === "right"
    readonly property string style: Config.workspaceStyle
    readonly property bool numbered: style !== "pills"
    // box / underline / brackets: one px below the clock & date text
    readonly property int textPx: Math.min(Config.fontPx("clock", 19), Config.fontPx("date", 17))

    // every bar shows the workspaces of its own monitor
    readonly property var monitor: QsWindow.window && QsWindow.window.screen ? Hyprland.monitorFor(QsWindow.window.screen) : null
    // each monitor owns its own id block, labelled 1..count: 1st monitor 1-9, 2nd 11-19, ...
    // shortcut: monitor order = Hyprland monitor id order, so blocks can swap after replugging; pin per output name if that bites
    readonly property int base: {
        if (!monitor)
            return 0;
        const ids = Hyprland.monitors.values.map(m => m.id).sort((a, b) => a - b);
        return Math.max(0, ids.indexOf(monitor.id)) * Math.ceil(Config.workspaceCount / 10) * 10;
    }

    function fg(a) {
        return Qt.rgba(Config.fgColor.r, Config.fgColor.g, Config.fgColor.b, a);
    }

    // same font as the numbers: boxCut places its cut-out exactly where the Text would sit
    FontMetrics {
        id: fm
        font.family: Config.fontFamily
        font.pixelSize: root.textPx
        font.bold: true
    }

    Process {
        id: dispatch
    }

    function run(expr) {
        dispatch.command = ["hyprctl", "dispatch", expr];
        dispatch.running = true;
    }

    // squircle: de actieve markering is één vlak dat naar de actieve werkruimte glijdt, zoals een segmented control van Apple
    readonly property int activeIdx: {
        const w = monitor ? monitor.activeWorkspace : Hyprland.focusedWorkspace;
        return w ? w.id - base - 1 : -1;
    }
    Rectangle {
        id: glide
        readonly property Item target: root.style === "squircle" && root.activeIdx >= 0 && root.activeIdx < rep.count ? rep.itemAt(root.activeIdx) : null
        visible: target !== null
        x: flow.x + (target ? target.x : 0)
        y: flow.y + (target ? target.y : 0)
        width: target ? target.width : 0
        height: target ? target.height : 0
        radius: Math.round(Math.min(width, height) * 0.32)
        color: Config.hoverTint(true)
        Behavior on x {
            NumberAnimation {
                duration: 260
                easing.type: Easing.OutBack
                easing.overshoot: 0.8
            }
        }
        Behavior on y {
            NumberAnimation {
                duration: 260
                easing.type: Easing.OutBack
                easing.overshoot: 0.8
            }
        }
    }

    Flow {
        id: flow
        // op hele pixels, anders worden de pills wazig
        y: root.vertical ? 0 : Math.round((root.height - height) / 2)
        flow: root.vertical ? Flow.TopToBottom : Flow.LeftToRight
        spacing: root.style === "box" ? 0 : (root.style === "brackets" || root.style === "squircle" ? 4 : 5.5) // boxes touch, so hover and active blocks join

        Repeater {
            id: rep
            model: Config.workspaceCount

            delegate: Rectangle {
                id: pill
                required property int index
                readonly property int wsId: root.base + index + 1

                readonly property bool isActive: root.monitor ? (root.monitor.activeWorkspace !== null && root.monitor.activeWorkspace.id === wsId) : (Hyprland.focusedWorkspace !== null && Hyprland.focusedWorkspace.id === wsId)
                readonly property bool hasWindows: {
                    if (!Hyprland.toplevels)
                        return false;
                    return Hyprland.toplevels.values.some(t => t.workspace && t.workspace.id === wsId);
                }
                property bool hovered: false
                readonly property bool boxLit: root.style === "box" && (isActive || hovered)

                readonly property real len: {
                    switch (root.style) {
                    case "pills":
                        return (isActive ? 80 : (hasWindows ? 40 : 20)) * Config.widgetScale("ws");
                    case "box": // a bit wider than square, makes up for the dropped spacing
                        return Config.barHeight + 4;
                    case "squircle":
                        return Config.barHeight + 2;
                    case "brackets": // fixed width so the brackets don't shift neighbours
                        return Math.round(root.textPx * 1.9);
                    default: // underline
                        return Math.round(root.textPx * 1.4);
                    }
                }
                readonly property real thick: root.style === "pills" ? Math.round(7 * Config.widgetScale("ws")) : (root.style === "box" ? Config.barHeight : root.style === "squircle" ? Config.barHeight - 4 : Config.barHeight - 2)

                width: root.vertical ? thick : len
                height: root.vertical ? len : thick
                radius: root.style === "box" ? 0 : root.style === "squircle" ? Math.round(Math.min(width, height) * 0.32) : 3
                color: {
                    switch (root.style) {
                    case "pills":
                        return isActive ? "#fff7e5" : (hovered ? "#99fff7e5" : "#55fff7e5");
                    case "squircle": // the active one is the glide above
                        return hovered && !isActive ? Config.hoverTint(false) : root.fg(0);
                    default: // box is drawn by boxCut
                        return "transparent";
                    }
                }

                Behavior on color {
                    ColorAnimation {
                        duration: 120
                    }
                }
                Behavior on width {
                    NumberAnimation {
                        duration: 100
                    }
                }
                Behavior on height {
                    NumberAnimation {
                        duration: 100
                    }
                }

                // box: square with the number cut out (destination-out), so the number shows the bar itself: blur + wallpaper.
                // Canvas, not MultiEffect: the MultiEffect mask drew no box at all
                Canvas {
                    id: boxCut
                    anchors.fill: parent
                    visible: pill.boxLit
                    readonly property color fill: pill.isActive ? Config.fgColor : root.fg(0.45)
                    readonly property string cssFont: "bold " + root.textPx + "px \"" + Config.fontFamily + "\""
                    onFillChanged: requestPaint()
                    onCssFontChanged: requestPaint()
                    onVisibleChanged: requestPaint()
                    onWidthChanged: requestPaint()
                    onHeightChanged: requestPaint()
                    onPaint: {
                        const c = getContext("2d");
                        c.reset();
                        if (!visible)
                            return;
                        c.globalAlpha = fill.a;
                        c.fillStyle = Qt.rgba(fill.r, fill.g, fill.b, 1);
                        c.fillRect(0, 0, width, height);
                        c.globalAlpha = 1;
                        c.globalCompositeOperation = "destination-out";
                        c.font = cssFont;
                        c.textAlign = "left";
                        c.textBaseline = "alphabetic";
                        c.fillStyle = "black";
                        // centred like Text's AlignHCenter/AlignVCenter: advance width and line box (ascent + descent)
                        c.fillText(num.text, Math.round((width - fm.advanceWidth(num.text)) / 2), Math.round((height - fm.ascent - fm.descent) / 2 + fm.ascent));
                    }
                }

                Text {
                    id: num
                    readonly property bool lit: pill.isActive || pill.hasWindows
                    visible: root.numbered && !pill.boxLit
                    anchors.fill: parent
                    horizontalAlignment: Text.AlignHCenter
                    verticalAlignment: Text.AlignVCenter
                    // StyledText for the dim hover parentheses; numbers/brackets need no escaping
                    textFormat: Text.StyledText
                    text: {
                        const n = pill.index === 9 ? "0" : (pill.index + 1).toString();
                        if (root.style === "brackets" && pill.isActive)
                            return "[" + n + "]";
                        if (root.style === "brackets" && pill.hovered) {
                            const c = root.fg(0.35);
                            const dim = "#" + [c.a, c.r, c.g, c.b].map(v => Math.round(v * 255).toString(16).padStart(2, "0")).join("");
                            return "<font color=\"" + dim + "\">(</font>" + n + "<font color=\"" + dim + "\">)</font>";
                        }
                        return n;
                    }
                    color: {
                        return root.fg(lit ? 1 : root.style === "squircle" ? 0.6 : 0.45);
                    }
                    font.bold: lit || root.style !== "squircle"
                    font.family: Config.fontFamily
                    font.pixelSize: root.textPx
                }

                // underline style: rounded bar under the active number
                Rectangle {
                    visible: root.style === "underline" && (pill.isActive || pill.hovered)
                    opacity: pill.isActive ? 1 : 0.35
                    anchors.bottom: parent.bottom
                    anchors.horizontalCenter: parent.horizontalCenter
                    width: parent.width
                    height: Math.max(2, Math.round(2 * Config.widgetScale("ws")))
                    radius: height / 2
                    color: Config.fgColor
                }

                MouseArea {
                    anchors.fill: parent
                    anchors.margins: root.style === "box" ? 0 : root.style === "squircle" ? -1 : -2 // touching boxes: no overlap, or two light up at once
                    hoverEnabled: true
                    cursorShape: Qt.PointingHandCursor
                    acceptedButtons: Qt.LeftButton | Qt.RightButton
                    onEntered: pill.hovered = true
                    onExited: pill.hovered = false
                    onClicked: mouse => {
                        if (mouse.button === Qt.LeftButton)
                            root.run("hl.dsp.focus({workspace = " + pill.wsId + "})");
                        else
                            root.run("hl.dsp.window.move({workspace = " + pill.wsId + "})");
                    }
                }
            }
        }
    }
}
