// MonitorsPanel.qml - schermen: indeling (slepen), uitbreiden/dupliceren, en per scherm resolutie, verversing,
// schaal, draaiing en aan/uit. Past live toe via `hyprctl eval`.
// shortcut: changes are not written to monitors.lua, so a Hyprland reload/restart resets them.
import QtQuick
import QtQuick.Layouts
import Quickshell.Io

TuiPanel {
    id: root

    property var mons: []   // [{name, desc, id, x, y, w, h, pw, ph, refresh, scale, transform, disabled, mirror, focused}]
    readonly property var active: mons.filter(m => !m.disabled)
    readonly property bool duplicate: active.some(m => m.mirror !== "")
    property string selName: ""
    readonly property var sel: mons.find(m => m.name === selName) || mons.find(m => m.focused) || mons[0] || null

    readonly property var scales: [0.5, 0.75, 1, 1.25, 1.5, 1.6, 1.75, 2]
    // resoluties van groot naar klein, verversingen van hoog naar laag
    function resolutions(m) {
        const seen = {};
        return m.modes.filter(x => !seen[x.w + "x" + x.h] && (seen[x.w + "x" + x.h] = true)).sort((a, b) => b.w * b.h - a.w * a.h);
    }
    function rates(m) {
        return m.modes.filter(x => x.w === m.pw && x.h === m.ph).map(x => x.r).sort((a, b) => b - a);
    }
    function stepRes(m, d) {
        const list = resolutions(m);
        const i = list.findIndex(x => x.w === m.pw && x.h === m.ph);
        const next = list[Math.max(0, Math.min(list.length - 1, i - d))];
        if (!next || i < 0 || (next.w === m.pw && next.h === m.ph))
            return;
        const r = Math.max(...m.modes.filter(x => x.w === next.w && x.h === next.h).map(x => x.r));
        run(lua(m, {
            mode: next.w + "x" + next.h + "@" + r.toFixed(2)
        }));
    }
    function stepRate(m, d) {
        const list = rates(m);
        const i = list.findIndex(r => Math.abs(r - m.refresh) < 0.5);
        const r = list[Math.max(0, Math.min(list.length - 1, i - d))];
        if (r === undefined || i < 0 || Math.abs(r - m.refresh) < 0.01)
            return;
        run(lua(m, {
            mode: m.pw + "x" + m.ph + "@" + r.toFixed(2)
        }));
    }
    function stepScale(m, d) {
        let i = 0;
        scales.forEach((x, k) => {
            if (Math.abs(x - m.scale) < Math.abs(scales[i] - m.scale))
                i = k;
        });
        const next = scales[Math.max(0, Math.min(scales.length - 1, i + d))];
        if (next !== m.scale)
            run(lua(m, {
                scale: next
            }));
    }

    // ── state ──
    onVisibleChanged: if (visible)
        refresh()

    function refresh() {
        if (!query.running)
            query.running = true;
    }

    Process {
        id: query
        command: ["hyprctl", "monitors", "all", "-j"]
        stdout: StdioCollector {
            onStreamFinished: {
                let raw = [];
                try {
                    raw = JSON.parse(text);
                } catch (e) {
                    return;
                }
                const byId = {};
                raw.forEach(m => byId[m.id] = m.name);
                root.mons = raw.map(m => {
                    const odd = m.transform % 2 === 1;
                    const pw = m.width || 1920, ph = m.height || 1080;
                    return {
                        name: m.name,
                        desc: m.model || m.description || m.name,
                        x: m.x, y: m.y,
                        w: (odd ? ph : pw) / m.scale,
                        h: (odd ? pw : ph) / m.scale,
                        pw: m.width, ph: m.height,
                        refresh: m.refreshRate,
                        scale: m.scale,
                        transform: m.transform,
                        disabled: m.disabled,
                        mirror: byId[m.mirrorOf] || "",
                        focused: m.focused,
                        modes: (m.availableModes || []).map(t => {
                            const r = /^(\d+)x(\d+)@([\d.]+)Hz$/.exec(t);
                            return r ? {
                                w: +r[1],
                                h: +r[2],
                                r: +r[3]
                            } : null;
                        }).filter(x => x)
                    };
                });
                if (!canvas.dragging)
                    canvas.fit();
            }
        }
    }

    Process {
        id: apply
    }
    Timer {
        id: later
        interval: 500
        onTriggered: root.refresh()
    }

    // m + overrides -> one hl.monitor call. mirror and disabled are always sent: omitted keys keep the old value.
    function lua(m, o) {
        const v = Object.assign({
            x: m.x,
            y: m.y,
            transform: m.transform,
            disabled: m.disabled,
            mirror: m.mirror
        }, o);
        const live = !v.disabled && m.pw > 0;
        const mode = v.mode || (live ? m.pw + "x" + m.ph + "@" + m.refresh.toFixed(2) : "preferred");
        const pos = v.pos || (Math.round(v.x) + "x" + Math.round(v.y));
        return 'hl.monitor({output="' + m.name + '", mode="' + mode + '", position="' + pos + '", scale=' + (v.scale || m.scale) + ', transform=' + v.transform + ', disabled=' + v.disabled + ', mirror="' + v.mirror + '"})';
    }

    function run(code) {
        apply.exec(["hyprctl", "eval", code]);
        later.restart();
    }

    // ── actions ──
    function setMirror(on) {
        const src = active.find(m => m.focused) || active[0];
        if (!src || active.length < 2)
            return;
        run(active.filter(m => m !== src).map(m => lua(m, on ? {
                mirror: src.name
            } : {
                mirror: "",
                pos: "auto-right"
            })).join("\n"));
    }
    function toggleOn(m) {
        if (!m.disabled && active.length < 2)
            return; // never switch off the last screen
        run(lua(m, m.disabled ? {
            disabled: false,
            mirror: "",
            pos: "auto-right"
        } : {
            disabled: true
        }));
    }
    function rotate(m) {
        run(lua(m, {
            transform: (m.transform + 1) % 4
        }));
    }
    function move(m, x, y) {
        run(lua(m, {
            x: x,
            y: y
        }));
    }

    // ── ui ──
    header: TuiHeader {
        title: "Displays"
        detail: root.active.length + " active"

        TuiTabs {
            visible: root.mons.length > 1
            model: ["extend", "duplicate"]
            current: root.duplicate ? "duplicate" : "extend"
            onPicked: k => root.setMirror(k === "duplicate")
        }
    }

    // indeling: sleep een scherm om het te verplaatsen, klik om het te kiezen
    Rectangle {
        Layout.fillWidth: true
        Layout.leftMargin: 6
        Layout.rightMargin: 6
        Layout.preferredHeight: 170
        radius: 10
        color: "#40000000"
        border.width: 1
        border.color: "#14ffffff"

        Item {
            id: canvas
            anchors.fill: parent
            anchors.margins: 1
            clip: true

            property bool dragging: false
            property real k: 0.1      // screen px per layout px
            property real ox: 0       // layout coord at the canvas' left/top edge
            property real oy: 0

            // fit with room around it so a monitor can be dragged next to any side; frozen while dragging
            function fit() {
                const v = root.mons.filter(m => !root.isHidden(m));
                if (v.length === 0 || width <= 0)
                    return;
                const x0 = Math.min(...v.map(m => m.x)), y0 = Math.min(...v.map(m => m.y));
                const x1 = Math.max(...v.map(m => m.x + m.w)), y1 = Math.max(...v.map(m => m.y + m.h));
                const pad = Math.max(x1 - x0, y1 - y0) * 0.3;
                k = Math.min(width / (x1 - x0 + 2 * pad), height / (y1 - y0 + 2 * pad));
                ox = x0 - (width / k - (x1 - x0)) / 2;
                oy = y0 - (height / k - (y1 - y0)) / 2;
            }
            onWidthChanged: if (!dragging)
                fit()

            Repeater {
                model: root.mons.filter(m => !root.isHidden(m))
                delegate: Rectangle {
                    id: tile
                    required property var modelData
                    readonly property var m: modelData
                    readonly property bool duo: root.duplicate && !m.disabled
                    readonly property bool isSel: root.sel && root.sel.name === m.name
                    // position in layout px while dragging, else the real one
                    property real lx: m.x
                    property real ly: m.y

                    x: (lx - canvas.ox) * canvas.k
                    y: (ly - canvas.oy) * canvas.k
                    width: m.w * canvas.k
                    height: m.h * canvas.k
                    radius: 6
                    color: isSel ? "#1fffffff" : "#0fffffff"
                    border.width: isSel ? 2 : 1
                    border.color: isSel ? Tui.selBg : "#4dffffff"
                    opacity: m.disabled ? 0.45 : 1
                    z: drag.pressed ? 2 : 0

                    // het gekozen scherm krijgt een streepje in de accentkleur
                    Rectangle {
                        visible: tile.isSel
                        x: 8
                        y: 6
                        width: 24
                        height: 3
                        radius: 2
                        color: Tui.accent
                    }
                    Column {
                        anchors.centerIn: parent
                        width: parent.width - 12
                        Text {
                            width: parent.width
                            horizontalAlignment: Text.AlignHCenter
                            elide: Text.ElideRight
                            text: root.label(tile.m)
                            color: Tui.text
                            font.family: Tui.family
                            font.pixelSize: 14
                            font.bold: true
                        }
                        Text {
                            width: parent.width
                            horizontalAlignment: Text.AlignHCenter
                            elide: Text.ElideRight
                            text: tile.m.pw + "×" + tile.m.ph
                            color: Tui.dim
                            font.family: Tui.family
                            font.pixelSize: 11
                            font.weight: Tui.dimWeight
                        }
                    }

                    MouseArea {
                        id: drag
                        anchors.fill: parent
                        cursorShape: pressed ? Qt.ClosedHandCursor : Qt.OpenHandCursor
                        property real gx: 0
                        property real gy: 0
                        onPressed: mouse => {
                            root.selName = tile.m.name;
                            if (tile.m.disabled || tile.duo)
                                return;
                            canvas.dragging = true;
                            const p = mapToItem(canvas, mouse.x, mouse.y);
                            gx = p.x - tile.x;
                            gy = p.y - tile.y;
                        }
                        onPositionChanged: mouse => {
                            if (!pressed || !canvas.dragging)
                                return;
                            const p = mapToItem(canvas, mouse.x, mouse.y);
                            const s = root.snap(tile.m, (p.x - gx) / canvas.k + canvas.ox, (p.y - gy) / canvas.k + canvas.oy, 20 / canvas.k);
                            tile.lx = s.x;
                            tile.ly = s.y;
                        }
                        onReleased: {
                            if (!canvas.dragging)
                                return;
                            canvas.dragging = false;
                            if (Math.round(tile.lx) !== Math.round(tile.m.x) || Math.round(tile.ly) !== Math.round(tile.m.y))
                                root.move(tile.m, tile.lx, tile.ly);
                        }
                    }
                }
            }
        }
    }

    // ── het gekozen scherm ──
    TuiPane {
        visible: root.sel !== null
        title: root.sel ? root.sel.name + " · " + root.sel.desc : ""

        SStep {
            visible: root.sel && !root.sel.disabled && root.sel.modes.length > 0
            label: "Resolution"
            value: root.sel ? root.sel.pw + "×" + root.sel.ph : ""
            onStepped: d => root.stepRes(root.sel, d)
        }
        SStep {
            visible: root.sel && !root.sel.disabled && root.sel.modes.length > 0
            label: "Refresh Rate"
            value: root.sel ? Math.round(root.sel.refresh) + " Hz" : ""
            onStepped: d => root.stepRate(root.sel, d)
        }
        SStep {
            visible: root.sel && !root.sel.disabled
            label: "Scale"
            value: root.sel ? root.sel.scale.toFixed(2) : ""
            onStepped: d => root.stepScale(root.sel, d)
        }
        SStep {
            visible: root.sel && !root.sel.disabled
            label: "Rotation"
            value: root.sel ? (root.sel.transform % 4) * 90 + "°" : ""
            onStepped: d => root.run(root.lua(root.sel, {
                    transform: ((root.sel.transform % 4) + d + 4) % 4
                }))
        }
        SToggle {
            label: "Enabled"
            value: root.sel ? !root.sel.disabled : false
            onToggled: if (root.sel)
                root.toggleOn(root.sel)
        }
    }

    // ── helderheid (DDC/CI van het externe scherm) ──
    TuiPane {
        visible: Osd.brightness >= 0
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
                value: Math.max(0, Osd.brightness)
                wheelStep: 5
                label: Math.max(0, Osd.brightness) + "%"
                onMoved: v => Osd.setBrightness(v)
            }
        }
    }

    // mirrors are drawn inside their source in duplicate mode
    function isHidden(m) {
        return m.mirror !== "" && !m.disabled;
    }
    function label(m) {
        return [m.name].concat(mons.filter(o => o.mirror === m.name && !o.disabled).map(o => o.name)).join(" + ");
    }

    // snap a dragged monitor's edges to the others' edges, per axis; (x, y) in layout px
    function snap(m, x, y, thr) {
        const best = (v, size, edges) => {
            let r = v, d = thr;
            edges.forEach(e => [e, e - size].forEach(c => {
                    if (Math.abs(c - v) < d) {
                        d = Math.abs(c - v);
                        r = c;
                    }
                }));
            return r;
        };
        const others = active.filter(o => o !== m && o.name !== m.name && o.mirror === "");
        const xs = [], ys = [];
        others.forEach(o => {
            xs.push(o.x, o.x + o.w);
            ys.push(o.y, o.y + o.h);
        });
        return {
            x: best(x, m.w, xs),
            y: best(y, m.h, ys)
        };
    }
}
