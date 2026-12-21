// RecIndicator.qml - rode pill met stop-icoon + duur zolang wf-recorder draait; klik stopt de opname
import QtQuick
import Quickshell
import Quickshell.Io

Item {
    id: ic
    property string widgetName: ""   // set by Zone
    property bool recording: false
    property real startedAt: 0
    property real now: 0
    onRecordingChanged: startedAt = recording ? Date.now() : 0
    readonly property string elapsed: {
        const s = Math.max(0, Math.floor((now - startedAt) / 1000));
        return String(Math.floor(s / 60)).padStart(2, "0") + ":" + String(s % 60).padStart(2, "0");
    }
    readonly property bool wantVisible: recording

    readonly property real s: Config.widgetScale(widgetName)
    implicitWidth: pill.width
    implicitHeight: pill.height

    Process {
        id: check
        command: ["pgrep", "-x", "wf-recorder"]
        onExited: code => ic.recording = code === 0
    }
    Timer {
        interval: 1000
        running: true
        repeat: true
        triggeredOnStart: true
        onTriggered: {
            check.running = true;
            ic.now = Date.now();
        }
    }
    Process {
        id: stopper
        command: [Quickshell.env("HOME") + "/.config/hypr/scripts/record.sh"]
    }

    // rode pill zoals macOS: witte cirkel met stop-vierkantje en de duur
    Rectangle {
        id: pill
        anchors.centerIn: parent
        height: Config.pillAcross(ic.s)
        width: Math.round(recRow.implicitWidth + height * 0.8)
        radius: height / 2
        color: "#ff3b30"

        Row {
            id: recRow
            anchors.centerIn: parent
            spacing: Math.round(5 * ic.s)
            Rectangle {
                anchors.verticalCenter: parent.verticalCenter
                width: Math.round(pill.height * 0.65)
                height: width
                radius: width / 2
                color: "transparent"
                border.color: "white"
                border.width: Math.max(1, Math.round(1.5 * ic.s))
                Rectangle {
                    anchors.centerIn: parent
                    width: Math.round(pill.height * 0.25)
                    height: width
                    radius: 1
                    color: "white"
                }
            }
            Text {
                visible: !Config.vertical
                anchors.verticalCenter: parent.verticalCenter
                text: ic.elapsed
                color: "white"
                font.family: Config.fontFamily
                font.pixelSize: Math.min(Config.fontPx(ic.widgetName, 13), Math.round(pill.height * 0.72))
                font.weight: Font.DemiBold
                font.features: ({ "tnum": 1 })
            }
        }
    }

    MouseArea {
        anchors.fill: parent
        anchors.margins: -3
        cursorShape: Qt.PointingHandCursor
        onClicked: stopper.running = true
    }
}
