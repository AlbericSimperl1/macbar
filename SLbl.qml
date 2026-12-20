import QtQuick
import QtQuick.Layouts

Text {
    id: lbl
    property bool selected: false
    color: selected ? Tui.text : Tui.text
    font.family: Tui.family
    font.pixelSize: Tui.size
    font.capitalization: Font.AllLowercase
    elide: Text.ElideRight
    Layout.fillWidth: true

    Rectangle {
        z: -1
        visible: lbl.selected
        anchors.fill: parent
        anchors.leftMargin: -4
        anchors.rightMargin: -4
        radius: 8
        color: Tui.hover
    }
}
