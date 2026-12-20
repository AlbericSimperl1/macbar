// PanelIcon.qml - fixed-height cell, line icon (or glyph) centered, click toggles a panel
import QtQuick
import Quickshell

Item {
    id: ic
    property string widgetName: ""   // set by Zone
    property string panel: ""
    property string glyph: ""
    property string icon: ""       // naam uit Icons; wint van glyph
    property string badge: ""      // klein getal rechts van het icoon (meldingen)
    property bool dim: false       // uit (bluetooth uit, geen netwerk)
    property int size: 25
    property real dy: 0            // per-icon vertical nudge
    property string textLabel: ""  // Config.textMode: shown instead of the glyph
    property string textValue: ""
    readonly property bool asText: Config.textMode && textLabel !== ""
    readonly property bool inRow: icon !== "" || badge !== ""   // icon or glyph with a badge next to it
    property var action: null      // functie in plaats van een panel (bv. Spotlight)
    default property alias extra: overlay.data
    signal rightClicked

    implicitWidth: asText ? cell.width : (ic.inRow ? iconRow.implicitWidth + 4 : Math.max(18, label.implicitWidth))
    implicitHeight: Math.round(24 * Config.widgetScale(widgetName))

    TextCell {
        id: cell
        visible: ic.asText
        anchors.centerIn: parent
        widgetName: ic.widgetName
        label: ic.textLabel
        value: ic.textValue
    }

    Row {
        id: iconRow
        visible: !ic.asText && ic.inRow
        anchors.centerIn: parent
        spacing: 4
        opacity: ic.dim ? 0.45 : 1

        Icon {
            visible: ic.icon !== ""
            anchors.verticalCenter: parent.verticalCenter
            name: ic.icon
            size: Config.iconPx(ic.widgetName, 20)
        }
        Text {
            visible: ic.icon === ""
            anchors.verticalCenter: parent.verticalCenter
            anchors.verticalCenterOffset: ic.dy
            text: ic.glyph
            color: Config.fgColor
            font.family: Config.iconFont
            font.pixelSize: Config.iconPx(ic.widgetName, ic.size)
        }
        Text {
            visible: ic.badge !== ""
            anchors.verticalCenter: parent.verticalCenter
            text: ic.badge
            color: Config.fgColor
            font.family: Config.fontFamily
            font.pixelSize: Config.fontPx(ic.widgetName, 14)
        }
    }

    Text {
        id: label
        visible: !ic.asText && !ic.inRow
        anchors.centerIn: parent
        anchors.verticalCenterOffset: ic.dy
        verticalAlignment: Text.AlignVCenter
        horizontalAlignment: Text.AlignHCenter
        text: ic.glyph
        color: Config.fgColor
        font.family: Config.iconFont
        font.pixelSize: Config.iconPx(ic.widgetName, ic.size)
    }

    Item {
        id: overlay
        anchors.fill: parent
    }

    MouseArea {
        anchors.fill: parent
        anchors.margins: -3
        cursorShape: Qt.PointingHandCursor
        acceptedButtons: Qt.LeftButton | Qt.RightButton
        onClicked: mouse => {
            if (mouse.button === Qt.RightButton) {
                ic.rightClicked();
            } else if (ic.action) {
                ic.action();
            } else {
                const p = ic.mapToItem(null, ic.width / 2, ic.height / 2);
                BarState.toggle(ic.panel, p.x, p.y, QsWindow.window.screen);
            }
        }
    }
}
