// TuiTabs.qml - gesegmenteerde keuze zoals macOS: capsule, het gekozen segment lichter
import QtQuick

Rectangle {
    id: tabs
    property var model: []     // [{ key, label }] of gewoon strings
    property string current
    signal picked(string key)

    implicitWidth: row.implicitWidth + 4
    implicitHeight: Tui.lineH
    radius: height / 2
    color: BarState.glassLiquid ? "transparent" : "#1affffff"

    CcGlass {
        visible: BarState.glassLiquid
        anchors.fill: parent
        radius: parent.radius
        tint: 0.32
    }

    Row {
        id: row
        anchors.centerIn: parent
        spacing: 2

        Repeater {
            model: tabs.model
            delegate: SChip {
                required property var modelData
                readonly property string key: typeof modelData === "string" ? modelData : modelData.key
                label: typeof modelData === "string" ? (modelData || "none") : modelData.label
                sel: tabs.current === key
                height: Tui.lineH - 4
                onActivated: tabs.picked(key)
            }
        }
    }
}
