// ControlCenterPanel.qml - Bedieningspaneel zoals macOS 26 / MacShell / lickintosh: glazen tegels (Cc*.qml) in een raster van 4 kolommen.
// Brede tegels met status (Wi-Fi, Bluetooth, meldingen), een grote Now Playing-tegel, kleine ronde knoppen (Night Shift,
// Keep Awake, opname; rechtsklik opent hun panel), Display- en Sound-sliders over de hele breedte, sysmon, displays. Het glas is Liquid Glass (shader die een momentopname van het scherm
// breekt) of gewone vervaging, te kiezen in Settings.
import QtQuick
import QtQuick.Layouts
import Quickshell
import Quickshell.Networking
import Quickshell.Bluetooth
import Quickshell.Services.Pipewire
import Quickshell.Services.Mpris
import Quickshell.Io
import Qt5Compat.GraphicalEffects

TuiPanel {
    id: cc

    // raster: vier kolommen, rijen van 64 px
    readonly property real gap: 10
    readonly property real unit: (width - 3 * gap) / 4
    readonly property real rowH: 64
    function span(n) {
        return n * unit + (n - 1) * gap;
    }

    // ── netwerk ──
    readonly property var devices: Networking.devices ? Networking.devices.values : []
    readonly property bool wired: devices.some(d => d && d.type === DeviceType.Wired && d.connected)
    readonly property var wifiDev: devices.find(d => d && d.type === DeviceType.Wifi) || null
    readonly property var wifiNet: wifiDev && wifiDev.networks ? wifiDev.networks.values.find(n => n && n.connected) || null : null

    // ── bluetooth ──
    readonly property var adapter: Bluetooth.defaultAdapter
    readonly property bool btOn: adapter ? adapter.enabled : false
    readonly property var btConnected: adapter && adapter.devices ? adapter.devices.values.filter(d => d && d.connected) : []

    // ── geluid ──
    readonly property var sink: Pipewire.defaultAudioSink
    readonly property var audio: sink ? sink.audio : null
    PwObjectTracker {
        objects: cc.sink ? [cc.sink] : []
    }

    // ── nu speelt ──
    readonly property var players: Mpris.players.values || []
    readonly property var player: players.find(p => p && p.isPlaying) || players.find(p => p && p.playbackState !== MprisPlaybackState.Stopped) || null

    // ── Night Shift (hyprsunset) en schermopname (wf-recorder): bijgehouden zolang het panel open staat ──
    property bool nightOn: false
    property bool recOn: false
    Process {
        id: probe
        command: ["sh", "-c", "pgrep -x hyprsunset >/dev/null && echo night; pgrep -x wf-recorder >/dev/null && echo rec; true"]
        stdout: StdioCollector {
            onStreamFinished: {
                cc.nightOn = text.indexOf("night") >= 0;
                cc.recOn = text.indexOf("rec") >= 0;
            }
        }
    }
    Timer {
        interval: 1500
        repeat: true
        running: cc.visible
        triggeredOnStart: true
        onTriggered: probe.running = true
    }
    readonly property string scripts: Quickshell.env("HOME") + "/.config/hypr/scripts/"


    // ── het raster ──
    GridLayout {
        Layout.fillWidth: true
        columns: 4
        columnSpacing: cc.gap
        rowSpacing: cc.gap

        // ── rij 1-2: Wi-Fi en Bluetooth met hun status, naast Now Playing ──
        CcWideTile {
            Layout.row: 0
            Layout.column: 0
            Layout.columnSpan: 2
            Layout.preferredWidth: cc.span(2)
            Layout.preferredHeight: cc.rowH
            icon: cc.wired ? "ethernet" : Networking.wifiEnabled ? "wifi" : "wifi-off"
            title: cc.wired ? "Ethernet" : "Wi-Fi"
            status: cc.wired ? "Connected" : !Networking.wifiEnabled ? "Off" : cc.wifiNet ? cc.wifiNet.name : "Not Connected"
            on: cc.wired || Networking.wifiEnabled
            panel: "wifi"
            onClicked: Networking.wifiEnabled = !Networking.wifiEnabled
        }
        CcWideTile {
            Layout.row: 1
            Layout.column: 0
            Layout.columnSpan: 2
            Layout.preferredWidth: cc.span(2)
            Layout.preferredHeight: cc.rowH
            icon: "bluetooth"
            title: "Bluetooth"
            status: !cc.btOn ? "Off" : cc.btConnected.length === 1 ? (cc.btConnected[0].name || "1 device") : cc.btConnected.length > 1 ? cc.btConnected.length + " devices" : "On"
            on: cc.btOn
            panel: "bluetooth"
            onClicked: if (cc.adapter)
                cc.adapter.enabled = !cc.adapter.enabled
        }

        // ── Now Playing: grote tegel, 2×2 ──
        Item {
            id: np
            Layout.row: 0
            Layout.column: 2
            Layout.columnSpan: 2
            Layout.rowSpan: 2
            Layout.preferredWidth: cc.span(2)
            Layout.preferredHeight: 2 * cc.rowH + cc.gap
            scale: npTile.pressed ? 0.97 : 1
            Behavior on scale {
                NumberAnimation {
                    duration: 200
                    easing.type: Easing.OutBack
                    easing.overshoot: 2.4
                }
            }
            CcTile {
                id: npTile
                anchors.fill: parent
                radius: 30
                onClicked: BarState.open(Config.mediaIsland ? "media" : "volume")
            }

            Item {
                id: art
                x: 14
                y: 14
                width: 48
                height: 48
                Image {
                    id: artImg
                    anchors.fill: parent
                    source: cc.player && cc.player.trackArtUrl ? cc.player.trackArtUrl : ""
                    fillMode: Image.PreserveAspectCrop
                    asynchronous: true
                    visible: false
                }
                Rectangle {
                    id: artMask
                    anchors.fill: parent
                    radius: 10
                    visible: false
                }
                OpacityMask {
                    anchors.fill: parent
                    source: artImg
                    maskSource: artMask
                    visible: artImg.status === Image.Ready
                }
                Rectangle {
                    anchors.fill: parent
                    visible: artImg.status !== Image.Ready
                    radius: 10
                    color: "#2effffff"
                    Icon {
                        anchors.centerIn: parent
                        name: "music"
                        size: 22
                        color: Tui.text
                    }
                }
            }
            Column {
                x: 14
                y: art.y + art.height + 8
                width: parent.width - 28
                Text {
                    width: parent.width
                    text: cc.player ? (cc.player.trackTitle || cc.player.identity || "") : "Now Playing"
                    elide: Text.ElideRight
                    color: cc.player ? Tui.text : Tui.dim
                    font.family: Tui.family
                    font.pixelSize: cc.player ? 13 : 12
                    font.weight: cc.player ? Font.DemiBold : Tui.dimWeight
                }
                Text {
                    visible: cc.player !== null
                    width: parent.width
                    text: cc.player ? (cc.player.trackArtist || "") : ""
                    elide: Text.ElideRight
                    color: Tui.dim
                    font.family: Tui.family
                    font.pixelSize: 11
                    font.weight: Tui.dimWeight
                }
            }
            Row {
                anchors.horizontalCenter: parent.horizontalCenter
                anchors.bottom: parent.bottom
                anchors.bottomMargin: 8
                spacing: 4
                SIconBtn {
                    implicitWidth: 34
                    implicitHeight: 30
                    icon: "prev"
                    iconSize: 16
                    enabled: cc.player !== null && cc.player.canGoPrevious
                    onActivated: {
                        // na 3 s zelf naar het begin: Spotify meldt de herstart niet, dan liep de positie door
                        if (cc.player.canSeek && cc.player.positionSupported && cc.player.position > 3)
                            cc.player.position = 0;
                        else
                            cc.player.previous();
                    }
                }
                SIconBtn {
                    implicitWidth: 34
                    implicitHeight: 30
                    icon: cc.player && cc.player.isPlaying ? "pause" : "play"
                    iconSize: 18
                    enabled: cc.player !== null
                    onActivated: cc.player.togglePlaying()
                }
                SIconBtn {
                    implicitWidth: 34
                    implicitHeight: 30
                    icon: "next"
                    iconSize: 16
                    enabled: cc.player !== null && cc.player.canGoNext
                    onActivated: cc.player.next()
                }
            }
        }

        // ── rij 3: meldingen (niet storen), Night Shift, Keep Awake ──
        CcWideTile {
            Layout.row: 2
            Layout.column: 0
            Layout.columnSpan: 2
            Layout.preferredWidth: cc.span(2)
            Layout.preferredHeight: cc.rowH
            icon: Notifications.dndEnabled ? "bell-off" : "bell"
            title: Notifications.dndEnabled ? "Do Not Disturb" : "Notifications"
            status: Notifications.dndEnabled ? "On" : Notifications.count === 0 ? "None" : Notifications.count === 1 ? "1 new" : Notifications.count + " new"
            on: Notifications.dndEnabled
            onColor: "#5e5ce6"
            panel: "notifications"
            onClicked: Notifications.toggleDnd()
        }
        CcSmallTile {
            Layout.row: 2
            Layout.column: 2
            Layout.preferredWidth: cc.span(1)
            Layout.preferredHeight: cc.rowH
            icon: "sunset"
            on: cc.nightOn
            onColor: "#ff9f0a"
            panel: "brightness"
            onClicked: {
                cc.nightOn = !cc.nightOn;
                Quickshell.execDetached([cc.scripts + "nightlight.sh", cc.nightOn ? "force" : "off"]);
            }
        }
        CcSmallTile {
            Layout.row: 2
            Layout.column: 3
            Layout.preferredWidth: cc.span(1)
            Layout.preferredHeight: cc.rowH
            icon: "coffee"
            on: BarState.keepAwake
            onColor: "#ff9f0a"
            onClicked: BarState.keepAwake = !BarState.keepAwake
        }

        // ── rij 4-5: Display en Sound over de hele breedte ──
        CcSliderTile {
            Layout.row: 3
            Layout.column: 0
            Layout.columnSpan: 4
            Layout.preferredWidth: cc.span(4)
            Layout.preferredHeight: cc.rowH
            visible: Osd.brightness >= 0
            title: "Display"
            panel: "brightness"
            CcSlider {
                anchors.fill: parent
                leftIcon: "sun"
                rightIcon: "sun"
                hot: parent.parent.hovered
                value: Math.max(0, Osd.brightness) / 100
                onMoved: v => Osd.setBrightness(v * 100)
            }
        }
        CcSliderTile {
            Layout.row: 4
            Layout.column: 0
            Layout.columnSpan: 4
            Layout.preferredWidth: cc.span(4)
            Layout.preferredHeight: cc.rowH
            title: "Sound"
            panel: "volume"
            CcSlider {
                anchors.fill: parent
                leftIcon: !cc.audio || cc.audio.muted ? "volume-x" : "volume-0"
                rightIcon: "volume-2"
                hot: parent.parent.hovered
                value: cc.audio && !cc.audio.muted ? Math.min(1, cc.audio.volume || 0) : 0
                onMoved: v => {
                    if (!cc.audio)
                        return;
                    cc.audio.muted = false;
                    cc.audio.volume = v;
                }
            }
        }

        // ── rij 6: sysmon, schermopname, power ──
        Item {
            Layout.row: 5
            Layout.column: 0
            Layout.columnSpan: 2
            Layout.preferredWidth: cc.span(2)
            Layout.preferredHeight: cc.rowH
            scale: smTile.pressed ? 0.97 : 1
            Behavior on scale {
                NumberAnimation {
                    duration: 200
                    easing.type: Easing.OutBack
                    easing.overshoot: 2.4
                }
            }
            CcTile {
                id: smTile
                anchors.fill: parent
                onClicked: BarState.open("sysmon")
            }
            Grid {
                anchors.centerIn: parent
                columns: 2
                columnSpacing: 22
                rowSpacing: 2
                Repeater {
                    model: [["CPU", SysStats.cpu], ["GPU", SysStats.gpu], ["RAM", SysStats.ram], ["Disk", SysStats.disk]]
                    delegate: Row {
                        required property var modelData
                        spacing: 6
                        Text {
                            width: 32
                            text: modelData[0]
                            color: Tui.dim
                            font.family: Tui.family
                            font.pixelSize: 11
                            font.weight: Tui.dimWeight
                        }
                        Text {
                            text: modelData[1].known ? modelData[1].value + "%" : "–"
                            color: Tui.text
                            font.family: Tui.family
                            font.pixelSize: 13
                            font.weight: Font.DemiBold
                            font.features: ({ "tnum": 1 })
                        }
                    }
                }
            }
        }
        // opname: regio kiezen (slurp) en opnemen, of de lopende opname stoppen; het panel gaat dicht zodat slurp het scherm heeft
        CcSmallTile {
            Layout.row: 5
            Layout.column: 2
            Layout.preferredWidth: cc.span(1)
            Layout.preferredHeight: cc.rowH
            icon: "record"
            on: cc.recOn
            onColor: "#ff453a"
            onClicked: {
                BarState.close();
                Quickshell.execDetached([cc.scripts + "record.sh"]);
            }
        }
        CcSmallTile {
            Layout.row: 5
            Layout.column: 3
            Layout.preferredWidth: cc.span(1)
            Layout.preferredHeight: cc.rowH
            icon: "power"
            onClicked: BarState.open("power")
        }

        // ── rij 7: displays en settings ──
        CcWideTile {
            Layout.row: 6
            Layout.column: 0
            Layout.columnSpan: 2
            Layout.preferredWidth: cc.span(2)
            Layout.preferredHeight: cc.rowH
            icon: "monitor"
            title: "Displays"
            status: Quickshell.screens.length === 1 ? "1 Display" : Quickshell.screens.length + " Displays"
            panel: "monitors"
            onClicked: BarState.open("monitors")
        }
        CcWideTile {
            Layout.row: 6
            Layout.column: 2
            Layout.columnSpan: 2
            Layout.preferredWidth: cc.span(2)
            Layout.preferredHeight: cc.rowH
            icon: "gear"
            title: "Settings"
            status: "Bar & panels"
            onClicked: BarState.open("settings")
        }
    }
}
