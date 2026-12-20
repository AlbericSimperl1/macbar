// SIconBtn.qml - knop met een lijnicoon; "big" is de witte afspeelknop, "active" kleurt het icoon (shuffle, herhalen)
import QtQuick

Rectangle {
    id: ib
    property string icon
    property real iconSize: 18
    property bool active: false
    property bool toggle: false  // aan/uit-knop: uit = gedimd fg
    property bool big: false
    signal activated

    readonly property bool tuiStop: true
    readonly property string hint: icon
    function activate() {
        if (enabled)
            activated();
    }

    implicitWidth: big ? 52 : 40
    implicitHeight: big ? 44 : 36
    radius: Math.min(width, height) / 2
    color: big ? Tui.selBg : (ibMa.containsMouse || Tui.isCursor(ib) ? Tui.hover : "transparent")
    border.width: big && Tui.isCursor(ib) ? 2 : 0
    border.color: Tui.blue
    opacity: enabled ? 1 : 0.35
    // indrukken veert terug, zoals de knoppen in MacShell / macOS
    scale: ibMa.pressed ? 0.88 : 1
    Behavior on scale {
        NumberAnimation {
            duration: 230
            easing.type: Easing.OutBack
            easing.overshoot: 3.2
        }
    }
    Behavior on color {
        ColorAnimation {
            duration: 220
            easing.type: Easing.OutCubic
        }
    }

    Icon {
        anchors.centerIn: parent
        name: ib.icon
        size: ib.iconSize
        color: ib.big ? Tui.selText : (ib.toggle && !ib.active ? Qt.alpha(Tui.text, 0.4) : Tui.text)
    }

    MouseArea {
        id: ibMa
        anchors.fill: parent
        enabled: ib.enabled
        hoverEnabled: true
        cursorShape: Qt.PointingHandCursor
        onClicked: ib.activated()
    }
}
