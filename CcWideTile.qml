// CcWideTile.qml - Bedieningspaneel: brede tegel; rond icoon, naam en status. Klik zet aan/uit, het pijltje opent het panel
import QtQuick

Item {
    id: wt
    property string icon
    property string title
    property string status
    property bool on: false
    property color onColor: Tui.blue
    property string panel
    signal clicked
    readonly property bool hovered: wtTile.hovered
    readonly property bool pressed: wtTile.pressed
    scale: pressed ? 0.97 : 1
    Behavior on scale {
        NumberAnimation {
            duration: 200
            easing.type: Easing.OutBack
            easing.overshoot: 2.4
        }
    }
    CcTile {
        id: wtTile
        anchors.fill: parent
        onClicked: wt.clicked()
    }

        CcCircle {
            x: 12
            anchors.verticalCenter: parent.verticalCenter
            icon: wt.icon
            on: wt.on
            onColor: wt.onColor
            hot: wt.hovered
            pressed: wt.pressed
        }
        Column {
            x: 60
            anchors.verticalCenter: parent.verticalCenter
            width: parent.width - x - (wt.panel !== "" ? 22 : 12)
            spacing: 1
            Text {
                width: parent.width
                text: wt.title
                elide: Text.ElideRight
                color: Tui.text
                font.family: Tui.family
                font.pixelSize: 13
                font.weight: Font.DemiBold
            }
            Text {
                width: parent.width
                text: wt.status
                elide: Text.ElideRight
                color: Tui.dim
                font.family: Tui.family
                font.pixelSize: 11
                font.weight: Tui.dimWeight
            }
        }
        CcArrow {
            owner: wtTile
            panel: wt.panel
        }
}
