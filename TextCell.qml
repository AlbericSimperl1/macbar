// TextCell.qml - text-mode widget: dim label + bold value ("vol 100%"), same look as StatCell
import QtQuick

Row {
    id: root
    property string widgetName: ""
    property string label: ""
    property string value: ""
    readonly property int fs: Config.fontPx(widgetName, Config.vertical ? 12 : 15)

    height: Math.round(24 * Config.widgetScale(widgetName))
    spacing: 6

    Text {
        height: parent.height
        verticalAlignment: Text.AlignVCenter
        text: root.label
        color: Qt.rgba(Config.fgColor.r, Config.fgColor.g, Config.fgColor.b, 0.85)
        font.family: Config.fontFamily
        font.pixelSize: root.fs
        font.capitalization: Config.fontCaps
    }
    Text {
        visible: root.value !== ""
        height: parent.height
        verticalAlignment: Text.AlignVCenter
        text: Config.wrapValue(root.value)
        color: Config.fgColor
        font.family: Config.fontFamily
        font.pixelSize: root.fs
        font.capitalization: Config.fontCaps
        font.bold: true
    }
}
