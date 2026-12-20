// CcTile.qml - Bedieningspaneel: achtergrond van een tegel; glas, glans onder de muis, wit als hij aan staat, klikvlak
import QtQuick

Item {
    id: tile
    property bool white: false
    property bool clickable: true
    readonly property bool hovered: tileHover.hovered
    readonly property bool pressed: tileMa.pressed
    // geen default property alias hier: kinderen van een inline component via een alias maken van de omhullende
    // inline components "geen type". De inhoud staat daarom naast de Tile, in de omhullende tegel.
    property real radius: height / 2
    signal clicked
    signal rightClicked
    HoverHandler {
        id: tileHover
    }
    CcGlass {
        id: glass
        anchors.fill: parent
        radius: tile.radius
    }
    Rectangle {
        anchors.fill: parent
        radius: glass.radius
        color: "#ffffff"
        opacity: tile.white ? 1 : 0
        Behavior on opacity {
            NumberAnimation {
                duration: 320
                easing.type: Easing.OutCubic
            }
        }
    }
    Rectangle {
        anchors.fill: parent
        radius: glass.radius
        color: "#ffffff"
        opacity: tile.clickable && tile.hovered && !tile.white ? (tile.pressed ? 0.1 : 0.06) : 0
        Behavior on opacity {
            NumberAnimation {
                duration: 320
                easing.type: Easing.OutCubic
            }
        }
    }
    MouseArea {
        id: tileMa
        anchors.fill: parent
        enabled: tile.clickable
        cursorShape: Qt.PointingHandCursor
        acceptedButtons: Qt.LeftButton | Qt.RightButton
        onClicked: m => m.button === Qt.RightButton ? tile.rightClicked() : tile.clicked()
    }
}
