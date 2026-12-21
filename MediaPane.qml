// MediaPane.qml - Now Playing als pane in het volumepanel: hoes, titel, artiest, bediening, zoekbalk en (bij meer dan één) de spelers
import QtQuick
import QtQuick.Layouts
import Quickshell.Services.Mpris
import Qt5Compat.GraphicalEffects

TuiPane {
    id: root

    readonly property int artSize: 112

    readonly property var players: Mpris.players.values || []
    // gekozen bij de spelers; anders wat speelt, anders de eerste die niet gestopt is
    property var chosen: null
    readonly property var activePlayer: {
        if (chosen && players.indexOf(chosen) >= 0)
            return chosen;
        return players.find(p => p && p.isPlaying) || players.find(p => p && p.playbackState !== MprisPlaybackState.Stopped) || players[0] || null;
    }

    function nameOf(p) {
        return String(p.identity || p.desktopEntry || "Player");
    }

    readonly property bool hasPlayer: activePlayer !== null
    readonly property bool isPlaying: hasPlayer && activePlayer.isPlaying
    readonly property bool canControl: hasPlayer && activePlayer.canControl
    readonly property string artUrl: hasPlayer && activePlayer.trackArtUrl ? activePlayer.trackArtUrl : ""
    readonly property real trackLength: hasPlayer && activePlayer.lengthSupported ? Math.max(0, activePlayer.length) : 0
    readonly property bool canSeek: hasPlayer && activePlayer.canSeek && trackLength > 0
    property real trackPosition: 0

    visible: hasPlayer
    title: hasPlayer ? nameOf(activePlayer) + " · " + (isPlaying ? "Playing" : "Paused") : ""

    function formatTime(s) {
        s = Math.max(0, Math.floor(s));
        const m = Math.floor(s / 60);
        const r = s % 60;
        return m + ":" + (r < 10 ? "0" : "") + r;
    }

    function syncPosition() {
        if (!activePlayer || !activePlayer.positionSupported) {
            trackPosition = 0;
            return;
        }
        trackPosition = Math.max(0, activePlayer.position);
    }

    Timer {
        interval: 500
        repeat: true
        running: root.hasPlayer && root.visible
        triggeredOnStart: true // direct juiste positie bij openen van het panel
        onTriggered: root.syncPosition()
    }

    Connections {
        target: root.activePlayer
        enabled: root.activePlayer !== null
        function onPositionChanged() {
            root.syncPosition();
        }
        function onTrackTitleChanged() {
            root.syncPosition();
        }
    }

    ColumnLayout {
        Layout.fillWidth: true
        Layout.margins: 6
        spacing: 10

        RowLayout {
            Layout.fillWidth: true
            spacing: 16

            Item {
                Layout.preferredWidth: root.artSize
                Layout.preferredHeight: root.artSize

                Image {
                    id: albumArt
                    anchors.fill: parent
                    source: root.artUrl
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
                    source: albumArt
                    maskSource: artMask
                    visible: albumArt.status === Image.Ready && root.artUrl !== ""
                }
                Rectangle {
                    anchors.fill: parent
                    visible: albumArt.status !== Image.Ready || root.artUrl === ""
                    radius: 10
                    color: "#1d1d1f"
                    border.width: 1
                    border.color: Tui.rule
                    Icon {
                        anchors.centerIn: parent
                        name: "music"
                        size: 36
                        color: Tui.dim
                    }
                }
            }

            ColumnLayout {
                Layout.fillWidth: true
                Layout.preferredHeight: root.artSize
                spacing: 2

                Text {
                    Layout.fillWidth: true
                    text: root.hasPlayer ? (root.activePlayer.trackTitle || "Nothing Playing") : ""
                    elide: Text.ElideRight
                    color: Tui.text
                    font.family: Tui.family
                    font.pixelSize: 22
                    font.bold: true
                }
                Text {
                    visible: text !== ""
                    Layout.fillWidth: true
                    text: root.hasPlayer ? (root.activePlayer.trackArtist || "") : ""
                    elide: Text.ElideRight
                    color: Tui.text
                    font.family: Tui.family
                    font.pixelSize: Tui.size
                }
                Text {
                    visible: text !== ""
                    Layout.fillWidth: true
                    text: root.hasPlayer ? (root.activePlayer.trackAlbum || "") : ""
                    elide: Text.ElideRight
                    color: Tui.dim
                    font.family: Tui.family
                    font.pixelSize: Tui.size - 1
                    font.weight: Tui.dimWeight
                }
                Item {
                    Layout.fillHeight: true
                }

                RowLayout {
                    spacing: 4

                    SIconBtn {
                        icon: "shuffle"
                        toggle: true
                        active: root.hasPlayer && root.activePlayer.shuffle
                        enabled: root.canControl && root.activePlayer.shuffleSupported
                        onActivated: root.activePlayer.shuffle = !root.activePlayer.shuffle
                    }
                    SIconBtn {
                        icon: "prev"
                        enabled: root.canControl
                        onActivated: {
                            // na 3 s herstart "vorige" het nummer; Spotify meldt die sprong niet, dus zelf naar 0 zoeken
                            if (root.canSeek && root.trackPosition > 3) {
                                root.activePlayer.position = 0;
                                root.trackPosition = 0;
                            } else {
                                root.activePlayer.previous();
                            }
                        }
                    }
                    SIconBtn {
                        icon: root.isPlaying ? "pause" : "play"
                        big: true
                        iconSize: 20
                        enabled: root.canControl
                        onActivated: root.activePlayer.togglePlaying()
                    }
                    SIconBtn {
                        icon: "next"
                        enabled: root.canControl
                        onActivated: root.activePlayer.next()
                    }
                    SIconBtn {
                        icon: "repeat"
                        toggle: true
                        active: root.hasPlayer && root.activePlayer.loopState !== MprisLoopState.None
                        enabled: root.canControl && root.activePlayer.loopSupported
                        onActivated: {
                            const p = root.activePlayer;
                            p.loopState = p.loopState === MprisLoopState.None ? MprisLoopState.Playlist : p.loopState === MprisLoopState.Playlist ? MprisLoopState.Track : MprisLoopState.None;
                        }
                        // herhaal één nummer
                        Text {
                            visible: root.hasPlayer && root.activePlayer.loopState === MprisLoopState.Track
                            anchors.right: parent.right
                            anchors.top: parent.top
                            anchors.rightMargin: 6
                            anchors.topMargin: 3
                            text: "1"
                            color: Tui.text
                            font.family: Tui.family
                            font.pixelSize: 11
                            font.bold: true
                        }
                    }
                }
            }
        }

        // vaste breedte voor de tijden, zodat de zoekbalk niet verspringt als "9:59" "10:00" wordt
        TextMetrics {
            id: timeW
            font.family: Tui.family
            font.pixelSize: 14
            text: "00:00"
        }

        RowLayout {
            visible: root.trackLength > 0
            Layout.fillWidth: true
            spacing: 10

            Text {
                Layout.preferredWidth: Math.ceil(timeW.advanceWidth)
                horizontalAlignment: Text.AlignRight
                text: root.formatTime(root.trackPosition)
                color: Tui.text
                font.family: Tui.family
                font.pixelSize: 14
                font.features: ({ "tnum": 1 })
            }
            TuiMeter {
                from: 0
                to: root.trackLength
                value: root.trackPosition
                interactive: root.canSeek
                onMoved: v => {
                    root.activePlayer.position = v;
                    root.syncPosition();
                }
            }
            Text {
                Layout.preferredWidth: Math.ceil(timeW.advanceWidth)
                text: root.formatTime(root.trackLength)
                color: Tui.dim
                font.family: Tui.family
                font.pixelSize: 13
                font.weight: Tui.dimWeight
                font.features: ({ "tnum": 1 })
            }
        }

        // spelers (spotify, browser...): alleen als er iets te kiezen valt
        TuiTabs {
            visible: root.players.length > 1
            model: root.players.map((p, i) => ({
                        key: String(i),
                        label: root.nameOf(p)
                    }))
            current: String(root.players.indexOf(root.activePlayer))
            onPicked: k => root.chosen = root.players[Number(k)]
        }
    }
}
