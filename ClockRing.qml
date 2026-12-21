// ClockRing.qml - ring bij de klok (timer, pomodoro): wat er nog over is, van vol naar leeg; gedimd als hij gepauzeerd is
import QtQuick
import QtQuick.Shapes

Shape {
    id: ring
    property bool running
    property real fraction
    property color tone: "#ff9f0a"
    readonly property real d: Config.iconPx("clock", 16)
    readonly property real r: d / 2 - 1
    opacity: running ? 1 : 0.45
    implicitWidth: d
    implicitHeight: d
    preferredRendererType: Shape.CurveRenderer
    ShapePath {
        strokeColor: Qt.alpha(Config.fgColor, 0.25)
        strokeWidth: 2
        fillColor: "transparent"
        PathAngleArc {
            centerX: ring.d / 2
            centerY: ring.d / 2
            radiusX: ring.r
            radiusY: ring.r
            sweepAngle: 360
        }
    }
    ShapePath {
        strokeColor: ring.running ? ring.tone : Config.fgColor
        strokeWidth: 2
        fillColor: "transparent"
        capStyle: ShapePath.RoundCap
        PathAngleArc {
            centerX: ring.d / 2
            centerY: ring.d / 2
            radiusX: ring.r
            radiusY: ring.r
            startAngle: -90
            sweepAngle: 360 * ring.fraction
        }
    }
}
