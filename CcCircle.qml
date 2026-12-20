// CcCircle.qml - Bedieningspaneel: rond icoon; bij omzetten duikt het icoon, draait het even en veert het terug
import QtQuick

Rectangle {
    id: circ
    property string icon
    property bool on: false
    property color onColor: Tui.blue
    property bool hot: false
    property bool pressed: false
    property real iconSize: 18
    property real pop: 0
    implicitWidth: 40
    implicitHeight: 40
    radius: width / 2
    color: on ? onColor : (hot ? "#40ffffff" : "#2effffff")
    scale: pressed ? 0.88 : 1
    onOnChanged: popAnim.restart()
    Behavior on color {
        ColorAnimation {
            duration: 320
            easing.type: Easing.OutCubic
        }
    }
    Behavior on scale {
        NumberAnimation {
            duration: 230
            easing.type: Easing.OutBack
            easing.overshoot: 3.2
        }
    }
    SequentialAnimation {
        id: popAnim
        NumberAnimation {
            target: circ
            property: "pop"
            to: 1
            duration: 120
            easing.type: Easing.OutCubic
        }
        NumberAnimation {
            target: circ
            property: "pop"
            to: 0
            duration: 420
            easing.type: Easing.OutQuint
        }
    }
    Icon {
        anchors.centerIn: parent
        name: circ.icon
        size: circ.iconSize
        stroke: 1.9
        color: "#ffffff"
        scale: 1 - 0.22 * circ.pop
        rotation: (circ.on ? -14 : 14) * circ.pop
    }
}
