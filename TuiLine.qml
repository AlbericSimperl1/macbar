// TuiLine.qml - één regel zoals een macOS-menu: rond icoon (blauw als het in gebruik is) of een vinkje,
// tekst, detail; onder de muis een zachte balk met de acties van de regel
import QtQuick
import QtQuick.Layouts

Item {
    id: line

    property string number: ""     // niet meer getoond; blijft voor bestaande panels
    property bool numbered: true   // lijstregel: houdt een kolom vrij voor het vinkje
    property string text
    property string detail
    property string hint          // wat een klik op de regel doet
    property string icon          // lijnicoon in een rondje voor de tekst
    property string key           // sneltoets in het panel
    property bool hasSwitch: false  // schakelaar rechts; een klik op de regel zet hem om
    property bool checked: false
    property color selColor: Tui.hover          // kleur van de balk (rood bij afsluiten)
    property color selTextColor: Tui.text
    property color textColor: Tui.text
    property color detailColor: Tui.dim
    readonly property bool textDim: Qt.colorEqual(textColor, Tui.dim)
    readonly property bool detailDim: Qt.colorEqual(detailColor, Tui.dim)
    property bool current: false  // wat nu in gebruik is: blauw rondje of vinkje
    property bool active: false   // gekozen, zoals de sectie in de zijbalk: balk blijft staan
    property bool selectable: true
    readonly property bool selected: selectable && visible && (Tui.keys ? Tui.cursor === line : hover.hovered)
    readonly property bool tuiStop: selectable
    readonly property bool lit: selected || active

    default property alias actions: acts.data
    property alias trailing: trail.data

    signal clicked

    Layout.fillWidth: true
    implicitHeight: Tui.lineH

    onSelectedChanged: {
        if (selected)
            Tui.cursor = line;
        else if (Tui.cursor === line && !Tui.keys)
            Tui.cursor = null;
    }

    function rowActions() {
        return Tui.actionsIn([acts, trail]);
    }
    // zonder klikactie doet enter de eerste actie, die heeft de muis ook als enige
    function activate() {
        const a = rowActions();
        if (hint)
            clicked();
        else if (a.length > 0)
            a[0].activate();
    }

    // balk vloeit in en uit in plaats van te springen
    Rectangle {
        anchors.fill: parent
        opacity: line.lit ? 1 : 0
        radius: 8
        color: line.selColor
        Behavior on opacity {
            NumberAnimation {
                duration: 180
                easing.type: Easing.OutCubic
            }
        }
    }

    MouseArea {
        anchors.fill: parent
        enabled: line.selectable
        onClicked: line.clicked()
    }

    HoverHandler {
        id: hover
        enabled: line.selectable
    }

    RowLayout {
        anchors.fill: parent
        anchors.leftMargin: 6
        anchors.rightMargin: 8
        spacing: 10

        // rond icoon zoals de wi-fi- en bluetoothmenu's
        Rectangle {
            visible: line.icon !== ""
            Layout.preferredWidth: 26
            Layout.preferredHeight: 26
            radius: 13
            color: line.current ? Tui.blue : Tui.off
            Icon {
                anchors.centerIn: parent
                name: line.icon
                size: 15
                stroke: 1.9
                color: "#ffffff"
            }
        }

        // vinkjeskolom voor lijsten zonder icoon
        Item {
            visible: line.icon === "" && line.numbered
            Layout.preferredWidth: 16
            Layout.preferredHeight: 16
            Icon {
                visible: line.current
                anchors.centerIn: parent
                name: "check"
                size: 15
                stroke: 2.2
                color: line.lit ? line.selTextColor : Tui.text
            }
        }

        Text {
            Layout.fillWidth: true
            text: line.text
            elide: Text.ElideRight
            color: line.lit ? line.selTextColor : line.textColor
            font.family: Tui.family
            font.pixelSize: Tui.size - (line.textDim ? 1 : 0)
            font.weight: line.current ? Font.DemiBold : line.textDim ? Tui.dimWeight : Font.Normal
        }

        Text {
            visible: line.detail !== ""
            text: line.detail
            color: line.lit && line.selTextColor !== Tui.text ? line.selTextColor : line.detailColor
            font.family: Tui.family
            font.pixelSize: Tui.size - (line.detailDim ? 2 : 1)
            font.weight: line.detailDim ? Tui.dimWeight : Font.Normal
        }

        RowLayout {
            id: acts
            visible: line.selected && children.length > 0
            spacing: 6
        }

        RowLayout {
            id: trail
            visible: children.length > 0
            spacing: 8
        }

        TuiSwitch {
            visible: line.hasSwitch
            stop: false
            checked: line.checked
            onToggled: line.clicked()
        }
    }
}
