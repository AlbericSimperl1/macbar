// WindowWidget.qml - app icon + title of the focused window; vertical bar: icon only
import QtQuick
import Quickshell
import Quickshell.Hyprland
import Quickshell.Io
import Quickshell.Widgets

Item {
    id: root
    visible: win !== null
    implicitWidth: row.implicitWidth
    implicitHeight: row.implicitHeight

    readonly property var win: Hyprland.activeToplevel
    readonly property string appId: win ? (win.wayland ? win.wayland.appId : (win.lastIpcObject.class || "")) : ""
    readonly property var entry: appId ? DesktopEntries.heuristicLookup(appId) : null
    readonly property int px: Config.fontPx("window", 15)
    readonly property string appName: entry ? entry.name : appId
    // drop a trailing " - Discord" / " — Mozilla Firefox" so the app name isn't shown twice
    readonly property string shortTitle: {
        const t = win ? win.title : "";
        if (!appName) return t;
        const n = appName.replace(/[.*+?^${}()|[\]\\]/g, "\\$&");
        return t.replace(new RegExp("\\s+[-—|]\\s+[^-—|]*" + n + "[^-—|]*$", "i"), "");
    }

    // IconImage {
    //     anchors.verticalCenter: parent.verticalCenter
    //     implicitSize: Config.iconPx("window", 18)
    //     source: Quickshell.iconPath(root.entry ? root.entry.icon : root.appId, "application-x-executable")
    // }

    Process {
        id: overview
    }

    Row {
        id: row
        spacing: 10

        Text {
            visible: root.appName !== ""
            anchors.verticalCenter: parent.verticalCenter
            text: root.appName
            color: Config.fgColor
            font.family: Config.fontFamily
            font.pixelSize: root.px
            font.bold: true
            font.capitalization: Config.fontCaps
        }
        Text {
            visible: Config.windowTitle && !Config.vertical && root.shortTitle !== "" && root.shortTitle !== root.appName
            anchors.verticalCenter: parent.verticalCenter
            width: Math.min(implicitWidth, root.px * 24)
            elide: Text.ElideRight
            text: root.shortTitle
            color: Qt.rgba(Config.fgColor.r, Config.fgColor.g, Config.fgColor.b, 0.65)
            font.family: Config.fontFamily
            font.pixelSize: root.px
            font.capitalization: Config.fontCaps
        }
    }

    MouseArea {
        anchors.fill: parent
        cursorShape: Qt.PointingHandCursor
        acceptedButtons: Qt.LeftButton | Qt.RightButton
        onClicked: mouse => {
            overview.command = ["hyprctl", "eval", mouse.button === Qt.RightButton ? "hl.plugin.hymission.stage_toggle()" : "hl.plugin.hymission.toggle()"];
            overview.running = true;
        }
    }
}
