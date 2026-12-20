// CcSliderTile.qml - Bedieningspaneel: tegel over de hele breedte met een naam, een pijltje en een CcSlider als inhoud
import QtQuick

Item {
    id: sl
    property string title
    property string panel
    default property alias sliderContent: sliderRow.data
    readonly property bool hovered: slTile.hovered
    CcTile {
        id: slTile
        anchors.fill: parent
        clickable: false
        radius: 26
    }
    Text {
        x: 18
        y: 11
        text: sl.title
        color: Tui.text
        font.family: Tui.family
        font.pixelSize: 13
        font.weight: Font.DemiBold
    }
    // de naam opent het panel (Sound -> volume, Display -> brightness)
    MouseArea {
        width: parent.width
        height: 34
        enabled: sl.panel !== ""
        cursorShape: Qt.PointingHandCursor
        onClicked: BarState.open(sl.panel)
    }
    CcArrow {
        owner: slTile
        panel: sl.panel
        height: 36
    }
    Item {
        id: sliderRow
        x: 14
        y: 34
        width: parent.width - 28
        height: 28
    }
}
