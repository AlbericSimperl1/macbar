// TuiBars.qml - signaalsterkte als het wi-fi-waaiertje van macOS
import QtQuick

Icon {
    id: bars
    property int pct: 0
    property bool selected: false
    color: Tui.text
    name: pct >= 67 ? "wifi" : pct >= 34 ? "wifi-2" : "wifi-1"
    size: 16
}
