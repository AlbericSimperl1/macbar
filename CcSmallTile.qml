// CcSmallTile.qml - Bedieningspaneel: kleine ronde tegel met alleen een icoon; aan = de hele tegel wit, het icoon in zijn eigen kleur.
// Rechtsklik opent panel (als dat gezet is)
import QtQuick

Item {
    id: st
    property string icon
    property bool on: false
    property color onColor: Tui.blue
    property string panel
    property real pop: 0
    signal clicked
    readonly property bool hovered: stTile.hovered
    readonly property bool pressed: stTile.pressed
    onOnChanged: stPop.restart()
    scale: pressed ? 0.97 : 1
    Behavior on scale {
        NumberAnimation {
            duration: 200
            easing.type: Easing.OutBack
            easing.overshoot: 2.4
        }
    }
    CcTile {
        id: stTile
        // altijd een cirkel, midden in zijn vak
        anchors.centerIn: parent
        width: Math.min(st.width, st.height)
        height: width
        white: st.on
        onClicked: st.clicked()
        onRightClicked: if (st.panel !== "")
            BarState.open(st.panel)
    }
        SequentialAnimation {
            id: stPop
            NumberAnimation {
                target: st
                property: "pop"
                to: 1
                duration: 120
                easing.type: Easing.OutCubic
            }
            NumberAnimation {
                target: st
                property: "pop"
                to: 0
                duration: 420
                easing.type: Easing.OutQuint
            }
        }
        Icon {
            anchors.centerIn: parent
            name: st.icon
            size: 22
            stroke: 1.9
            color: st.on ? st.onColor : Tui.text
            scale: (st.pressed ? 0.88 : 1) - 0.22 * st.pop
            rotation: (st.on ? -14 : 14) * st.pop
            Behavior on color {
                ColorAnimation {
                    duration: 320
                    easing.type: Easing.OutCubic
                }
            }
            Behavior on scale {
                NumberAnimation {
                    duration: 230
                    easing.type: Easing.OutBack
                    easing.overshoot: 3.2
                }
            }
        }
}
