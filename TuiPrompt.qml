// TuiPrompt.qml - invoerregel: vet label, dan de tekst. Wist zichzelf zodra hij verdwijnt.
import QtQuick
import QtQuick.Layouts
import QtQuick.Controls

RowLayout {
    id: prompt

    property string label
    property alias placeholder: field.placeholderText
    property alias text: field.text
    property bool password: false
    property bool autoFocus: false
    signal accepted

    readonly property bool tuiStop: true
    readonly property string hint: "edit"
    function activate() {
        field.forceActiveFocus();
    }

    Layout.fillWidth: true
    Layout.leftMargin: 42
    Layout.rightMargin: 8
    implicitHeight: Tui.lineH
    spacing: 8

    onVisibleChanged: {
        if (!visible)
            field.text = "";
        else if (autoFocus)
            field.forceActiveFocus();
    }

    Text {
        text: prompt.label
        color: Tui.isCursor(prompt) ? Tui.selText : Tui.dim
        font.family: Tui.family
        font.pixelSize: Tui.statusSize - 1
        font.weight: Tui.dimWeight
        Rectangle {
            z: -1
            visible: Tui.isCursor(prompt)
            anchors.fill: parent
            anchors.leftMargin: -4
            anchors.rightMargin: -4
            radius: 5
            color: Tui.selBg
        }
    }

    TextField {
        id: field
        Layout.fillWidth: true
        Layout.preferredHeight: Tui.lineH
        leftPadding: 10
        rightPadding: 10
        topPadding: 0
        bottomPadding: 0
        echoMode: prompt.password ? TextInput.Password : TextInput.Normal
        color: Tui.text
        placeholderTextColor: Tui.dim
        font.family: Tui.family
        font.pixelSize: Tui.size
        selectByMouse: true
        background: Rectangle {
            radius: 8
            color: "#14ffffff"
            border.width: field.activeFocus ? 2 : 1
            border.color: field.activeFocus ? Qt.alpha(Tui.blue, 0.8) : "#1affffff"
        }
        onAccepted: prompt.accepted()
    }
}
