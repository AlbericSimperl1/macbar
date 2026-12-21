// TuiMeter.qml - schuifregelaar zoals macOS: dunne capsule, witte vulling en een pilvormig knopje;
// ook als alleen-lezen meter (zonder knopje): slepen, klikken en optioneel scrollen
import QtQuick
import QtQuick.Layouts

Item {
    id: meter

    property real from: 0
    property real to: 100
    property real value: 0
    property real tick: -1        // streepje op deze waarde, bv. 100% bij volume tot 150%
    property string label
    property bool muted: false
    property color color: Tui.text
    property bool interactive: true
    property real wheelStep: 0    // 0: scrollen gaat door naar de lijst eromheen

    signal moved(real v)
    signal touched

    readonly property bool tuiStop: interactive
    readonly property string hint: ""
    function adjust(d) {
        const step = wheelStep > 0 ? wheelStep : (to - from) / 20;
        moved(Math.max(from, Math.min(to, value + d * step)));
    }
    function activate() {
    }

    readonly property real fraction: to > from ? Math.max(0, Math.min(1, (value - from) / (to - from))) : 0

    Layout.fillWidth: true
    implicitHeight: Tui.lineH

    Text {
        id: labelText
        visible: meter.label !== ""
        anchors.right: parent.right
        anchors.rightMargin: 4
        anchors.verticalCenter: parent.verticalCenter
        width: Math.max(implicitWidth, 38)
        horizontalAlignment: Text.AlignRight
        text: meter.label
        color: Tui.dim
        font.family: Tui.family
        font.pixelSize: Tui.statusSize - 1
        font.weight: Tui.dimWeight
        font.features: ({ "tnum": 1 })
    }

    Item {
        id: bar
        readonly property real knobW: meter.interactive ? 26 : 0
        anchors.left: parent.left
        anchors.right: labelText.visible ? labelText.left : parent.right
        anchors.rightMargin: labelText.visible ? 12 : 0
        anchors.verticalCenter: parent.verticalCenter
        height: Tui.meterH

        Rectangle {
            id: track
            anchors.verticalCenter: parent.verticalCenter
            width: parent.width
            height: 6
            radius: 3
            color: "#2effffff"
        }
        Rectangle {
            anchors.verticalCenter: parent.verticalCenter
            width: Math.max(height, knob.x + bar.knobW / 2) * (meter.fraction > 0 || meter.interactive ? 1 : 0)
            height: 6
            radius: 3
            color: meter.muted ? Tui.dim : meter.color
        }
        Rectangle {
            visible: meter.tick >= meter.from && meter.tick <= meter.to
            x: (meter.tick - meter.from) / (meter.to - meter.from) * (bar.width - bar.knobW) + bar.knobW / 2
            anchors.verticalCenter: parent.verticalCenter
            width: 1.5
            height: 12
            radius: 1
            color: Tui.dim
        }
        // glazen knopje: wit met een zachte rand, net als de sliders in Bedieningspaneel
        Rectangle {
            id: knob
            visible: meter.interactive
            x: meter.fraction * (bar.width - bar.knobW)
            anchors.verticalCenter: parent.verticalCenter
            width: bar.knobW
            height: 18
            radius: 9
            color: "#ffffff"
            border.width: Tui.isCursor(meter) ? 2 : 1
            border.color: Tui.isCursor(meter) ? Tui.blue : "#26000000"
            scale: ma.pressed ? 1.18 : ma.containsMouse ? 1.08 : 1
            Behavior on scale {
                NumberAnimation {
                    duration: ma.pressed ? 420 : 220
                    easing.type: Easing.OutBack
                    easing.overshoot: 2.6
                }
            }
        }
    }

    MouseArea {
        id: ma
        anchors.left: bar.left
        anchors.right: bar.right
        anchors.top: parent.top
        anchors.bottom: parent.bottom
        enabled: meter.interactive
        hoverEnabled: true
        preventStealing: true
        cursorShape: Qt.PointingHandCursor

        function apply(x) {
            meter.moved(meter.from + (meter.to - meter.from) * Math.max(0, Math.min(1, (x - bar.knobW / 2) / (width - bar.knobW))));
        }
        onPressed: m => {
            meter.touched();
            apply(m.x);
        }
        onPositionChanged: m => {
            if (pressed)
                apply(m.x);
        }
        onWheel: w => {
            if (meter.wheelStep > 0)
                meter.moved(Math.max(meter.from, Math.min(meter.to, meter.value + (w.angleDelta.y > 0 ? meter.wheelStep : -meter.wheelStep))));
            else
                w.accepted = false;
        }
    }
}
