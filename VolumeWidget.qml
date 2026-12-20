// VolumeWidget.qml
import QtQuick
import Quickshell
import Quickshell.Services.Pipewire
import Quickshell.Bluetooth
import Quickshell.Services.Mpris
import Qt5Compat.GraphicalEffects

Item {
    id: root
    implicitWidth:  flow.implicitWidth
    implicitHeight: flow.implicitHeight

    readonly property var sink: Pipewire.defaultAudioSink
    readonly property var audio: sink ? sink.audio : null
    readonly property bool muted: audio ? audio.muted : false
    readonly property real vol: audio ? (audio.volume || 0) : 0
    readonly property int pct: Math.round(vol * 100)

    // bluetooth-koptelefoon (AirPods, buds) verbonden: zijn icoon, zoals macOS. Niet via de default sink, want die is easyeffects
    readonly property bool btAudio: {
        const a = Bluetooth.defaultAdapter;
        const devs = a && a.devices ? a.devices.values : [];
        return devs.some(d => d && d.connected && BtIcons.lineIconFor(d) === "headphones");
    }
    // er speelt iets: hoesje voor het icoon (het panel toont dan ook Now Playing)
    readonly property var playing: Mpris.players.values.find(p => p && p.isPlaying) || null
    readonly property string artUrl: playing && playing.trackArtUrl ? playing.trackArtUrl : ""

    readonly property string icon: btAudio ? "headphones" : muted || pct === 0 ? "volume-x" : pct < 33 ? "volume-0" : pct < 66 ? "volume-1" : "volume-2"

    // volume/mute are only readable and writable on bound nodes
    PwObjectTracker {
        objects: [root.sink]
    }

    Flow {
        id: flow
        flow: (Config.barPosition === "left" || Config.barPosition === "right") ? Flow.TopToBottom : Flow.LeftToRight
        spacing: 4

        TextCell {
            visible: Config.textMode
            widgetName: "volume"
            label: "vol"
            value: root.muted ? "mute" : root.pct + "%"
        }
        // hoesje van wat speelt
        Item {
            visible: !Config.textMode && root.playing !== null && !Config.mediaIsland   // eilandje: de speler staat los
            width: Math.round(20 * Config.widgetScale("volume")) + 4
            height: Math.round(24 * Config.widgetScale("volume"))
            Item {
                anchors.centerIn: parent
                width: Math.round(20 * Config.widgetScale("volume"))
                height: width
                Image {
                    id: art
                    anchors.fill: parent
                    source: root.artUrl
                    fillMode: Image.PreserveAspectCrop
                    asynchronous: true
                    visible: false
                }
                Rectangle {
                    id: artMask
                    anchors.fill: parent
                    radius: 5
                    visible: false
                }
                OpacityMask {
                    anchors.fill: parent
                    source: art
                    maskSource: artMask
                    visible: art.status === Image.Ready && root.artUrl !== ""
                }
                Icon {
                    anchors.centerIn: parent
                    visible: art.status !== Image.Ready || root.artUrl === ""
                    name: "music"
                    size: parent.width - 2
                }
            }
        }
        // fixed 24px cells, centered, so icon and percent share one baseline like the other widgets
        Item {
            visible: !Config.textMode && (Config.volumeIconMode === "icon" || Config.volumeIconMode === "both")
            width: Config.iconPx("volume", 20) + 4
            height: Math.round(24 * Config.widgetScale("volume"))
            Icon {
                anchors.centerIn: parent
                name: root.icon
                size: Config.iconPx("volume", 20)
            }
        }
        Text {
            visible: !Config.textMode && (Config.volumeIconMode === "percent" || Config.volumeIconMode === "both")
            height: Math.round(24 * Config.widgetScale("volume"))
            verticalAlignment: Text.AlignVCenter
            text: root.pct + "%"
            color: Config.fgColor
            font.family: Config.fontFamily
            font.pixelSize: Config.fontPx("volume", 15)
        }
        // zelfde stijl als de sliders in de panels: balk, 2px lucht, schuifje, 2px lucht, dunne rest.
        // 18px dwars op de bar zodat hij makkelijk te klikken en scrollen blijft
        Item {
            id: volBar
            visible: !Config.textMode && Config.volumeIconMode === "bar"
            readonly property real s: Config.widgetScale("volume")
            readonly property int len: Math.round(35 * s)
            readonly property int thick: Math.round(12 * s)   // ongeveer de glyphhoogte van de iconen ernaast
            readonly property int knob: Math.round((root.muted ? 0 : Math.min(1, root.vol)) * (len - 2))
            readonly property color fill: !root.muted && root.pct > 100 ? "#e6c641" : Qt.rgba(Config.fgColor.r, Config.fgColor.g, Config.fgColor.b, 0.7)
            width: Config.vertical ? Math.max(18, thick) : len + 8
            height: Config.vertical ? len : Math.max(18, thick)

            Repeater {
                // a: positie langs de balk (vanaf links, of vanaf onder op een verticale bar), l: lengte, t: dikte
                model: [
                    {
                        a: 0,
                        l: Math.max(0, volBar.knob - 2),
                        t: Math.max(2, Math.round(4 * volBar.s)),
                        c: volBar.fill
                    },
                    {
                        a: volBar.knob,
                        l: 2,
                        t: volBar.thick,
                        c: Config.fgColor
                    },
                    {
                        a: volBar.knob + 4,
                        l: Math.max(0, volBar.len - volBar.knob - 4),
                        t: Math.max(1, Math.round(2 * volBar.s)),
                        c: "#38ffffff"   // Tui.rest (CSS rgba-string) en Qt.rgba() kwamen hier zwart uit
                    }
                ]
                delegate: Rectangle {
                    required property var modelData
                    x: Config.vertical ? Math.round((volBar.width - modelData.t) / 2) : 4 + modelData.a
                    y: Config.vertical ? volBar.len - modelData.a - modelData.l : Math.round((volBar.height - modelData.t) / 2)
                    width: Config.vertical ? modelData.t : modelData.l
                    height: Config.vertical ? modelData.l : modelData.t
                    color: modelData.c
                }
            }
        }
    }

    MouseArea {
        anchors.fill: parent
        cursorShape: Qt.PointingHandCursor
        acceptedButtons: Qt.LeftButton | Qt.RightButton
        onClicked: mouse => {
            if (mouse.button === Qt.RightButton) {
                if (root.audio)
                    root.audio.muted = !root.audio.muted;
            } else {
                const p = root.mapToItem(null, root.width / 2, root.height / 2);
                BarState.toggle("volume", p.x, p.y, QsWindow.window.screen);
            }
        }
        onWheel: wheel => {
            if (!root.audio) return;
            const step = wheel.angleDelta.y > 0 ? 0.05 : -0.05;
            root.audio.volume = Math.max(0, Math.min(1.5, root.audio.volume + step));
        }
    }
}
