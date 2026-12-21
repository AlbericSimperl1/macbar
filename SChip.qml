import QtQuick

Rectangle {
    id: chip
    property string label
    property bool sel: false
    property bool on: false
    signal activated
    readonly property bool tuiStop: true
    readonly property string hint: label
    function activate() {
        activated();
    }
    border.color: Tui.isCursor(chip) ? Tui.blue : "transparent"
    implicitWidth: chipText.implicitWidth + 22
    radius: height / 2
    implicitHeight: Tui.lineH
    color: sel ? "#52ffffff" : (chipMa.containsMouse ? "#14ffffff" : "transparent")
    Text {
        id: chipText
        anchors.centerIn: parent
        text: chip.label
        color: chip.sel ? Tui.text : (!chip.enabled ? Tui.dim : (chip.on ? Tui.on : Tui.text))
        font.family: Tui.family
        font.pixelSize: Tui.statusSize - (chip.sel || chip.enabled ? 0 : 1)
        font.weight: chip.sel ? Font.DemiBold : chip.enabled ? Font.Normal : Tui.dimWeight
        font.capitalization: Font.Capitalize
    }
    Behavior on color {
        ColorAnimation {
            duration: 220
            easing.type: Easing.OutCubic
        }
    }
    MouseArea {
        id: chipMa
        anchors.fill: parent
        hoverEnabled: true
        cursorShape: Qt.PointingHandCursor
        onClicked: chip.activated()
    }
}
