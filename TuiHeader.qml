// TuiHeader.qml - kop van een panel zoals macOS: vette titel, gedimde info rechts, optioneel een schakelaar
import QtQuick
import QtQuick.Layouts

RowLayout {
    id: hdr
    property string title
    property string detail
    property bool hasSwitch: false
    property bool checked: false
    signal toggled(bool v)
    default property alias extra: extraRow.data

    Layout.fillWidth: true
    Layout.leftMargin: 10
    Layout.rightMargin: 6
    Layout.preferredHeight: 34
    spacing: 10

    Text {
        Layout.fillWidth: true
        text: hdr.title
        elide: Text.ElideRight
        color: Tui.text
        font.family: Tui.family
        font.pixelSize: 15
        font.weight: Font.Bold
    }
    Text {
        visible: hdr.detail !== ""
        text: hdr.detail
        color: Tui.dim
        font.family: Tui.family
        font.pixelSize: Tui.statusSize - 1
        font.weight: Tui.dimWeight
    }
    RowLayout {
        id: extraRow
        visible: children.length > 0
        spacing: 6
    }
    TuiSwitch {
        visible: hdr.hasSwitch
        checked: hdr.checked
        onToggled: v => hdr.toggled(v)
    }
}
