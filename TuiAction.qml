// TuiAction.qml - knop zoals macOS: glazen capsule met tekst, op de regel onder de muis of onderaan het panel
import QtQuick
import QtQuick.Layouts

Text {
    id: action
    signal clicked

    property string key           // sneltoets, gedimd voor de knop
    readonly property bool onGlass: parent !== null && parent.objectName === "tuiButtons"
    Layout.leftMargin: key ? keyText.implicitWidth + 6 : 0

    readonly property bool tuiStop: true
    readonly property string hint: text
    function activate() {
        if (enabled)
            clicked();
    }

    leftPadding: 12
    rightPadding: 12
    topPadding: 4
    bottomPadding: 4
    color: enabled ? Tui.text : Tui.dim
    font.family: Tui.family
    font.pixelSize: Tui.statusSize - (enabled ? 0 : 1)
    font.weight: enabled ? Font.Medium : Tui.dimWeight
    scale: ma.pressed ? 0.94 : 1
    Behavior on scale {
        NumberAnimation {
            duration: 200
            easing.type: Easing.OutBack
            easing.overshoot: 2.4
        }
    }

    // Liquid Glass: de knop is een glazen capsule; de kleurlaag erboven doet dan alleen hover en indrukken
    CcGlass {
        z: -1
        visible: BarState.glassLiquid
        anchors.fill: parent
        radius: height / 2
        tint: 0.3
    }
    Rectangle {
        z: -1
        anchors.fill: parent
        radius: height / 2
        color: ma.pressed ? "#47ffffff" : ma.containsMouse ? "#33ffffff" : BarState.glassLiquid ? "transparent" : (action.onGlass ? "#1fffffff" : "#24ffffff")
        border.width: Tui.isCursor(action) || Tui.sub === action ? 2 : 0
        border.color: Qt.alpha(Tui.blue, 0.8)
        Behavior on color {
            ColorAnimation {
                duration: 220
                easing.type: Easing.OutCubic
            }
        }
    }

    Text {
        id: keyText
        visible: action.key !== ""
        anchors.right: parent.left
        anchors.rightMargin: 6
        anchors.verticalCenter: parent.verticalCenter
        text: action.key
        color: Tui.dim
        font.family: action.font.family
        font.pixelSize: Tui.statusSize - 1
        font.weight: Tui.dimWeight
    }

    MouseArea {
        id: ma
        anchors.fill: parent
        enabled: action.enabled
        hoverEnabled: true
        cursorShape: Qt.PointingHandCursor
        onClicked: action.clicked()
    }
}
