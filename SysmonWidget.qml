// SysmonWidget.qml - cpu/ram/gpu/disk as one bar widget: one button, so the open-panel underline spans all of them.
// Order and visibility come from Config.sysmonItems / Config.sysmonOff.
import QtQuick
import QtQuick.Layouts
import Quickshell

Item {
    id: root
    property string widgetName: ""   // set by Zone
    readonly property var items: Config.sysmonItems.filter(s => Config.sysmonOn(s))

    implicitWidth: grid.implicitWidth
    implicitHeight: grid.implicitHeight

    GridLayout {
        id: grid
        anchors.centerIn: parent
        columns: Config.vertical ? 1 : Math.max(1, root.items.length)
        rowSpacing: Config.widgetSpacing
        columnSpacing: Config.widgetSpacing

        Repeater {
            model: root.items
            delegate: StatCell {
                required property string modelData
                widgetName: root.widgetName
                stat: SysStats[modelData]
                shortLabel: modelData.charAt(0).toUpperCase()
                longLabel: modelData
                format: Config[modelData + "Format"]
                kind: modelData === "cpu" ? "cores" : "mem"
            }
        }
    }

    MouseArea {
        anchors.fill: parent
        anchors.margins: -3
        cursorShape: Qt.PointingHandCursor
        onClicked: {
            const p = root.mapToItem(null, root.width / 2, root.height / 2);
            BarState.toggle("sysmon", p.x, p.y, QsWindow.window.screen);
        }
    }
}
