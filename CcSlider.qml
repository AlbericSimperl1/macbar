// CcSlider.qml - Bedieningspaneel: dunne slider zoals MacShell; icoon aan elke kant, knopje verschijnt onder de muis en zwelt op als je het vastpakt
import QtQuick

Item {
    id: ts
    property real value: 0      // 0..1
    property string leftIcon
    property string rightIcon
    property bool hot: false    // de tegel eromheen staat onder de muis
    signal moved(real v)
    implicitHeight: 28
    readonly property bool hovering: tsMa.containsMouse || tsMa.pressed || hot
    readonly property real x0: 26
    readonly property real trackW: Math.max(1, width - 52)

    Icon {
        anchors.left: parent.left
        anchors.verticalCenter: parent.verticalCenter
        name: ts.leftIcon
        size: 14
        stroke: 1.9
        color: Tui.dim
    }
    Icon {
        anchors.right: parent.right
        anchors.verticalCenter: parent.verticalCenter
        name: ts.rightIcon
        size: 17
        stroke: 1.9
        color: Tui.dim
    }
    Rectangle {
        id: track
        x: ts.x0
        anchors.verticalCenter: parent.verticalCenter
        width: ts.trackW
        height: ts.hovering ? 6 : 4
        radius: height / 2
        color: "#33ffffff"
        Behavior on height {
            NumberAnimation {
                duration: 200
                easing.type: Easing.OutCubic
            }
        }
    }
    Rectangle {
        id: fill
        x: ts.x0
        anchors.verticalCenter: parent.verticalCenter
        // de waarde glijdt, niet de breedte: anders gleed de vulling bij het openen vanuit de breedte van het vorige
        // panel en schoot ze een moment voorbij het einde van de baan
        property real shown: Math.max(0, Math.min(1, ts.value))
        Behavior on shown {
            enabled: !tsMa.dragging
            NumberAnimation {
                duration: 180
                easing.type: Easing.OutCubic
            }
        }
        width: Math.max(track.height, shown * ts.trackW)
        height: track.height
        radius: height / 2
        color: "#f5f5f7"
    }
    Rectangle {
        x: ts.x0 + fill.width - width / 2
        anchors.verticalCenter: parent.verticalCenter
        width: 20
        height: 20
        radius: 10
        color: "#ffffff"
        border.width: 1
        border.color: "#26000000"
        scale: tsMa.pressed ? 1.2 : ts.hovering ? 1 : 0
        Behavior on scale {
            NumberAnimation {
                duration: tsMa.pressed ? 420 : 220
                easing.type: Easing.OutBack
                easing.overshoot: 2.6
            }
        }
    }
    MouseArea {
        id: tsMa
        property bool dragging: false
        x: ts.x0 - 10
        width: ts.trackW + 20
        height: parent.height
        hoverEnabled: true
        preventStealing: true
        cursorShape: Qt.PointingHandCursor
        function apply(x) {
            ts.moved(Math.max(0, Math.min(1, (x - 10) / ts.trackW)));
        }
        onPressed: m => apply(m.x)
        onPositionChanged: m => {
            if (pressed) {
                dragging = true;
                apply(m.x);
            }
        }
        onReleased: dragging = false
        onWheel: w => ts.moved(Math.max(0, Math.min(1, ts.value + (w.angleDelta.y > 0 ? 0.05 : -0.05))))
    }
}
