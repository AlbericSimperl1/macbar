// Config.qml
pragma Singleton
import QtQuick
import Quickshell
import Quickshell.Io

Singleton {
    id: root

    readonly property string _dir: Quickshell.env("HOME") + "/.config/quickshell"
    readonly property string _file: _dir + "/bar-config-macmac.json"

    // ── Bar layout (defaults mimic the old /bar/horizontaal bar) ──
    property string barPosition: "top"   // top | bottom | left | right
    property int barHeight: 30           // thickness
    property int barMargin: 0            // distance from screen edge
    property int barDimPct: 20           // alpha taken off the bar content on unfocused monitors
    property int barRadius: 0
    property int barInset: 18            // content padding along the bar
    property int barGap: 8               // gap between bar and panel
    property int barSideMargin: 0        // inset from the two ends of the bar (notch mode)
    property int borderWidth: 1          // bar border
    property int panelBorderWidth: 1
    property bool borderUnderline: false  // only the bar's inner edge + panel sides, as one underline
    property string widgetIndicator: "line"  // hover/open marker on bar widgets: line | pill

    readonly property bool vertical: barPosition === "left" || barPosition === "right"

    // zone naming follows the bar orientation (internal keys stay left/center/right)
    function zoneLabel(z) {
        if (vertical)
            return z === "left" ? "TOP" : (z === "center" ? "MIDDLE" : "BOTTOM");
        return z.toUpperCase();
    }
    function zoneGlyph(z) {
        if (vertical)
            return z === "left" ? "T" : (z === "center" ? "M" : "B");
        return z === "left" ? "L" : (z === "center" ? "C" : "R");
    }

    // ── Look & feel ──
    property int widgetSpacing: 14
    property int fontScalePct: 100
    property int iconScalePct: 100
    readonly property real fontScale: fontScalePct / 100
    readonly property real iconScale: iconScalePct / 100
    property bool islandsEnabled: false
    property int islandPadding: 10       // along the bar
    property int islandInset: 3          // gap to bar edges, across the bar
    property int islandRadius: 6
    property color islandColor: "#22ffffff"

    // ── Colors ──
    property color barBg: "#9e121214"
    property color fgColor: "#f5f5f7"
    property color accentColor: "#f5f5f7"
    property color borderColor: "#24ffffff"
    property color panelBg: "#d1202023"
    property color hoverColor: "#38000000"   // hover-pill en squircle-hover: donkere tint zoals het media-eilandje
    property color openColor: "#70000000"    // pill van de widget waarvan het panel open staat, en de actieve squircle
    property color glassColor: "#7317171a"   // Liquid Glass tint: kleur, alpha = sterkte (73 = 0.45, hoger = donkerder)
    property string fontFamily: "mononoki"
    readonly property string iconFont: fontFamily   // old bar rendered icons with the main font + fallback

    // ── Panels ──
    property int panelWidth: 480
    property int panelMaxHeight: 650
    property int panelMinHeight: 140
    property int panelRadius: 24
    property bool panelsAutoSize: true
    property string glassStyle: "liquid"  // Bedieningspaneel: liquid (breekt de achtergrond, shader) | blur (gewone vervaging)
    property int glassBlur: 35            // vervaging van wat achter het Liquid Glass ligt (panels; de bar volgt de blur van Hyprland), 0-100 %
    property bool barGlass: true          // uit: gewone bar, de panels houden hun Liquid Glass (panel gap staat dan vast op 4)

    // ── Toasts ──
    property int toastWidth: 340
    property int toastMinHeight: 0       // 0 = zo hoog als de inhoud
    property int toastAppFontSize: 17    // naam van de app / messenger
    property int toastTitleFontSize: 20
    property int toastBodyFontSize: 12   // de boodschap

    // ── Widget zones ──
    readonly property var allWidgets: ["ws", "window", "clock", "date", "media", "bluetooth", "monitors", "wifi", "notifications", "brightness", "volume", "sysmon", "battery", "power", "settings", "rec", "controlcenter", "weather", "spotlight"]
    property var leftWidgets: ["clock", "date"]
    property var centerWidgets: ["ws"]
    property var rightWidgets: ["media", "bluetooth", "monitors", "wifi", "notifications", "brightness", "power", "settings", "volume", "sysmon", "battery", "rec"]
    property var widgetDisabled: ({
            "volume": true,
            "sysmon": true,
            "battery": true
        })

    // ── Sysmon widget: cpu/ram/gpu/disk as one bar button ──
    readonly property var sysmonStats: ["cpu", "ram", "gpu", "disk"]
    property var sysmonItems: ["cpu", "ram", "gpu", "disk"]   // order in the widget
    property var sysmonOff: ({})                               // stat -> true when hidden

    // ── Widget formatting ──
    property string clockFormat: "HH.mm"
    readonly property var clockParts: ["timer", "pomodoro", "alarm", "clock"]
    property var clockItems: ["timer", "pomodoro", "alarm", "clock"]   // volgorde van de tijd en de indicators in de klok-widget
    property string dateFormat: "ddd d MMM"
    property string dateLocale: "nl_NL"
    property int workspaceCount: 9
    property string workspaceStyle: "pills"   // pills | box | squircle | underline | brackets
    property string volumeIconMode: "icon"   // icon | percent | both
    property string weatherLocation: "Bredene"  // "" = by IP (wttr.in), else a city name
    property int mediaTitleMax: 25
    property bool mediaArt: true
    property bool mediaTitle: true       // media widget: song title
    property bool mediaArtist: true      // media widget: "— artist"
    property bool windowTitle: true      // active window: the dim title next to the bold app name
    property bool mediaCava: false
    property bool mediaIsland: false     // speler los van volume: eigen eilandje, symmetrisch spectrum en een eigen panel
    readonly property var mediaParts: ["art", "cava", "title", "artist"]
    property var mediaItems: ["art", "cava", "title", "artist"]   // volgorde in de media-widget
    property bool textMode: false        // widgets as short text codes ("vol 100%") instead of icons
    property string valueBrackets: "[]"  // "[]" | "//" | "" (none): wraps text-mode values ("vol [100%]")
    property string textCase: "normal"   // normal | lower | upper, for all bar text
    readonly property int fontCaps: textCase === "upper" ? Font.AllUppercase : textCase === "lower" ? Font.AllLowercase : Font.MixedCase
    function wrapValue(v) {
        return valueBrackets.charAt(0) + v + valueBrackets.charAt(1);
    }

    // stat widgets: percent | used | usedTotal | both
    property string cpuFormat: "percent"
    property string ramFormat: "percent"
    property string gpuFormat: "percent"
    property string diskFormat: "usedTotal"

    // ── Settings icon ──
    property string settingsIcon: "sliders"
    property int settingsIconSize: 22

    // ── Size per widget (name -> percent, on top of the global font/icon size) ──
    property var widgetSizes: ({})

    // ── Spacers (name "spacer-xxxx" -> width in px) ──
    property var spacerSizes: ({})

    property var panelSizes: ({
            "media": {
                "width": 560,
                "height": 216
            },
            "bluetooth": {
                "width": 480,
                "height": 650
            },
            "wifi": {
                "width": 480,
                "height": 420
            },
            "notifications": {
                "width": 480,
                "height": 650
            },
            "power": {
                "width": 480,
                "height": 220
            },
            "brightness": {
                "width": 480,
                "height": 210
            },
            "monitors": {
                "width": 480,
                "height": 560
            },
            "volume": {
                "width": 420,
                "height": 320
            },
            "sysmon": {
                "width": 420,
                "height": 360
            },
            "controlcenter": {
                "width": 380,
                "height": 560
            },
            "timer": {
                "width": 420,
                "height": 650
            },
            "weather": {
                "width": 360,
                "height": 520
            },
            "settings": {
                "width": 800,
                "height": 620
            }
        })

    // ── Persistence ──
    FileView {
        id: store
        path: root._file
        printErrors: false
        onLoaded: root._load(store.text())
    }

    Timer {
        id: saveTimer
        interval: 400
        onTriggered: root._save()
    }

    readonly property var _plainKeys: ["barPosition", "barHeight", "barMargin", "barRadius", "barInset", "barGap", "barSideMargin", "barDimPct", "borderWidth", "panelBorderWidth", "borderUnderline", "widgetIndicator", "widgetSpacing", "fontScalePct", "iconScalePct", "islandsEnabled", "islandPadding", "islandInset", "islandRadius", "fontFamily", "panelWidth", "panelMaxHeight", "panelMinHeight", "panelRadius", "panelsAutoSize", "glassStyle", "glassBlur", "barGlass", "clockFormat", "dateFormat", "dateLocale", "workspaceCount", "workspaceStyle", "volumeIconMode", "weatherLocation", "mediaTitleMax", "mediaArt", "mediaTitle", "mediaArtist", "mediaCava", "mediaIsland", "windowTitle", "textMode", "valueBrackets", "textCase", "cpuFormat", "ramFormat", "gpuFormat", "diskFormat", "settingsIcon", "settingsIconSize", "toastWidth", "toastMinHeight", "toastAppFontSize", "toastTitleFontSize", "toastBodyFontSize"]
    readonly property var _colorKeys: ["barBg", "fgColor", "accentColor", "borderColor", "panelBg", "islandColor", "glassColor", "hoverColor", "openColor"]

    function _save() {
        const data = {};
        _plainKeys.forEach(k => data[k] = root[k]);
        _colorKeys.forEach(k => data[k] = String(root[k]));
        data.leftWidgets = leftWidgets;
        data.centerWidgets = centerWidgets;
        data.rightWidgets = rightWidgets;
        data.widgetDisabled = widgetDisabled;
        data.panelSizes = panelSizes;
        data.spacerSizes = spacerSizes;
        data.widgetSizes = widgetSizes;
        data.sysmonItems = sysmonItems;
        data.sysmonOff = sysmonOff;
        data.mediaItems = mediaItems;
        data.clockItems = clockItems;
        store.setText(JSON.stringify(data, null, 2));
    }

    function _load(text) {
        let data;
        try {
            data = JSON.parse(text);
        } catch (e) {
            return;
        }
        if (!data || typeof data !== "object")
            return;
        _plainKeys.forEach(k => {
            if (data[k] !== undefined && data[k] !== null)
                root[k] = data[k];
        });
        if (data.workspaceShowNumbers && !data.workspaceStyle) // pre-workspaceStyle configs
            workspaceStyle = "box";
        if (workspaceStyle === "numbers") // style removed
            workspaceStyle = "box";
        _colorKeys.forEach(k => {
            if (data[k])
                root[k] = data[k];
        });
        if (Array.isArray(data.leftWidgets))
            leftWidgets = data.leftWidgets;
        if (Array.isArray(data.centerWidgets))
            centerWidgets = data.centerWidgets;
        if (Array.isArray(data.rightWidgets))
            rightWidgets = data.rightWidgets;
        if (data.widgetDisabled)
            widgetDisabled = data.widgetDisabled;
        if (data.panelSizes)
            panelSizes = Object.assign({}, panelSizes, data.panelSizes);  // keeps defaults for panels added later
        if (data.spacerSizes && typeof data.spacerSizes === "object")
            spacerSizes = data.spacerSizes;
        if (data.widgetSizes && typeof data.widgetSizes === "object")
            widgetSizes = data.widgetSizes;
        if (Array.isArray(data.sysmonItems)) {
            sysmonItems = data.sysmonItems.filter(s => sysmonStats.indexOf(s) >= 0).concat(sysmonStats.filter(s => data.sysmonItems.indexOf(s) < 0));
            sysmonOff = data.sysmonOff || {};
        } else {
            _migrateStats();
        }
        if (Array.isArray(data.mediaItems))
            mediaItems = data.mediaItems.filter(k => mediaParts.indexOf(k) >= 0).concat(mediaParts.filter(k => data.mediaItems.indexOf(k) < 0));
        if (Array.isArray(data.clockItems))
            clockItems = data.clockItems.filter(k => clockParts.indexOf(k) >= 0).concat(clockParts.filter(k => data.clockItems.indexOf(k) < 0));
        _ensureAllPlaced();
    }

    readonly property var _defaultOff: ["volume", "sysmon", "battery"]

    // pre-sysmon configs had cpu/ram/gpu/disk as separate widgets: sysmon takes the first one's place, keeps their order and on/off
    function _migrateStats() {
        const found = leftWidgets.concat(centerWidgets, rightWidgets).filter(w => sysmonStats.indexOf(w) >= 0);
        if (found.length === 0)
            return;
        const off = {};
        sysmonStats.forEach(s => {
            if (found.indexOf(s) < 0 || widgetDisabled[s])
                off[s] = true;
        });
        sysmonItems = found.concat(sysmonStats.filter(s => found.indexOf(s) < 0));
        sysmonOff = off;
        const d = Object.assign({}, widgetDisabled);
        d.sysmon = found.every(s => off[s]);
        widgetDisabled = d;
        const key = zoneOf(found[0]) + "Widgets";
        root[key] = root[key].map(w => w === found[0] ? "sysmon" : w);
    }

    function _ensureAllPlaced() {
        // drop widgets that no longer exist (e.g. old "cpuram")
        const ok = w => allWidgets.indexOf(w) >= 0 || isSpacer(w);
        leftWidgets = leftWidgets.filter(ok);
        centerWidgets = centerWidgets.filter(ok);
        rightWidgets = rightWidgets.filter(ok);

        const placed = new Set([...leftWidgets, ...centerWidgets, ...rightWidgets]);
        const missing = allWidgets.filter(w => !placed.has(w));
        if (missing.length > 0) {
            const d = Object.assign({}, widgetDisabled);
            missing.forEach(w => {
                if (_defaultOff.indexOf(w) >= 0 && d[w] === undefined)
                    d[w] = true;
            });
            widgetDisabled = d;
            rightWidgets = rightWidgets.concat(missing);
        }
    }

    // ── Helpers ──
    function save() {
        saveTimer.restart();
    }
    function isEnabled(name) {
        return !widgetDisabled[name];
    }
    function toggleWidget(name) {
        const d = Object.assign({}, widgetDisabled);
        d[name] = !d[name];
        widgetDisabled = d;
        save();
    }
    function widgetsForZone(zone) {
        const list = zone === "left" ? leftWidgets : zone === "center" ? centerWidgets : rightWidgets;
        return list.filter(w => isEnabled(w));
    }
    function moveInZone(name, delta, zone) {
        _moveIn(zone + "Widgets", name, delta);
    }
    function _moveIn(key, name, delta) {
        const list = root[key].slice();
        const idx = list.indexOf(name);
        if (idx < 0)
            return;
        const to = Math.max(0, Math.min(list.length - 1, idx + delta));
        if (to === idx)
            return;
        list.splice(idx, 1);
        list.splice(to, 0, name);
        root[key] = list;
        save();
    }
    function sysmonOn(s) {
        return !sysmonOff[s];
    }
    function toggleSysmon(s) {
        const d = Object.assign({}, sysmonOff);
        d[s] = !d[s];
        sysmonOff = d;
        save();
    }
    function moveSysmon(s, delta) {
        _moveIn("sysmonItems", s, delta);
    }
    function moveClockItem(k, delta) {
        _moveIn("clockItems", k, delta);
    }
    function moveMediaItem(k, delta) {
        _moveIn("mediaItems", k, delta);
    }
    // dikte van een eilandje / hover-pill dwars op de bar: inhoud van 20px (geschaald) met 3px lucht, nooit dikker dan de bar - 4
    function hoverTint(open) {
        return open ? openColor : hoverColor;
    }
    function pillAcross(scale) {
        return Math.min(Math.round(20 * scale), barHeight - 10) + 6;
    }
    function zoneOf(name) {
        if (leftWidgets.indexOf(name) >= 0)
            return "left";
        if (centerWidgets.indexOf(name) >= 0)
            return "center";
        return "right";
    }
    function moveToZone(name, toZone) {
        const from = zoneOf(name);
        if (from === toZone)
            return;
        root[from + "Widgets"] = root[from + "Widgets"].filter(w => w !== name);
        if (root[toZone + "Widgets"].indexOf(name) < 0)
            root[toZone + "Widgets"] = root[toZone + "Widgets"].concat([name]);
        save();
    }
    // ── Size per widget ──
    function widgetScale(name) {
        const v = widgetSizes[name];
        return v === undefined ? 1 : v / 100;
    }
    function setWidgetSize(name, pct) {
        const d = Object.assign({}, widgetSizes);
        d[name] = Math.max(50, Math.min(300, Math.round(pct)));
        widgetSizes = d;
        save();
    }
    function fontPx(name, base) {
        return Math.round(base * fontScale * widgetScale(name));
    }
    function iconPx(name, base) {
        return Math.round(base * iconScale * widgetScale(name));
    }

    // ── Spacers ──
    function isSpacer(name) {
        return String(name).indexOf("spacer-") === 0;
    }
    function spacerSize(name) {
        const v = spacerSizes[name];
        return v === undefined ? 24 : v;
    }
    function setSpacerSize(name, px) {
        const d = Object.assign({}, spacerSizes);
        d[name] = Math.max(0, Math.min(4000, Math.round(px)));
        spacerSizes = d;
        save();
    }
    function addSpacer(zone) {
        const id = "spacer-" + Date.now().toString(36) + Math.floor(Math.random() * 1296).toString(36);
        const key = zone + "Widgets";
        root[key] = root[key].concat([id]);
        setSpacerSize(id, 24);
    }
    function removeWidget(name) {
        leftWidgets = leftWidgets.filter(w => w !== name);
        centerWidgets = centerWidgets.filter(w => w !== name);
        rightWidgets = rightWidgets.filter(w => w !== name);
        const d = Object.assign({}, spacerSizes);
        delete d[name];
        spacerSizes = d;
        save();
    }

    function panelWidthFor(name) {
        const p = panelSizes[name];
        return p && p.width ? p.width : panelWidth;
    }
    function panelHeightFor(name, fallback) {
        const p = panelSizes[name];
        const h = (p && p.height) ? p.height : (fallback || panelMaxHeight);
        return Math.min(h, panelMaxHeight);
    }

    onBarPositionChanged: saveTimer.restart()
    onBarHeightChanged: saveTimer.restart()
    onBarMarginChanged: saveTimer.restart()
    onBarRadiusChanged: saveTimer.restart()
    onBarInsetChanged: saveTimer.restart()
    onBarGapChanged: saveTimer.restart()
    onBarSideMarginChanged: saveTimer.restart()
    onBorderWidthChanged: saveTimer.restart()
    onPanelBorderWidthChanged: saveTimer.restart()
    onBorderUnderlineChanged: saveTimer.restart()
    onWidgetIndicatorChanged: saveTimer.restart()
    onWidgetSpacingChanged: saveTimer.restart()
    onFontScalePctChanged: saveTimer.restart()
    onIconScalePctChanged: saveTimer.restart()
    onIslandsEnabledChanged: saveTimer.restart()
    onIslandPaddingChanged: saveTimer.restart()
    onIslandInsetChanged: saveTimer.restart()
    onIslandRadiusChanged: saveTimer.restart()
    onIslandColorChanged: saveTimer.restart()
    onBarBgChanged: saveTimer.restart()
    onFgColorChanged: saveTimer.restart()
    onAccentColorChanged: saveTimer.restart()
    onBorderColorChanged: saveTimer.restart()
    onPanelBgChanged: saveTimer.restart()
    onHoverColorChanged: saveTimer.restart()
    onOpenColorChanged: saveTimer.restart()
    onFontFamilyChanged: saveTimer.restart()
    onPanelRadiusChanged: saveTimer.restart()
    onGlassStyleChanged: saveTimer.restart()
    onBarGlassChanged: saveTimer.restart()
    onGlassBlurChanged: saveTimer.restart()
    onClockFormatChanged: saveTimer.restart()
    onDateFormatChanged: saveTimer.restart()
    onDateLocaleChanged: saveTimer.restart()
    onWorkspaceCountChanged: saveTimer.restart()
    onWorkspaceStyleChanged: saveTimer.restart()
    onBarDimPctChanged: saveTimer.restart()
    onVolumeIconModeChanged: saveTimer.restart()
    onWeatherLocationChanged: saveTimer.restart()
    onMediaTitleMaxChanged: saveTimer.restart()
    onMediaArtChanged: saveTimer.restart()
    onMediaTitleChanged: saveTimer.restart()
    onMediaArtistChanged: saveTimer.restart()
    onWindowTitleChanged: saveTimer.restart()
    onMediaCavaChanged: saveTimer.restart()
    onMediaIslandChanged: saveTimer.restart()
    onTextModeChanged: saveTimer.restart()
    onValueBracketsChanged: saveTimer.restart()
    onTextCaseChanged: saveTimer.restart()
    onCpuFormatChanged: saveTimer.restart()
    onRamFormatChanged: saveTimer.restart()
    onGpuFormatChanged: saveTimer.restart()
    onDiskFormatChanged: saveTimer.restart()
    onSettingsIconChanged: saveTimer.restart()
    onSettingsIconSizeChanged: saveTimer.restart()
    onToastWidthChanged: saveTimer.restart()
    onToastMinHeightChanged: saveTimer.restart()
    onToastAppFontSizeChanged: saveTimer.restart()
    onToastTitleFontSizeChanged: saveTimer.restart()
    onToastBodyFontSizeChanged: saveTimer.restart()

    Component.onCompleted: {
        Quickshell.execDetached(["mkdir", "-p", root._dir]);
        _ensureAllPlaced();
    }
}
