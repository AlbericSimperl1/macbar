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
        // "Bluetooth · 2 connected": alles na de eerste " · " gedimd en niet vet
        textFormat: Text.StyledText
        text: {
            const esc = t => t.replace(/&/g, "&amp;").replace(/</g, "&lt;").replace(/>/g, "&gt;");
            const i = pane.title.indexOf(" · ");
            return i < 0 ? "<b>" + esc(pane.title) + "</b>" : "<b>" + esc(pane.title.slice(0, i)) + "</b> · " + esc(pane.title.slice(i + 3));
        }
        color: Tui.dim
        font.family: Tui.family
        font.pixelSize: 12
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
