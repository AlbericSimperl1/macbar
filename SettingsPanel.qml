// SettingsPanel.qml
import QtQuick
import QtQuick.Layouts
import QtQuick.Controls

TuiPanel {
    id: root

    property string tab: "bar"
    // toetsenbord: tab / shift+tab of 1-6 wisselt sectie, de cursor springt dan naar de eerste instelling ervan
    onTabbed: d => {
        const i = tabs.findIndex(t => t.key === tab);
        Tui.keys = true;
        tab = tabs[(i + d + tabs.length) % tabs.length].key;
    }
    onTabChanged: if (Tui.keys)
        Qt.callLater(focusBody)
    readonly property var tabs: [
        {
            key: "bar",
            label: "Bar"
        },
        {
            key: "style",
            label: "Style"
        },
        {
            key: "colors",
            label: "Colors"
        },
        {
            key: "widgets",
            label: "Widgets"
        },
        {
            key: "panels",
            label: "Panels"
        },
        {
            key: "format",
            label: "Per widget"
        }
    ]

    // per-widget tab: pane title + extra controls (size slider is always there)
    readonly property var widgetTitles: ({
            "ws": "Workspaces",
            "window": "Active window",
            "sysmon": "System monitor"
        })
    readonly property var widgetExtras: ({
            "clock": clockExtras,
            "date": dateExtras,
            "ws": wsExtras,
            "media": mediaExtras,
            "window": windowExtras,
            "volume": volumeExtras,
            "sysmon": sysmonExtras,
            "settings": settingsExtras
        })

    // stat widget display formats
    readonly property var statFormats: [
        {
            key: "percent",
            label: "percent"
        },
        {
            key: "used",
            label: "used"
        },
        {
            key: "usedTotal",
            label: "used/total"
        },
        {
            key: "both",
            label: "both"
        }
    ]

    function statFormat(w) {
        return Config[w + "Format"];
    }
    function setStatFormat(w, f) {
        Config[w + "Format"] = f;
        Config.save();
    }

    function setPanelSize(name, key, v) {
        const next = Object.assign({}, Config.panelSizes);
        const cur = Object.assign({}, next[name] || {});
        cur[key] = Math.round(v);
        next[name] = cur;
        Config.panelSizes = next;
        Config.save();
    }
    // accepts a pasted glyph, or a hex codepoint like "f013" / "U+F0493"
    function parseGlyph(s) {
        const t = String(s || "").trim();
        const m = /^(?:U\+|0x)?([0-9a-fA-F]{4,6})$/.exec(t);
        if (!m)
            return t;
        const cp = parseInt(m[1], 16);
        if (cp < 0x10000)
            return String.fromCharCode(cp);
        const c = cp - 0x10000;
        return String.fromCharCode(0xD800 + (c >> 10), 0xDC00 + (c & 0x3FF));
    }
    function panelSize(name, key, def) {
        const p = Config.panelSizes[name];
        return p && p[key] ? p[key] : def;
    }

    // secties in een zijbalk, zoals Systeeminstellingen
    side: [
        Repeater {
            model: root.tabs
            delegate: TuiLine {
                required property var modelData
                required property int index
                number: String(index + 1)
                key: String(index + 1)
                text: modelData.label.toLowerCase()
                active: root.tab === modelData.key
                detail: active ? "›" : ""
                hint: "open"
                onClicked: root.tab = modelData.key
            }
        },
        Item {
            Layout.fillHeight: true
        },
        Text {
            Layout.leftMargin: 8
            Layout.bottomMargin: 6
            lineHeight: 1.25
            text: "tab / 1–" + root.tabs.length + "  section\n↑ ↓  move   pgup pgdn  jump\n← →  change   ⏎  edit\nesc  close"
            color: Tui.dim
            font.family: Tui.family
            font.pixelSize: 11
            font.weight: Tui.dimWeight
        },
        Text {
            Layout.leftMargin: 8
            text: "~/.config/quickshell/\nbar-config-macmac.json"
            color: Tui.dim
            font.family: Tui.family
            font.pixelSize: 12
            font.weight: Tui.dimWeight
        }
    ]

    Text {
        Layout.leftMargin: 8
        Layout.topMargin: 2
        Layout.bottomMargin: 4
        text: root.tabs.find(t => t.key === root.tab).label.toLowerCase()
        color: Tui.text
        font.family: Tui.family
        font.pixelSize: 22
        font.bold: true
    }

    // ── BAR ──
    ColumnLayout {
        Layout.fillWidth: true
        spacing: 4
        visible: root.tab === "bar"

        TuiPane {
            title: "Position"
            RowLayout {
                spacing: 6
                TuiTabs {
                    model: ["top", "bottom", "left", "right"]
                    current: Config.barPosition
                    onPicked: k => Config.barPosition = k
                }
            }
        }

        TuiPane {
            title: "Size"
            SSlider {
                label: "Bar thickness"
                from: 12
                to: 120
                suffix: "px"
                value: Config.barHeight
                onMoved: v => Config.barHeight = Math.round(v)
            }
            SSlider {
                label: "Edge margin"
                from: 0
                to: 200
                suffix: "px"
                value: Config.barMargin
                onMoved: v => Config.barMargin = Math.round(v)
            }
            SSlider {
                label: "Side margin"
                from: 0
                to: 2400
                suffix: "px"
                value: Config.barSideMargin
                onMoved: v => Config.barSideMargin = Math.round(v)
            }
            SSlider {
                label: "Bar inset"
                from: 0
                to: 300
                suffix: "px"
                value: Config.barInset
                onMoved: v => Config.barInset = Math.round(v)
            }
            SSlider {
                label: "Bar rounding"
                from: 0
                to: 60
                suffix: "px"
                value: Config.barRadius
                onMoved: v => Config.barRadius = Math.round(v)
            }
            SSlider {
                label: "Dim unfocused monitor"
                from: 0
                to: 100
                suffix: "%"
                value: Config.barDimPct
                onMoved: v => Config.barDimPct = Math.round(v)
            }
        }

        TuiPane {
            title: "Border"
            SSlider {
                label: "Bar border width"
                from: 0
                to: 12
                suffix: "px"
                value: Config.borderWidth
                onMoved: v => {
                    if (v >= 0.5 && Config.borderColor.a === 0)
                        Config.borderColor = "#66ffffff";
                    Config.borderWidth = Math.round(v);
                }
            }
            SSlider {
                label: "Panel border width"
                from: 0
                to: 12
                suffix: "px"
                value: Config.panelBorderWidth
                onMoved: v => {
                    if (v >= 0.5 && Config.borderColor.a === 0)
                        Config.borderColor = "#66ffffff";
                    Config.panelBorderWidth = Math.round(v);
                }
            }
            SToggle {
                label: "Underline border"
                value: Config.borderUnderline
                onToggled: v => Config.borderUnderline = v
            }
        }

        TuiPane {
            title: "Panels"
            SSlider {
                // zonder barglas naast Liquid Glass-panels ligt de gap vast op 4
                readonly property bool fixed: Config.glassStyle === "liquid" && !Config.barGlass
                enabled: !fixed
                opacity: fixed ? 0.4 : 1
                label: fixed ? "Panel gap (4 without bar glass)" : "Panel gap"
                from: 0
                to: 80
                suffix: "px"
                value: fixed ? 4 : Config.barGap
                onMoved: v => Config.barGap = Math.round(v)
            }
            SSlider {
                label: "Panel rounding"
                from: 0
                to: 60
                suffix: "px"
                value: Config.panelRadius
                onMoved: v => Config.panelRadius = Math.round(v)
            }
            RowLayout {
                spacing: 6
                SLbl {
                    text: "Panel glass"
                }
                TuiTabs {
                    model: [
                        {
                            key: "liquid",
                            label: "Liquid Glass"
                        },
                        {
                            key: "blur",
                            label: "Blur"
                        }
                    ]
                    current: Config.glassStyle
                    onPicked: k => Config.glassStyle = k
                }
            }
            SSlider {
                visible: Config.glassStyle === "liquid"
                label: "Glass blur"
                from: 0
                to: 100
                suffix: "%"
                value: Config.glassBlur
                onMoved: v => Config.glassBlur = Math.round(v)
            }
            SToggle {
                visible: Config.glassStyle === "liquid"
                label: "Bar glass"
                value: Config.barGlass
                onToggled: v => Config.barGlass = v
            }
        }

        TuiPane {
            title: "Toasts"
            SSlider {
                label: "Toast width"
                from: 240
                to: 800
                suffix: "px"
                value: Config.toastWidth
                onMoved: v => Config.toastWidth = Math.round(v)
            }
            SSlider {
                label: "Toast min height"
                from: 0
                to: 300
                suffix: "px"
                value: Config.toastMinHeight
                onMoved: v => Config.toastMinHeight = Math.round(v)
            }
            SSlider {
                label: "App name size"
                from: 8
                to: 40
                suffix: "px"
                value: Config.toastAppFontSize
                onMoved: v => Config.toastAppFontSize = Math.round(v)
            }
            SSlider {
                label: "Title size"
                from: 8
                to: 40
                suffix: "px"
                value: Config.toastTitleFontSize
                onMoved: v => Config.toastTitleFontSize = Math.round(v)
            }
            SSlider {
                label: "Message size"
                from: 8
                to: 40
                suffix: "px"
                value: Config.toastBodyFontSize
                onMoved: v => Config.toastBodyFontSize = Math.round(v)
            }
        }
    }

    // ── STYLE ──
    ColumnLayout {
        Layout.fillWidth: true
        spacing: 4
        visible: root.tab === "style"

        TuiPane {
            title: "Sizes"
            SSlider {
                label: "Widget spacing"
                from: 0
                to: 100
                suffix: "px"
                value: Config.widgetSpacing
                onMoved: v => Config.widgetSpacing = Math.round(v)
            }
            SSlider {
                label: "Font size"
                from: 40
                to: 300
                suffix: "%"
                value: Config.fontScalePct
                onMoved: v => Config.fontScalePct = Math.round(v)
            }
            SSlider {
                label: "Icon size"
                from: 40
                to: 300
                suffix: "%"
                value: Config.iconScalePct
                onMoved: v => Config.iconScalePct = Math.round(v)
            }
        }

        TuiPane {
            title: "Font"
            SField {
                label: "Font family"
                value: Config.fontFamily
                onCommitted: v => Config.fontFamily = v
            }
        }

        TuiPane {
            title: "Widgets"
            SToggle {
                label: "Text codes"
                value: Config.textMode
                onToggled: v => Config.textMode = v
            }
            RowLayout {
                spacing: 6
                SLbl {
                    text: "Value brackets"
                }
                TuiTabs {
                    model: ["[]", "//", ""]
                    current: Config.valueBrackets
                    onPicked: k => Config.valueBrackets = k
                }
            }
            RowLayout {
                spacing: 6
                SLbl {
                    text: "Text case"
                }
                TuiTabs {
                    model: ["normal", "lower", "upper"]
                    current: Config.textCase
                    onPicked: k => Config.textCase = k
                }
            }
            RowLayout {
                spacing: 6
                SLbl {
                    text: "Hover / open"
                }
                TuiTabs {
                    model: ["line", "pill"]
                    current: Config.widgetIndicator
                    onPicked: k => Config.widgetIndicator = k
                }
            }
            // kleuren van de pill (en de squircle-werkruimtes): #aarrggbb, alpha = sterkte
            SField {
                label: "Pill hover color"
                isColor: true
                value: String(Config.hoverColor)
                onCommitted: v => Config.hoverColor = v
            }
            SField {
                label: "Pill open color"
                isColor: true
                value: String(Config.openColor)
                onCommitted: v => Config.openColor = v
            }
        }

        TuiPane {
            title: "Islands"
            SToggle {
                label: "Enable islands"
                value: Config.islandsEnabled
                onToggled: v => Config.islandsEnabled = v
            }
            SSlider {
                label: "Island padding"
                from: 0
                to: 100
                suffix: "px"
                value: Config.islandPadding
                onMoved: v => Config.islandPadding = Math.round(v)
            }
            SSlider {
                label: "Island inset"
                from: 0
                to: 40
                suffix: "px"
                value: Config.islandInset
                onMoved: v => Config.islandInset = Math.round(v)
            }
            SSlider {
                label: "Island rounding"
                from: 0
                to: 60
                suffix: "px"
                value: Config.islandRadius
                onMoved: v => Config.islandRadius = Math.round(v)
            }
            SField {
                label: "Island color"
                isColor: true
                value: String(Config.islandColor)
                onCommitted: v => Config.islandColor = v
            }
        }
    }

    // ── COLORS ──
    ColumnLayout {
        Layout.fillWidth: true
        spacing: 4
        visible: root.tab === "colors"

        TuiPane {
            title: "Bar"
            SField {
                label: "Bar background"
                isColor: true
                value: String(Config.barBg)
                onCommitted: v => Config.barBg = v
            }
            SField {
                label: "Border"
                isColor: true
                value: String(Config.borderColor)
                onCommitted: v => Config.borderColor = v
            }
        }
        TuiPane {
            title: "Text"
            SField {
                label: "Foreground"
                isColor: true
                value: String(Config.fgColor)
                onCommitted: v => Config.fgColor = v
            }
            SField {
                label: "Accent"
                isColor: true
                value: String(Config.accentColor)
                onCommitted: v => Config.accentColor = v
            }
        }
        TuiPane {
            title: "Panels"
            SField {
                label: "Panel background"
                isColor: true
                value: String(Config.panelBg)
                onCommitted: v => Config.panelBg = v
            }
            SField {
                label: "Liquid Glass tint"
                isColor: true
                value: String(Config.glassColor)
                onCommitted: v => Config.glassColor = v
            }
        }
    }

    // ── WIDGETS (zones follow bar orientation) ──
    ColumnLayout {
        Layout.fillWidth: true
        spacing: 4
        visible: root.tab === "widgets"

        Repeater {
            model: ["left", "center", "right"]
            delegate: TuiPane {
                id: zcol
                required property string modelData
                readonly property var list: modelData === "left" ? Config.leftWidgets : (modelData === "center" ? Config.centerWidgets : Config.rightWidgets)
                title: Config.zoneLabel(modelData) + " zone"

                Repeater {
                    model: zcol.list
                    delegate: SWidgetRow {
                        required property string modelData
                        required property int index
                        number: String(index + 1)
                        widgetName: modelData
                        zone: zcol.modelData
                    }
                }

                Text {
                    visible: zcol.list.length === 0
                    text: "empty - move a widget here with " + (Config.vertical ? "T / M / B" : "L / C / R")
                    color: Tui.dim
                    font.family: Tui.family
                    font.pixelSize: Tui.size - 1
                    font.weight: Tui.dimWeight
                    Layout.leftMargin: 8
                }

                SChip {
                    label: "+ spacer"
                    onActivated: Config.addSpacer(zcol.modelData)
                }
            }
        }
    }

    // ── PANELS ──
    ColumnLayout {
        Layout.fillWidth: true
        spacing: 4
        visible: root.tab === "panels"

        TuiPane {
            title: "General"
            SToggle {
                label: "Auto-size height"
                value: Config.panelsAutoSize
                onToggled: v => {
                    Config.panelsAutoSize = v;
                    Config.save();
                }
            }
        }

        Repeater {
            model: ["controlcenter", "bluetooth", "wifi", "notifications", "power", "brightness", "volume", "sysmon", "settings"]
            delegate: TuiPane {
                id: pcol
                required property string modelData
                title: modelData

                SSlider {
                    label: "Width"
                    from: 240
                    to: 800
                    suffix: "px"
                    value: root.panelSize(pcol.modelData, "width", 480)
                    onMoved: v => root.setPanelSize(pcol.modelData, "width", v)
                }
                SSlider {
                    label: "Height"
                    from: 100
                    to: 650
                    suffix: "px"
                    value: root.panelSize(pcol.modelData, "height", 650)
                    onMoved: v => root.setPanelSize(pcol.modelData, "height", v)
                }
            }
        }
    }

    // ── FORMAT (one section per widget) ──
    ColumnLayout {
        Layout.fillWidth: true
        spacing: 4
        visible: root.tab === "format"

        Repeater {
            model: Config.allWidgets
            delegate: TuiPane {
                id: wpane
                required property string modelData
                title: root.widgetTitles[modelData] || modelData

                SSlider {
                    label: "Size"
                    from: 50
                    to: 300
                    suffix: "%"
                    value: Config.widgetScale(wpane.modelData) * 100
                    onMoved: v => Config.setWidgetSize(wpane.modelData, v)
                }
                Loader {
                    Layout.fillWidth: true
                    active: sourceComponent !== null
                    sourceComponent: root.widgetExtras[wpane.modelData] || null
                }
            }
        }
    }

    Component {
        id: clockExtras
        ColumnLayout {
            spacing: 0
            SField {
                label: "Format"
                value: Config.clockFormat
                onCommitted: v => Config.clockFormat = v
            }
            // tijd en indicators: ◀ ▶ (of ▲ ▼) schuift ze onderling
            Repeater {
                model: Config.clockItems
                delegate: TuiLine {
                    required property string modelData
                    text: modelData

                    TuiAction {
                        text: Config.vertical ? "▲" : "◀"
                        font.underline: false
                        onClicked: Config.moveClockItem(modelData, -1)
                    }
                    TuiAction {
                        text: Config.vertical ? "▼" : "▶"
                        font.underline: false
                        onClicked: Config.moveClockItem(modelData, 1)
                    }
                }
            }
        }
    }

    Component {
        id: dateExtras
        ColumnLayout {
            spacing: 0
            SField {
                label: "Format"
                value: Config.dateFormat
                onCommitted: v => Config.dateFormat = v
            }
            SField {
                label: "Locale"
                value: Config.dateLocale
                onCommitted: v => Config.dateLocale = v
            }
        }
    }

    Component {
        id: wsExtras
        ColumnLayout {
            spacing: 0
            RowLayout {
                spacing: 6
                SLbl {
                    text: "Style"
                }
                TuiTabs {
                    model: ["pills", "box", "squircle", "underline", "brackets"]
                    current: Config.workspaceStyle
                    onPicked: k => Config.workspaceStyle = k
                }
            }
            SSlider {
                label: "Count"
                from: 1
                to: 20
                value: Config.workspaceCount
                onMoved: v => Config.workspaceCount = Math.round(v)
            }
        }
    }

    Component {
        id: mediaExtras
        ColumnLayout {
            spacing: 0
            // samen: hoesje in het volume-icoon en Now Playing in het volumepanel.
            // Los: eigen eilandje met symmetrisch spectrum en een eigen mediapanel
            SToggle {
                label: "Merge with volume"
                value: !Config.mediaIsland
                onToggled: v => {
                    Config.mediaIsland = !v;
                    if (!v) {
                        Config.mediaCava = true;
                        if (!Config.isEnabled("media"))
                            Config.toggleWidget("media");
                    }
                }
            }
            // onderdelen aan/uit en in volgorde (◀ ▶ of ▲ ▼ schuift ze onderling)
            Repeater {
                model: Config.mediaItems
                delegate: TuiLine {
                    required property string modelData
                    readonly property string prop: ({
                            art: "mediaArt",
                            cava: "mediaCava",
                            title: "mediaTitle",
                            artist: "mediaArtist"
                        })[modelData]
                    text: ({
                            art: "album art",
                            cava: "spectrum",
                            title: "title",
                            artist: "artist"
                        })[modelData]
                    hasSwitch: true
                    checked: Config[prop]
                    textColor: checked ? Tui.text : Tui.dim
                    hint: "toggle"
                    onClicked: Config[prop] = !Config[prop]

                    TuiAction {
                        text: Config.vertical ? "▲" : "◀"
                        font.underline: false
                        onClicked: Config.moveMediaItem(modelData, -1)
                    }
                    TuiAction {
                        text: Config.vertical ? "▼" : "▶"
                        font.underline: false
                        onClicked: Config.moveMediaItem(modelData, 1)
                    }
                }
            }
            SSlider {
                label: "Title chars"
                from: 5
                to: 100
                value: Config.mediaTitleMax
                onMoved: v => Config.mediaTitleMax = Math.round(v)
            }
        }
    }

    Component {
        id: windowExtras
        SToggle {
            label: "Window title"
            value: Config.windowTitle
            onToggled: v => Config.windowTitle = v
        }
    }

    Component {
        id: volumeExtras
        ColumnLayout {
            spacing: 0
            RowLayout {
                spacing: 6
                SLbl {
                    text: "Display"
                }
                TuiTabs {
                    model: ["icon", "percent", "both", "bar"]
                    current: Config.volumeIconMode
                    onPicked: k => Config.volumeIconMode = k
                }
            }
            // zelfde schakelaar als bij media
            SToggle {
                label: "Merge with media"
                value: !Config.mediaIsland
                onToggled: v => {
                    Config.mediaIsland = !v;
                    if (!v) {
                        Config.mediaCava = true;
                        if (!Config.isEnabled("media"))
                            Config.toggleWidget("media");
                    }
                }
            }
        }
    }

    // sysmon: per stat a line (switch = shown, arrows = order) with its display format under it
    Component {
        id: sysmonExtras
        ColumnLayout {
            spacing: 0
            Repeater {
                model: Config.sysmonItems
                delegate: ColumnLayout {
                    id: srow
                    required property string modelData
                    required property int index
                    spacing: 0
                    Layout.fillWidth: true

                    TuiLine {
                        number: String(srow.index + 1)
                        text: srow.modelData
                        hasSwitch: true
                        checked: Config.sysmonOn(srow.modelData)
                        textColor: checked ? Tui.text : Tui.dim
                        hint: "toggle"
                        onClicked: Config.toggleSysmon(srow.modelData)

                        TuiAction {
                            text: "▲"
                            font.underline: false
                            onClicked: Config.moveSysmon(srow.modelData, -1)
                        }
                        TuiAction {
                            text: "▼"
                            font.underline: false
                            onClicked: Config.moveSysmon(srow.modelData, 1)
                        }
                    }
                    RowLayout {
                        visible: Config.sysmonOn(srow.modelData)
                        spacing: 6
                        Layout.leftMargin: 40
                        SLbl {
                            text: "Display"
                        }
                        TuiTabs {
                            model: root.statFormats
                            current: root.statFormat(srow.modelData)
                            onPicked: k => root.setStatFormat(srow.modelData, k)
                        }
                    }
                }
            }
        }
    }

    Component {
        id: settingsExtras
        ColumnLayout {
            spacing: 0
            RowLayout {
                spacing: 6
                SLbl {
                    text: "Icon"
                }
                Repeater {
                    model: ["gear", "sliders", "menu"]
                    delegate: SIconBtn {
                        required property string modelData
                        icon: modelData
                        toggle: true // dims the ones not picked
                        active: Config.settingsIcon === modelData
                        onActivated: Config.settingsIcon = modelData
                    }
                }
            }
            SField {
                label: "Icon name / glyph / hex"
                value: Config.settingsIcon
                onCommitted: v => Config.settingsIcon = root.parseGlyph(v)
            }
        }
    }
}
