// MediaWidget.qml - hoesje, spectrum, titel en artiest in de volgorde van Config.mediaItems.
// Los van volume (Config.mediaIsland): op een eigen eilandje, spectrum gespiegeld, klik opent het mediapanel.
import QtQuick
import Quickshell
import Quickshell.Io
import Quickshell.Services.Mpris
import Qt5Compat.GraphicalEffects

Item {
    id: root

    readonly property bool vertical: Config.barPosition === "left" || Config.barPosition === "right"
    readonly property real s: Config.widgetScale("media")
    // eilandje: eigen achtergrond, inhoud klein genoeg om met wat lucht in de bar te passen (zelfde maat als de hover-pill)
    readonly property bool island: Config.mediaIsland
    readonly property real cell: island ? Config.pillAcross(s) - 6 : Math.round(20 * s)
    readonly property real padAlong: island ? 7 : 0

    readonly property var player: {
        const ps = Mpris.players.values;
        if (!ps || ps.length === 0)
            return null;
        for (let p of ps)
            if (p.playbackState === MprisPlaybackState.Playing)
                return p;
        return ps[0];
    }
    readonly property bool hasPlayer: player !== null
    readonly property string artUrl: hasPlayer && player.trackArtUrl ? player.trackArtUrl : ""
    readonly property string title: Config.mediaTitle && hasPlayer && player.trackTitle ? player.trackTitle : ""
    readonly property string artist: Config.mediaArtist && hasPlayer && player.trackArtist ? player.trackArtist : ""
    readonly property string shortTitle: title.length > Config.mediaTitleMax ? title.substring(0, Config.mediaTitleMax) + "…" : title
    readonly property bool isSpotify: hasPlayer && ((player.identity || "") + (player.desktopEntry || "")).toLowerCase().indexOf("spotify") >= 0
    // samen met volume opent hij het volumepanel (met Now Playing), los zijn eigen mediapanel
    readonly property string panel: Config.mediaIsland ? "media" : "volume"
    readonly property bool isOpen: BarState.activePanel === panel && QsWindow.window && BarState.screenName === QsWindow.window.screen.name
    readonly property bool wantVisible: hasPlayer || isOpen

    // de onderdelen die nu iets tonen, in de gekozen volgorde; titel en artiest niet op een verticale bar
    readonly property var shown: Config.mediaItems.filter(k => ({
                art: Config.mediaArt,
                cava: Config.mediaCava,
                title: !vertical && title !== "",
                artist: !vertical && artist !== ""
            })[k])

    // first half of cava's 12 bars (the low end), 0..100
    property var bars: [0, 0, 0, 0, 0, 0]

    Process {
        running: Config.mediaCava && root.hasPlayer
        command: ["cava", "-p", Qt.resolvedUrl("cava.conf").toString().replace("file://", "")]
        stdout: SplitParser {
            onRead: line => root.bars = line.split(";").slice(0, 6).map(Number)
        }
        onRunningChanged: if (!running)
            root.bars = [0, 0, 0, 0, 0, 0]
    }

    visible: wantVisible
    // eilandje: dwars precies even dik als de hover-pill (tekst is hoger dan cell); langs afgerond zodat de randen scherp blijven
    readonly property real across: island ? Config.pillAcross(s) : (vertical ? grid.implicitWidth : grid.implicitHeight)
    implicitWidth: vertical ? across : Math.ceil(grid.implicitWidth) + 2 * padAlong
    implicitHeight: vertical ? Math.ceil(grid.implicitHeight) + 2 * padAlong : across

    Rectangle {
        visible: root.island
        anchors.fill: parent
        radius: Config.islandRadius
        color: Config.islandColor
    }

    Grid {
        id: grid
        // shortcut: 1px naar rechts omdat de tekst rechts nog lucht in z'n glyphs heeft; klopt niet meer als tekst vooraan staat
        x: root.vertical ? Math.round((root.width - width) / 2) : root.padAlong + (root.island ? 1 : 0)
        y: root.vertical ? root.padAlong : Math.round((root.height - height) / 2)
        // precies zoveel kolommen als zichtbare items: een lege kolom telt in Grid toch een spacing mee (8px extra rechts)
        columns: root.vertical ? 1 : root.shown.length + (Config.textMode ? 1 : 0)
        spacing: 8
        verticalItemAlignment: Grid.AlignVCenter
        horizontalItemAlignment: Grid.AlignHCenter

        TextCell {
            visible: Config.textMode
            widgetName: "media"
            label: root.isSpotify ? "spt" : "med"
        }

        Repeater {
            model: root.shown
            delegate: Loader {
                required property string modelData
                required property int index
                // artiest direct na de titel krijgt het streepje
                readonly property bool afterTitle: index > 0 && root.shown[index - 1] === "title"
                sourceComponent: ({
                        art: artComp,
                        cava: cavaComp,
                        title: titleComp,
                        artist: artistComp
                    })[modelData]
            }
        }
    }

    Component {
        id: artComp
        Item {
            width: root.cell
            height: root.cell
            Image {
                id: art
                anchors.fill: parent
                source: root.artUrl
                fillMode: Image.PreserveAspectCrop
                asynchronous: true
                visible: false
            }
            Rectangle {
                id: mask
                anchors.fill: parent
                radius: root.island ? 3 : 6
                visible: false
            }
            OpacityMask {
                anchors.fill: parent
                source: art
                maskSource: mask
                visible: art.status === Image.Ready && root.artUrl !== ""
            }
            Icon {
                anchors.centerIn: parent
                visible: art.status !== Image.Ready || root.artUrl === ""
                name: root.hasPlayer && root.player.isPlaying ? "play" : "pause"
                size: Math.round(root.cell * 0.7)
            }
        }
    }

    Component {
        id: cavaComp
        Item {
            width: Math.round(20 * root.s)
            height: root.cell
            Row {
                anchors.fill: parent
                leftPadding: (width - 6 * 2 * root.s - 5 * spacing) / 2
                spacing: 1.6 * root.s
                Repeater {
                    model: 6
                    // eilandje: spiegelbeeld rond de horizontale as (groeit vanuit het midden), anders vanaf de onderkant
                    delegate: Rectangle {
                        required property int index
                        y: root.island ? (root.cell - height) / 2 : root.cell - height
                        width: 2 * root.s
                        height: Math.max(2, (root.bars[index] || 0) / 100 * root.cell)
                        radius: 1
                        color: Config.fgColor
                    }
                }
            }
        }
    }

    Component {
        id: titleComp
        Text {
            text: Config.textMode ? Config.wrapValue(root.shortTitle) : root.shortTitle
            color: Config.fgColor
            font.family: Config.fontFamily
            font.pixelSize: Config.fontPx("media", 14)
            font.capitalization: Config.fontCaps
        }
    }

    Component {
        id: artistComp
        Text {
            text: (parent && parent.afterTitle ? "— " : "") + root.artist
            color: Qt.rgba(Config.fgColor.r, Config.fgColor.g, Config.fgColor.b, 0.65)
            font.family: Config.fontFamily
            font.pixelSize: Config.fontPx("media", 14)
            font.capitalization: Config.fontCaps
        }
    }

    MouseArea {
        anchors.fill: parent
        cursorShape: Qt.PointingHandCursor
        onClicked: {
            const p = root.mapToItem(null, root.width / 2, root.height / 2);
            BarState.toggle(root.panel, p.x, p.y, QsWindow.window.screen);
        }
    }
}
