// TuiSwitch.qml - schakelaar zoals macOS: pil met een pilvormig glazen knopje, systeemblauw als hij aan staat
import QtQuick

Rectangle {
    id: sw
    property bool checked: false
    signal toggled(bool v)

    property bool stop: true      // false: hoort bij een TuiLine, die de toets afhandelt
    readonly property bool tuiStop: stop
    readonly property string hint: "toggle"
    function activate() {
        toggled(!checked);
    }

    implicitWidth: 38
    implicitHeight: 22
    radius: height / 2
    color: checked ? Tui.on : (ma.containsMouse ? "#47ffffff" : "#38ffffff")
    border.width: Tui.isCursor(sw) ? 2 : 0
    border.color: Qt.alpha(Tui.blue, 0.7)

    Behavior on color {
        ColorAnimation {
            duration: 150
        }
    }

    Rectangle {
        x: sw.checked ? sw.width - width - 2 : 2
        anchors.verticalCenter: parent.verticalCenter
        width: ma.pressed ? 29 : 24
        height: 18
        Behavior on width {
            NumberAnimation {
                duration: 200
                easing.type: Easing.OutBack
                easing.overshoot: 2.4
            }
        }
        radius: 9
        color: "#ffffff"
        Behavior on x {
            NumberAnimation {
                duration: 220
                easing.type: Easing.OutBack
                easing.overshoot: 1.2
            }
        }
    }

    MouseArea {
        id: ma
        anchors.fill: parent
        hoverEnabled: true
        cursorShape: Qt.PointingHandCursor
        onClicked: sw.toggled(!sw.checked)
    }
}
