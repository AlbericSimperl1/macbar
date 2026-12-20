// DateWidget.qml - horizontal: Config.dateFormat ("ma 2 nov")   vertical: stacked "ma / 2 / 11"
// linkerklik: kalender, rechterklik: actieve reminders
import QtQuick
import Quickshell

Text {
    id: root
    property date now: new Date()
    readonly property var loc: Qt.locale(Config.dateLocale)

    text: Config.vertical
        ? loc.dayName(now.getDay(), Locale.ShortFormat).replace(/\./g, "").toLowerCase().slice(0, 2) + "\n" + now.getDate() + "\n" + (now.getMonth() + 1)
        : now.toLocaleDateString(loc, Config.dateFormat).toLowerCase()
    horizontalAlignment: Text.AlignHCenter
    color: Config.fgColor // same look as the clock
    font.family: Config.fontFamily
    font.pixelSize: Config.fontPx("date", 15)
    font.weight: Font.Bold
    font.capitalization: Config.fontCaps

    Timer {
        interval: 60000
        running: true
        repeat: true
        onTriggered: root.now = new Date()
    }

    MouseArea {
        anchors.fill: parent
        anchors.margins: -3
        cursorShape: Qt.PointingHandCursor
        acceptedButtons: Qt.LeftButton | Qt.RightButton
        onClicked: mouse => {
            const p = root.mapToItem(null, root.width / 2, root.height / 2);
            BarState.toggle(mouse.button === Qt.RightButton ? "reminders" : "calendar", p.x, p.y, QsWindow.window.screen);
        }
    }
}
