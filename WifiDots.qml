// WifiDots.qml - wifi-icoon met de sterkte in de boogjes; ethernet-icoon als er een kabel in zit
import QtQuick
import Quickshell
import Quickshell.Networking

Item {
    id: root
    readonly property bool vertical: Config.barPosition === "left" || Config.barPosition === "right"

    readonly property var wifiDevice: {
        if (!Networking.devices)
            return null;
        const devs = Networking.devices.values;
        for (let i = 0; i < devs.length; i++)
            if (devs[i] && devs[i].type === DeviceType.Wifi)
                return devs[i];
        return null;
    }
    readonly property var connectedWifi: {
        if (!wifiDevice || !wifiDevice.networks)
            return null;
        const nets = wifiDevice.networks.values;
        for (let i = 0; i < nets.length; i++)
            if (nets[i] && nets[i].connected)
                return nets[i];
        return null;
    }
    readonly property bool wired: {
        if (!Networking.devices)
            return false;
        return Networking.devices.values.some(d => d && d.type === DeviceType.Wired && d.connected);
    }
    readonly property real signalStrength: connectedWifi ? (connectedWifi.signalStrength || 0) : 0
    readonly property int level: !connectedWifi ? 0 : signalStrength >= 0.66 ? 3 : signalStrength >= 0.33 ? 2 : 1
    readonly property real px: Config.iconPx("wifi", 20)

    implicitWidth: Config.textMode ? cell.width : px + 4
    implicitHeight: 24

    TextCell {
        id: cell
        visible: Config.textMode
        anchors.centerIn: parent
        widgetName: "wifi"
        label: "wifi"
        value: root.wired ? "eth" : root.connectedWifi ? Math.round(root.signalStrength * 100) + "%" : "-"
    }

    Item {
        visible: !Config.textMode
        anchors.centerIn: parent
        width: root.px
        height: root.px

        Icon {
            visible: !root.wired
            name: Networking.wifiEnabled ? "wifi" : "wifi-off"
            size: root.px
            opacity: root.level > 0 ? 0.3 : 0.45
        }
        Icon {
            visible: !root.wired && root.level > 0
            name: "wifi-" + root.level
            size: root.px
        }
        Icon {
            visible: root.wired
            name: "ethernet"
            size: root.px
        }
    }

    MouseArea {
        anchors.fill: parent
        anchors.margins: -4
        cursorShape: Qt.PointingHandCursor
        onClicked: {
            const p = root.mapToItem(null, root.width / 2, root.height / 2);
            BarState.toggle("wifi", p.x, p.y, QsWindow.window.screen);
        }
    }
}
