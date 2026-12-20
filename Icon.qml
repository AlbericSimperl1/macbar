// Icon.qml - lijnicoon uit Icons, geschaald van 24×24 naar size
import QtQuick
import QtQuick.Shapes

Item {
    id: icon
    property string name
    property real size: 16
    property color color: Config.fgColor
    property real stroke: 1.7
    readonly property var def: Icons.paths[name] || ({})

    implicitWidth: size
    implicitHeight: size

    Shape {
        width: 24
        height: 24
        scale: icon.size / 24
        transformOrigin: Item.TopLeft
        preferredRendererType: Shape.CurveRenderer

        ShapePath {
            strokeColor: icon.def.s ? icon.color : "transparent"
            strokeWidth: icon.def.s ? icon.stroke : 0
            fillColor: "transparent"
            capStyle: ShapePath.RoundCap
            joinStyle: ShapePath.RoundJoin
            PathSvg {
                path: icon.def.s || "M0 0"
            }
        }
        ShapePath {
            strokeColor: "transparent"
            strokeWidth: 0
            fillColor: icon.def.f ? icon.color : "transparent"
            PathSvg {
                path: icon.def.f || "M0 0"
            }
        }
    }
}
