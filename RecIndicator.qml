// RecIndicator.qml - rode stip + duur zolang wf-recorder draait; klik stopt de opname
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

    implicitWidth: recRow.implicitWidth
    implicitHeight: Math.round(24 * Config.widgetScale(widgetName))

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

    Row {
        id: recRow
        anchors.centerIn: parent
        spacing: 6
        Rectangle {
            anchors.verticalCenter: parent.verticalCenter
            width: 8
            height: 8
            radius: 4
            color: "#ff453a"
        }
        Text {
            visible: !Config.vertical
            anchors.verticalCenter: parent.verticalCenter
            text: "rec " + ic.elapsed
            color: "#ff453a"
            font.family: Config.fontFamily
            font.pixelSize: Config.fontPx(ic.widgetName, 15)
        }
    }

    MouseArea {
        anchors.fill: parent
        anchors.margins: -3
        cursorShape: Qt.PointingHandCursor
        onClicked: stopper.running = true
    }
}
