// ReminderRow.qml - één reminder als regel: tijd of vinkvakje vooraan, titel, en rechts wanneer
import QtQuick
import QtQuick.Layouts

Item {
    id: row

    property string lead          // tijd vooraan (kalender), leeg in de lijst: dan een vinkvakje
    property string title
    property string sub           // wanneer en de meldingen, als tooltip-tekst niet getoond
    property string rel           // rechts: "morgen", "over 4d"
    property color relColor: Tui.dim
    property string hint          // wat een klik op de regel doet; leeg = afvinken
    signal done
    signal opened

    readonly property bool tuiStop: true
    readonly property bool selected: visible && (Tui.keys ? Tui.cursor === row : rowHover.hovered)
    onSelectedChanged: {
        if (selected)
            Tui.cursor = row;
        else if (Tui.cursor === row && !Tui.keys)
            Tui.cursor = null;
    }
    function activate() {
        if (hint)
            opened();
        else
            done();
    }
    function rowActions() {
        return [doneAction];
    }

    Layout.fillWidth: true
    implicitHeight: Tui.lineH

    Rectangle {
        anchors.fill: parent
        visible: row.selected
        radius: 8
        color: Tui.hover
    }

    MouseArea {
        anchors.fill: parent
        onClicked: if (row.hint)
            row.opened()
    }
    HoverHandler {
        id: rowHover
        cursorShape: Qt.PointingHandCursor
    }

    RowLayout {
        anchors.fill: parent
        anchors.leftMargin: row.lead !== "" ? 0 : 8
        anchors.rightMargin: 8
        spacing: 12

        Text {
            visible: row.lead !== ""
            Layout.preferredWidth: 56
            horizontalAlignment: Text.AlignRight
            text: row.lead
            color: row.selected ? Tui.text : Tui.dim
            font.family: Tui.family
            font.pixelSize: Tui.size - 1
            font.weight: Tui.dimWeight
        }
        // vinkvakje
        Rectangle {
            visible: row.lead === ""
            Layout.preferredWidth: 15
            Layout.preferredHeight: 15
            radius: 4
            color: checkMa.containsMouse ? "#30ffffff" : "transparent"
            border.width: 1.5
            border.color: row.selected ? Tui.text : Tui.dim

            Icon {
                anchors.centerIn: parent
                visible: checkMa.containsMouse
                name: "check"
                size: 12
                color: row.selected ? Tui.text : Tui.text
            }
            MouseArea {
                id: checkMa
                anchors.fill: parent
                anchors.margins: -4
                hoverEnabled: true
                cursorShape: Qt.PointingHandCursor
                onClicked: row.done()
            }
        }
        Text {
            Layout.fillWidth: true
            text: row.title
            elide: Text.ElideRight
            color: row.selected ? Tui.text : Tui.text
            font.family: Tui.family
            font.pixelSize: Tui.size
            font.bold: row.selected
        }
        TuiAction {
            id: doneAction
            visible: row.selected
            text: "klaar"
            onClicked: row.done()
        }
        Text {
            visible: row.rel !== ""
            text: row.rel
            color: row.selected ? Tui.text : row.relColor
            font.family: Tui.family
            font.pixelSize: Tui.size - 1
            font.weight: Tui.dimWeight
        }
    }
}
