// TuiPane.qml - sectie zoals macOS: kleine vette kop boven een afgeronde glasplaat met de regels
import QtQuick
import QtQuick.Layouts

ColumnLayout {
    id: pane

    property string title
    default property alias content: col.data

    Layout.fillWidth: true
    Layout.topMargin: 2
    spacing: 6

    Text {
        visible: pane.title !== ""
        Layout.leftMargin: 10
        textFormat: Text.PlainText
        text: pane.title
        color: Tui.dim
        font.family: Tui.family
        font.pixelSize: 11
        font.weight: Tui.dimWeight
    }

    Rectangle {
        Layout.fillWidth: true
        implicitHeight: col.implicitHeight + 10
        radius: 14
        color: BarState.glassLiquid ? "transparent" : Tui.card

        // Liquid Glass: de plaat van de sectie is zelf ook glas
        CcGlass {
            visible: BarState.glassLiquid
            anchors.fill: parent
            radius: parent.radius
            tint: 0.32
        }

        ColumnLayout {
            id: col
            anchors.left: parent.left
            anchors.right: parent.right
            anchors.top: parent.top
            anchors.margins: 5
            spacing: 0
        }
    }
}
