// CcArrow.qml - Bedieningspaneel: pijltje rechts in een tegel; verschijnt onder de muis, groeit als je erop wijst, opent het panel
import QtQuick

Item {
    id: arr
    property Item owner
    property string panel
    visible: panel !== ""
    anchors.right: parent.right
    width: 34
    height: parent.height
    opacity: owner && owner.hovered ? 1 : 0
    Behavior on opacity {
        NumberAnimation {
            duration: 200
            easing.type: Easing.OutCubic
        }
    }
    Icon {
        anchors.centerIn: parent
        name: "chevron-right"
        size: 14
        stroke: 2.2
        color: arrMa.containsMouse ? Tui.text : Tui.dim
        scale: arrMa.containsMouse ? 1.18 : 1
        Behavior on scale {
            NumberAnimation {
                duration: 160
                easing.type: Easing.OutBack
                easing.overshoot: 2.4
            }
        }
    }
    MouseArea {
        id: arrMa
        anchors.fill: parent
        enabled: arr.opacity > 0.2
        hoverEnabled: true
        cursorShape: Qt.PointingHandCursor
        onClicked: BarState.open(arr.panel)
    }
}
