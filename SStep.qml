// SStep.qml - instelling met een waarde die je met ‹ › of links/rechts doorloopt (resolutie, schaal...)
import QtQuick
import QtQuick.Layouts

RowLayout {
    id: st
    property string label
    property string value
    signal stepped(int d)

    readonly property bool tuiStop: true
    readonly property string hint: "next"
    function adjust(d) {
        stepped(d);
    }
    function activate() {
        stepped(1);
    }

    Layout.fillWidth: true
    Layout.leftMargin: 8
    Layout.rightMargin: 4
    Layout.preferredHeight: Tui.lineH
    spacing: 6

    SLbl {
        text: st.label
        selected: Tui.isCursor(st)
    }

    Repeater {
        model: [-1, 0, 1]
        delegate: Text {
            required property int modelData
            text: modelData < 0 ? "‹" : modelData > 0 ? "›" : st.value
            color: modelData === 0 ? Tui.text : (arrowMa.containsMouse ? Tui.text : Tui.dim)
            font.family: Tui.family
            font.pixelSize: Tui.size - (modelData === 0 ? 0 : 1)
            font.weight: modelData === 0 ? Font.Bold : Tui.dimWeight
            MouseArea {
                id: arrowMa
                enabled: modelData !== 0
                anchors.fill: parent
                anchors.margins: -4
                hoverEnabled: true
                cursorShape: Qt.PointingHandCursor
                onClicked: st.stepped(modelData)
            }
        }
    }
}
