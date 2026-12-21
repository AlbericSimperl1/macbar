// CcGlass.qml - Bedieningspaneel: glasplaat. Liquid Glass (shader die de momentopname achter de tegel breekt)
// of een doorschijnende capsule op de gewone vervaging
import QtQuick

Item {
    id: gl
    property real radius: height / 2
    readonly property real pad: 10
    property real tint: 0.3      // hoeveel donkere tint over de gebroken achtergrond (meer = beter leesbaar)
    // kleur van de tint uit Config.glassColor; zijn alpha schaalt elke tint (0.45 = standaard, bar en panel hebben tint 0.45)
    readonly property color tintColor: Config.glassColor
    property real rim: 0.45      // sterkte van de glanslijn langs de rand
    property real ringW: -1.2    // dikte van de "hoeklicht"-randlijn (negatief = hoeklicht, 0 = geen)
    // standaard het glas van het open panel; de bar geeft zijn eigen achtergrond mee
    property bool liquid: BarState.glassLiquid
    property Item backdrop: BarState.glassBackdrop
    property real bezel: Math.min(height * 0.36, 26)
    // optioneel: een tweede rechthoek (in eigen coördinaten) die met holle hoeken van straal fillet aan dit glas vastgroeit
    property rect join: Qt.rect(0, 0, 0, 0)
    property real joinRadius: 0
    property real fillet: 0
    // > 0: dit glas zelf leest geen backdrop maar ligt als tint en glans op de blur van Hyprland; join gaat over zoveel px over in de backdrop
    property real live: 0
    // wat de shader moet bedekken: dit glas plus de tweede rechthoek
    readonly property rect area: join.width > 0 ? Qt.rect(Math.min(0, join.x), Math.min(0, join.y), Math.max(width, join.x + join.width) - Math.min(0, join.x), Math.max(height, join.y + join.height) - Math.min(0, join.y)) : Qt.rect(0, 0, width, height)
    // positie in het venster: telt de x/y van elke voorouder op, zodat het meebeweegt als iets verschuift
    readonly property point fp: {
        let px = 0, py = 0, it = gl;
        const stop = gl.backdrop ? gl.backdrop.parent : null;
        while (it && it !== stop) {
            px += it.x;
            py += it.y;
            it = it.parent;
        }
        return Qt.point(px, py);
    }

    Rectangle {
        visible: !gl.liquid
        anchors.fill: parent
        radius: gl.radius
        color: "#24ffffff"
        border.width: 1
        border.color: "#1affffff"
    }
    // alleen aangemaakt als er een momentopname is (anders klaagt ShaderEffect over een lege textuur)
    Loader {
        active: gl.liquid && gl.backdrop !== null
        sourceComponent: ShaderEffect {
            x: gl.area.x - gl.pad
            y: gl.area.y - gl.pad
            width: gl.area.width + 2 * gl.pad
            height: gl.area.height + 2 * gl.pad
            fragmentShader: Qt.resolvedUrl("shaders/liquidglass.frag.qsb")
            property variant src: gl.backdrop
            property vector2d itemSize: Qt.vector2d(width, height)
            property vector2d glassSize: Qt.vector2d(gl.width, gl.height)
            readonly property Item bd: gl.backdrop
            property vector2d srcSize: bd ? Qt.vector2d(bd.width, bd.height) : Qt.vector2d(1, 1)
            property vector2d srcOffset: bd ? Qt.vector2d(gl.fp.x + x - bd.x, gl.fp.y + y - bd.y) : Qt.vector2d(0, 0)
            property real pad: gl.pad
            property real radius: gl.radius
            property real bezel: gl.bezel
            property real thickness: 35
            property real dispersion: 0.08
            property real blurPx: 3
            property real tintMix: Math.min(1, gl.tint * gl.tintColor.a / 0.45)
            property vector3d tintRgb: Qt.vector3d(gl.tintColor.r, gl.tintColor.g, gl.tintColor.b)
            property real saturation: 1.25
            property real dark: 1
            property real debug: 0
            property real rim: gl.rim
            property real grain: 0.006
            property real magnify: 0.06
            property real shadowAmt: 0
            property real rimTint: 1
            property real ringW: gl.ringW
            property real flatInner: 1
            property vector2d boxOff: Qt.vector2d(-gl.area.x, -gl.area.y)
            property vector2d box2Pos: Qt.vector2d(gl.join.x, gl.join.y)
            property vector2d box2Size: Qt.vector2d(gl.join.width, gl.join.height)
            property real box2Radius: gl.joinRadius
            property real fillet: gl.fillet
            property real live: gl.live
    }
    }
}
