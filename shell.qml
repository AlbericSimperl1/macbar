// shell.qml
import QtQuick
import Quickshell
import Quickshell.Wayland
import Quickshell.Hyprland
import Quickshell.Io
import QtQuick.Effects

ShellRoot {
    id: root

    // singletons laden pas bij eerste gebruik: Osd moet altijd draaien (watchers + IPC)
    readonly property var osd: Osd
    readonly property var reminders: Reminders
    readonly property var timers: Timers   // wekkers moeten ook afgaan als het timerpanel nooit open was

    // a click anywhere outside the bars/panels (any screen) closes the open panel
    HyprlandFocusGrab {
        active: BarState.panelOpen
        windows: bars.instances.map(s => s.bar)
        onCleared: BarState.close()
    }

    Variants {
        id: bars
        model: Quickshell.screens

        delegate: Scope {
            id: perScreen
            required property var modelData
            readonly property var bar: win

            NotificationToast {
                screen: perScreen.modelData
            }

            PanelWindow {
                id: win
                screen: perScreen.modelData
                color: "transparent"

                // Top (not Overlay): Hyprland hides Top-layer surfaces behind fullscreen windows
                WlrLayershell.namespace: "macmac-bar"   // eigen layer_rule in Hyprland (xray)
                WlrLayershell.layer: WlrLayer.Top
                WlrLayershell.keyboardFocus: WlrKeyboardFocus.OnDemand

                // ── geometry helpers (ALWAYS referenced as win.* from child objects) ──
                readonly property string pos: Config.barPosition
                readonly property bool horizontal: pos === "top" || pos === "bottom"
                // bar thickness = content height + border on the thick-axis sides, so the border grows outward instead of eating the content
                readonly property real bt: Config.barHeight + (horizontal ? bwOn("top") + bwOn("bottom") : bwOn("left") + bwOn("right"))
                function bwOn(s) {
                    return barBorderSides.indexOf(s) >= 0 ? Config.borderWidth : 0;
                }

                // side margin is applied to the bar surface (not the window) so panels keep full room
                readonly property real sideM: Math.max(0, Math.min(Config.barSideMargin, (horizontal ? width : height) / 2 - 60))

                readonly property real barX: horizontal ? sideM : (pos === "left" ? 0 : width - bt)
                readonly property real barY: horizontal ? (pos === "top" ? 0 : height - bt) : sideM
                readonly property real barW: horizontal ? Math.max(0, width - 2 * sideM) : bt
                readonly property real barH: horizontal ? bt : Math.max(0, height - 2 * sideM)

                // the shared panel state only renders on the screen it was opened from
                readonly property bool panelHere: BarState.panelOpen && BarState.screenName === perScreen.modelData.name

                // bar zonder glas naast glazen panels: de panels zweven altijd 4px onder de bar
                readonly property real gap: Config.glassStyle === "liquid" && !Config.barGlass ? 4 : Config.barGap

                readonly property real panelW: Config.panelWidthFor(BarState.activePanel)
                readonly property real contentH: {
                    switch (BarState.activePanel) {
                    case "bluetooth":
                        return bluetoothPanel.neededHeight;
                    case "wifi":
                        return wifiPanel.neededHeight;
                    case "notifications":
                        return notificationPanel.neededHeight;
                    case "power":
                        return powerPanel.neededHeight;
                    case "brightness":
                        return brightnessPanel.neededHeight;
                    case "monitors":
                        return monitorsPanel.neededHeight;
                    case "volume":
                        return volumePanel.neededHeight;
                    case "media":
                        return mediaPanel.neededHeight;
                    case "sysmon":
                        return sysmonPanel.neededHeight;
                    case "calendar":
                    case "reminders":
                        return calendarPanel.neededHeight;
                    case "controlcenter":
                        return controlCenter.neededHeight;
                    case "weather":
                        return weatherPanel.neededHeight;
                    case "timer":
                        return timerPanel.neededHeight;
                    case "settings":
                        return Config.panelHeightFor("settings", 620);
                    }
                    return 0;
                }
                readonly property real panelH: BarState.activePanel === "settings" ? Config.panelHeightFor("settings", 620) : (Config.panelsAutoSize ? Math.min(Config.panelMaxHeight, Math.max(Config.panelMinHeight, contentH + 24)) : Config.panelHeightFor(BarState.activePanel, Config.panelMaxHeight))

                // via een sneltoets opent een panel midden op het scherm in plaats van tegen de bar
                readonly property bool centered: panelHere && !BarState.fromBar
                readonly property real screenW: perScreen.modelData.width
                readonly property real screenH: perScreen.modelData.height

                readonly property real panelX: {
                    if (centered) {
                        const c = -margins.left + (screenW - panelW) / 2;
                        return horizontal ? c : pos === "left" ? Math.max(bt + gap, c) : Math.min(width - bt - gap - panelW, c);
                    }
                    if (horizontal) {
                        const inset = Config.panelRadius + 2;
                        const maxLeft = width - inset - panelW;
                        return Math.max(inset, Math.min(BarState.clickX - panelW / 2, maxLeft));
                    }
                    return pos === "left" ? bt + win.gap : width - bt - win.gap - panelW;
                }
                readonly property real panelY: {
                    if (centered) {
                        const c = -margins.top + (screenH - panelH) / 2;
                        return !horizontal ? c : pos === "top" ? Math.max(bt + gap, c) : Math.min(height - bt - gap - panelH, c);
                    }
                    if (horizontal)
                        return pos === "top" ? bt + win.gap : height - bt - win.gap - panelH;
                    const inset = Config.panelRadius + 2;
                    const maxTop = height - inset - panelH;
                    return Math.max(inset, Math.min(BarState.clickY - panelH / 2, maxTop));
                }

                // border sides: "pos" is the screen-edge side, "inner" faces the panels, "ends" are the two bar ends
                readonly property string inner: ({ top: "bottom", bottom: "top", left: "right", right: "left" })[pos]
                readonly property var ends: horizontal ? ["left", "right"] : ["top", "bottom"]
                readonly property var barBorderSides: Config.borderUnderline ? [inner] : [inner].concat(Config.barMargin > 0 ? [pos] : [], sideM > 0 ? ends : [])
                readonly property var panelBorderSides: centered ? ["top", "bottom", "left", "right"] : ends.concat([inner], !Config.borderUnderline && win.gap > 0 ? [pos] : [])
                // a panel touching the bar opens the bar's inner line so both outlines read as one
                readonly property bool panelJoined: panelHere && win.gap === 0 && !centered

                anchors.top: horizontal ? (pos === "top") : true
                anchors.bottom: horizontal ? (pos === "bottom") : true
                anchors.left: horizontal ? true : (pos === "left")
                anchors.right: horizontal ? true : (pos === "right")

                margins.top: pos === "top" ? Config.barMargin : 0
                margins.bottom: pos === "bottom" ? Config.barMargin : 0
                margins.left: pos === "left" ? Config.barMargin : 0
                margins.right: pos === "right" ? Config.barMargin : 0

                exclusiveZone: bt + 2

                // altijd schermvullend (mask laat klikken door): meegroeien bij het openen toonde eerst een paar frames uitgerekte strepen
                implicitHeight: horizontal ? screenH - Config.barMargin : 0
                implicitWidth: horizontal ? 0 : screenW - Config.barMargin

                mask: Region {
                    Region {
                        x: win.barX
                        y: win.barY
                        width: win.barW
                        height: win.barH
                    }
                    Region {
                        x: win.panelX
                        y: win.panelY
                        width: win.panelHere ? win.panelW : 0
                        height: win.panelHere ? win.panelH : 0
                    }
                }

                BackgroundEffect.blurRegion: Region {
                    Region {
                        x: win.barX
                        y: win.barY
                        width: win.barGlass ? 0 : win.barW
                        height: win.barGlass ? 0 : win.barH
                        radius: Config.barRadius
                    }
                    Region {
                        x: win.panelX
                        y: win.panelY
                        width: win.panelHere && !win.liquidPanel ? win.panelW : 0
                        height: win.panelHere && !win.liquidPanel ? win.panelH : 0
                        radius: Config.panelRadius
                    }
                }

                property bool hovered: false

                // ── Liquid Glass: één momentopname van het hele scherm, genomen terwijl de muis op de bar staat
                // (dus voor het panel opengaat, zodat het niet in zijn eigen glas staat). De tegels breken die foto.
                // Zonder verse foto (bv. geopend via IPC) valt het Bedieningspaneel terug op gewone vervaging.
                property bool snapOk: false
                // het glas van de tegels leest dit via BarState; alleen het venster waar het panel open staat zet het
                Binding {
                    target: BarState
                    property: "glassLiquid"
                    value: win.liquidPanel
                    when: win.panelHere
                }
                Binding {
                    target: BarState
                    property: "glassBackdrop"
                    value: snapBlur
                    when: win.panelHere
                }
                // alle panels (ook het Bedieningspaneel): Liquid Glass zodra er een verse foto is, het panel is dan één grote glasplaat
                readonly property bool liquidPanel: panelHere && Config.glassStyle === "liquid" && snapOk
                // de bar is Liquid Glass (tenzij uitgezet): hij breekt de wallpaper (er staan nooit vensters achter de bar, exclusive zone)
                property string wallpaper: ""
                property string wallResize: "crop:center"   // zoals awww hem tekent: crop:<gravity> | fit | stretch | no
                readonly property bool barGlass: Config.barGlass && Config.glassStyle === "liquid" && wallImg.status === Image.Ready
                // panel tegen de bar (gap 0): bar en panel worden één glasplaat met holle hoeken waar ze elkaar raken
                readonly property bool joinGlass: barGlass && liquidPanel && panelJoined
                Process {
                    id: wallQuery
                    // awww query geeft het pad; hoe awww schaalt (en bij crop welk stuk hij houdt) staat alleen in zijn cache
                    command: ["sh", "-c", "awww query; for f in \"$HOME\"/.cache/awww/*/\"$0\"; do tr '\\0' '\\n' < \"$f\"; done", perScreen.modelData.name]
                    running: Config.glassStyle === "liquid"
                    stdout: StdioCollector {
                        // regel: ": DP-3: 3440x1440, scale: 1, currently displaying: image: /pad/naar.jpg"
                        onStreamFinished: {
                            const l = text.split("\n").find(s => s.indexOf(" " + perScreen.modelData.name + ":") >= 0 && s.indexOf("image: ") >= 0);
                            win.wallpaper = l ? "file://" + encodeURI(l.split("image: ")[1].trim()) : "";
                            const r = text.split("\n").find(s => /^(crop:|fit|stretch|no$)/.test(s));
                            win.wallResize = r || "crop:center";
                        }
                    }
                }
                // de foto is alleen bruikbaar als hij genomen is voor het panel openging; wisselen tussen panels houdt hem
                Connections {
                    target: BarState
                    // sneltoets: BarState wacht even met openen zodat deze foto er eerst is
                    function onGrabRequested(name) {
                        if (name === perScreen.modelData.name)
                            screenSnap.grab();
                    }
                    function onPanelOpenChanged() {
                        if (BarState.panelOpen)
                            win.snapOk = screenSnap.hasContent && Date.now() - screenSnap.takenAt < 3000;
                    }
                }

                Timer {
                    id: closeTimer
                    interval: 200
                    onTriggered: {
                        if (!win.hovered)
                            BarState.close();
                    }
                }

                onHoveredChanged: {
                    if (hovered)
                        closeTimer.stop();
                    else if (win.panelHere && !win.centered && BarState.activePanel !== "settings")   // midden op het scherm, en Settings altijd: sluit met een klik ernaast of esc
                        closeTimer.start();
                }

                Item {
                    id: windowRoot
                    anchors.fill: parent

                    // wat het glas breekt: schermgroot, op schermcoördinaat 0,0; nooit zelf getekend, alleen gelezen door het glas
                    Item {
                        id: backdrop
                        x: -win.margins.left
                        y: -win.margins.top
                        width: perScreen.modelData.width
                        height: perScreen.modelData.height
                        opacity: 0

                        // de momentopname
                        ScreencopyView {
                            id: screenSnap
                            anchors.fill: parent
                            captureSource: Config.glassStyle === "liquid" ? perScreen.modelData : null
                            live: false
                            paintCursor: false
                            property real takenAt: 0
                            function grab() {
                                if (captureSource && !BarState.panelOpen) {
                                    captureFrame();
                                    takenAt = Date.now();
                                }
                            }
                        }
                        // op de plek van de bar de wallpaper: de momentopname bevat daar de bar zelf, en die zou zichzelf breken
                        Item {
                            x: win.barX - backdrop.x
                            y: win.barY - backdrop.y
                            width: win.barW
                            height: win.barH
                            clip: true
                            Image {
                                id: wallImg
                                x: -parent.x
                                y: -parent.y
                                width: backdrop.width
                                height: backdrop.height
                                source: win.wallpaper
                                // zelfde uitsnede als awww, anders staat er in de bar een ander stuk van de foto dan eronder
                                readonly property string grav: win.wallResize.startsWith("crop:") ? win.wallResize.slice(5) : "center"
                                fillMode: win.wallResize === "fit" ? Image.PreserveAspectFit : win.wallResize === "stretch" ? Image.Stretch : win.wallResize === "no" ? Image.Pad : Image.PreserveAspectCrop
                                horizontalAlignment: grav.endsWith("left") ? Image.AlignLeft : grav.endsWith("right") ? Image.AlignRight : Image.AlignHCenter
                                verticalAlignment: grav.startsWith("top") ? Image.AlignTop : grav.startsWith("bottom") ? Image.AlignBottom : Image.AlignVCenter
                                sourceSize: Qt.size(width, height)
                                asynchronous: true
                            }
                        }
                    }
                    // zoals MacShell: het stuk van de foto rond het panel, eerst echt vervaagd (Gaussisch), dan pas door het glas gebroken
                    ShaderEffectSource {
                        id: snapCrop
                        sourceItem: win.barGlass || win.liquidPanel ? backdrop : null
                        hideSource: true
                        live: true
                        visible: false
                        // binnen de foto blijven: daarbuiten is alles doorzichtig, en dat maakte het glas aan de schermrand
                        // doorzichtig (de tegels leken rechts afgekapt als het panel tegen de rand stond)
                        // zonder glaspanel alleen de bar: daar ligt overal wallpaper onder, ook als de foto oud is
                        readonly property bool wide: win.liquidPanel
                        readonly property real x0: Math.max(0, (wide ? Math.min(win.barX, win.panelX - 20) : win.barX) - backdrop.x)
                        readonly property real y0: Math.max(0, (wide ? Math.min(win.barY, win.panelY - 20) : win.barY) - backdrop.y)
                        readonly property real x1: Math.min(backdrop.width, (wide ? Math.max(win.barX + win.barW, win.panelX + win.panelW + 20) : win.barX + win.barW) - backdrop.x)
                        readonly property real y1: Math.min(backdrop.height, (wide ? Math.max(win.barY + win.barH, win.panelY + win.panelH + 20) : win.barY + win.barH) - backdrop.y)
                        sourceRect: Qt.rect(x0, y0, x1 - x0, y1 - y0)
                    }
                    MultiEffect {
                        id: snapBlurFx
                        source: snapCrop
                        width: snapCrop.sourceRect.width
                        height: snapCrop.sourceRect.height
                        blurEnabled: true
                        blurMax: 64
                        blur: Config.glassBlur / 100
                        autoPaddingEnabled: false
                        visible: false
                    }
                    // wat het glas leest: staat op dezelfde plek als het uitgesneden stuk, in venstercoördinaten
                    ShaderEffectSource {
                        id: snapBlur
                        x: snapCrop.sourceRect.x + backdrop.x
                        y: snapCrop.sourceRect.y + backdrop.y
                        width: snapCrop.sourceRect.width
                        height: snapCrop.sourceRect.height
                        sourceItem: win.barGlass || win.liquidPanel ? snapBlurFx : null
                        live: true
                        visible: false
                    }
                    Timer {
                        interval: 600
                        repeat: true
                        running: barHover.hovered && !BarState.panelOpen && Config.glassStyle === "liquid"
                        onTriggered: screenSnap.grab()
                    }

                    HoverHandler {
                        onHoveredChanged: win.hovered = hovered
                    }

                    // de bar als glasplaat (onder de bar en het panel); met een panel ertegen groeit het panel eraan vast
                    CcGlass {
                        visible: win.barGlass
                        liquid: true
                        backdrop: snapBlur
                        // langs schermranden waar de bar tegenaan ligt loopt het glas door, zodat alleen de vrije rand een glasrand krijgt
                        readonly property bool flush: Config.barMargin === 0
                        readonly property real eL: (win.horizontal ? win.sideM === 0 : win.pos === "left" && flush) ? 40 : 0
                        readonly property real eR: (win.horizontal ? win.sideM === 0 : win.pos === "right" && flush) ? 40 : 0
                        readonly property real eT: (win.horizontal ? win.pos === "top" && flush : win.sideM === 0) ? 40 : 0
                        readonly property real eB: (win.horizontal ? win.pos === "bottom" && flush : win.sideM === 0) ? 40 : 0
                        x: win.barX - eL
                        y: win.barY - eT
                        width: win.barW + eL + eR
                        height: win.barH + eT + eB
                        radius: Config.barRadius
                        tint: 0.45
                        rim: 0.2          // de onderrand van de bar was te fel
                        ringW: win.joinGlass ? -0.8 : 0   // rand enkel rond een open panel
                        bezel: Math.min(win.bt * 0.6, 26)
                        // het panel, doorgetrokken tot de buitenkant van de bar zodat er geen naad tussen zit
                        join: {
                            if (!win.joinGlass)
                                return Qt.rect(0, 0, 0, 0);
                            const px = win.panelX - x, py = win.panelY - y;
                            switch (win.pos) {
                            case "top":
                                return Qt.rect(px, 0, win.panelW, py + win.panelH);
                            case "bottom":
                                return Qt.rect(px, py, win.panelW, height - py);
                            case "left":
                                return Qt.rect(0, py, px + win.panelW, win.panelH);
                            }
                            return Qt.rect(px, py, width - px, win.panelH);
                        }
                        joinRadius: Config.panelRadius
                        fillet: Config.panelRadius
                    }

                    Rectangle {
                        id: barSurface
                        x: win.barX
                        y: win.barY
                        width: win.barW
                        height: win.barH
                        color: win.barGlass ? "transparent" : Config.barBg
                        radius: Config.barRadius

                        Border {
                            visible: !win.barGlass
                            anchors.fill: parent
                            radius: Config.barRadius
                            sides: win.barBorderSides
                            cutSide: win.panelJoined ? win.inner : ""
                            cutFrom: (win.horizontal ? win.panelX - win.barX : win.panelY - win.barY) + Config.panelBorderWidth
                            cutTo: (win.horizontal ? win.panelX + win.panelW - win.barX : win.panelY + win.panelH - win.barY) - Config.panelBorderWidth
                        }

                        HoverHandler {
                            id: barHover
                            onHoveredChanged: if (hovered) {
                                screenSnap.grab();
                                wallQuery.running = Config.glassStyle === "liquid";   // nieuwe wallpaper oppikken
                            }
                        }

                        // empty bar space closes the panel; widgets sit on top and take their own clicks
                        MouseArea {
                            anchors.fill: parent
                            enabled: BarState.panelOpen
                            onClicked: BarState.close()
                        }

                        Item {
                            anchors.fill: parent
                            anchors.leftMargin: (win.horizontal ? Config.barInset : 0) + win.bwOn("left")
                            anchors.rightMargin: (win.horizontal ? Config.barInset : 0) + win.bwOn("right")
                            anchors.topMargin: (win.horizontal ? 0 : Config.barInset) + win.bwOn("top")
                            anchors.bottomMargin: (win.horizontal ? 0 : Config.barInset) + win.bwOn("bottom")
                            // dim the whole bar content while another monitor has focus
                            readonly property var monitor: Hyprland.monitorFor(perScreen.modelData)
                            opacity: monitor && !monitor.focused ? 1 - Config.barDimPct / 100 : 1

                            BarContent {
                                anchors.fill: parent
                            }
                        }
                    }

                    Rectangle {
                        id: panelSurface
                        x: win.panelX
                        y: win.panelY
                        width: win.panelW
                        height: win.panelH
                        visible: win.panelHere
                        color: win.liquidPanel ? "transparent" : Config.panelBg
                        radius: Config.panelRadius
                        clip: true

                        // Liquid Glass: licht dat van boven op het glas valt, en een heldere binnenrand
                        Rectangle {
                            visible: !win.liquidPanel
                            anchors.fill: parent
                            radius: Config.panelRadius
                            gradient: Gradient {
                                GradientStop {
                                    position: 0
                                    color: "#14ffffff"
                                }
                                GradientStop {
                                    position: 0.35
                                    color: "#05ffffff"
                                }
                                GradientStop {
                                    position: 1
                                    color: "#00ffffff"
                                }
                            }
                        }
                        Rectangle {
                            visible: !win.liquidPanel
                            anchors.fill: parent
                            anchors.margins: Config.panelBorderWidth
                            radius: Math.max(0, Config.panelRadius - Config.panelBorderWidth)
                            color: "transparent"
                            border.width: 1
                            border.color: "#0fffffff"
                        }

                        // Liquid Glass: het panel zelf is één glasplaat, ook bij het Bedieningspaneel
                        CcGlass {
                            visible: win.liquidPanel && !win.joinGlass
                            anchors.fill: parent
                            radius: Config.panelRadius
                            tint: 0.45
                        }

                        Border {
                            visible: !win.liquidPanel
                            anchors.fill: parent
                            radius: Config.panelRadius
                            sides: win.panelBorderSides
                            borderWidth: Config.panelBorderWidth
                        }

                        Item {
                            anchors.fill: parent
                            anchors.margins: 12

                            BluetoothPanel2 {
                                id: bluetoothPanel
                                anchors.fill: parent
                                visible: BarState.activePanel === "bluetooth"
                            }

                            WifiPanel {
                                id: wifiPanel
                                anchors.fill: parent
                                visible: BarState.activePanel === "wifi"
                            }

                            NotificationPanel {
                                id: notificationPanel
                                anchors.fill: parent
                                visible: BarState.activePanel === "notifications"
                            }

                            PowerPanel {
                                id: powerPanel
                                anchors.fill: parent
                                visible: BarState.activePanel === "power"
                            }

                            BrightnessPanel {
                                id: brightnessPanel
                                anchors.fill: parent
                                visible: BarState.activePanel === "brightness"
                            }

                            MonitorsPanel {
                                id: monitorsPanel
                                anchors.fill: parent
                                visible: BarState.activePanel === "monitors"
                            }

                            VolumePanel {
                                id: volumePanel
                                anchors.fill: parent
                                visible: BarState.activePanel === "volume"
                            }

                            // media los van volume: alleen Now Playing
                            TuiPanel {
                                id: mediaPanel
                                anchors.fill: parent
                                visible: BarState.activePanel === "media"
                                MediaPane {}
                            }

                            SysmonPanel {
                                id: sysmonPanel
                                anchors.fill: parent
                                visible: BarState.activePanel === "sysmon"
                            }

                            CalendarPanel {
                                id: calendarPanel
                                anchors.fill: parent
                                visible: BarState.activePanel === "calendar" || BarState.activePanel === "reminders"
                            }

                            ControlCenterPanel {
                                id: controlCenter
                                anchors.fill: parent
                                visible: BarState.activePanel === "controlcenter"
                            }

                            TimerPanel {
                                id: timerPanel
                                anchors.fill: parent
                                visible: BarState.activePanel === "timer"
                            }

                            WeatherPanel {
                                id: weatherPanel
                                anchors.fill: parent
                                visible: BarState.activePanel === "weather"
                            }

                            SettingsPanel {
                                id: settingsPanel
                                anchors.fill: parent
                                visible: BarState.activePanel === "settings"
                            }
                        }
                    }
                }
            }
        }
    }
}
