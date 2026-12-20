import QtQuick
import QtQuick.Layouts

RowLayout {
    id: tr
    property string label
    property bool value: false
    signal toggled(bool v)
    readonly property bool tuiStop: true
    readonly property string hint: "toggle"
    function activate() {
        toggled(!value);
    }
    Layout.fillWidth: true
    Layout.leftMargin: 8
    Layout.preferredHeight: Tui.lineH
    spacing: 8
    SLbl {
        text: tr.label
        selected: Tui.isCursor(tr)
    }
    TuiSwitch {
        checked: tr.value
        onToggled: v => tr.toggled(v)
    }
}
