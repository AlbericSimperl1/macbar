// Zone.qml
import QtQuick
import QtQuick.Layouts
import Quickshell

GridLayout {
    id: zoneRoot
    property string zone: "left"
    readonly property bool vertical: Config.barPosition === "left" || Config.barPosition === "right"
    readonly property int n: Math.max(1, rep.count)

    flow: vertical ? GridLayout.TopToBottom : GridLayout.LeftToRight
    rows: vertical ? n : 1
    columns: vertical ? 1 : n
    rowSpacing: Config.widgetSpacing
    columnSpacing: Config.widgetSpacing

    Repeater {
        id: rep
        model: Config.widgetsForZone(zoneRoot.zone)

        delegate: Loader {
            id: slot
            required property string modelData
            sourceComponent: WidgetRegistry.componentFor(modelData)
            onLoaded: {
                if (item && item.widgetName !== undefined)
                    item.widgetName = modelData;
            }
            Layout.alignment: zoneRoot.vertical ? Qt.AlignHCenter : Qt.AlignVCenter
            visible: !item || item.wantVisible === undefined || item.wantVisible

            // de widget waarvan het panel open staat: de klik die het opende viel in deze widget (vastgelegd bij het openen)
            property bool panelOwner: false
            function checkOwner() {
                if (!BarState.panelOpen || !BarState.fromBar || !QsWindow.window || BarState.screenName !== QsWindow.window.screen.name) {
                    panelOwner = false;
                    return;
                }
                const p = slot.mapToItem(null, 0, 0);
                panelOwner = BarState.clickX >= p.x && BarState.clickX <= p.x + width && BarState.clickY >= p.y && BarState.clickY <= p.y + height;
            }
            Connections {
                target: BarState
                function onPanelOpenChanged() {
                    Qt.callLater(slot.checkOwner);
                }
                function onClickXChanged() {
                    Qt.callLater(slot.checkOwner);
                }
                function onClickYChanged() {
                    Qt.callLater(slot.checkOwner);
                }
                function onScreenNameChanged() {
                    Qt.callLater(slot.checkOwner);
                }
                function onFromBarChanged() {
                    Qt.callLater(slot.checkOwner);
                }
            }

            // open: de widget en zijn pill houden hun maat, alleen de inhoud wordt een chevron naar de bar toe
            readonly property real shortLen: Config.pillAcross(Config.widgetScale(modelData))
            Binding {
                target: slot.item
                property: "opacity"
                value: 0
                when: slot.panelOwner && slot.item !== null
            }
            Binding {
                target: slot.item
                property: "enabled"
                value: false
                when: slot.panelOwner && slot.item !== null
            }
            Icon {
                visible: slot.panelOwner
                anchors.centerIn: parent
                name: "chevron-" + ({
                        top: "up",
                        bottom: "down",
                        left: "left",
                        right: "right"
                    })[Config.barPosition]
                size: Math.round(slot.shortLen * 0.8)
                stroke: 2.2
            }
            MouseArea {
                visible: slot.panelOwner
                anchors.fill: parent
                cursorShape: Qt.PointingHandCursor
                onClicked: BarState.close()
            }
            // hover: zelfde aanwijzer, lager alpha; niet op spacers, widgets zonder klik/panel en rec (is zelf al een pill)
            readonly property bool hoverable: !Config.isSpacer(modelData) && ["ws", "battery", "rec"].indexOf(modelData) < 0
            HoverHandler {
                id: hov
                enabled: slot.hoverable
            }
            readonly property bool lit: panelOwner || hov.hovered
            readonly property bool pill: Config.widgetIndicator === "pill"

            // volledig ronde pill achter de widget (stijl "pill"), zelfde dikte als het media-eilandje, 7px lucht langs de bar.
            // Zwak bij hover, sterker als zijn panel open is; een widget die zelf een eilandje is krijgt precies dat eilandje
            Rectangle {
                readonly property bool own: !!(slot.item && slot.item.island) && !slot.panelOwner
                readonly property real across: own ? (Config.vertical ? slot.width : slot.height) : Config.pillAcross(Config.widgetScale(slot.modelData))
                readonly property real along: (Config.vertical ? slot.height : slot.width) + (own ? 0 : 14)
                visible: slot.pill
                opacity: slot.lit ? 1 : 0
                Behavior on opacity {
                    NumberAnimation {
                        duration: 120
                    }
                }
                z: -1
                width: Config.vertical ? across : along
                height: Config.vertical ? along : across
                radius: own ? Config.islandRadius : across / 2
                anchors.centerIn: parent
                color: Config.hoverTint(slot.panelOwner)
            }

            // lijntje tegen de binnenrand van de bar (de kant van de panels), over de breedte van de widget
            Rectangle {
                readonly property var win: QsWindow.window
                readonly property string pos: Config.barPosition
                // binnenrand in venstercoördinaten -> in die van de widget; opnieuw berekend bij elk openen
                readonly property point edge: {
                    if (!slot.lit || !win)
                        return Qt.point(0, 0);
                    const e = pos === "top" || pos === "left" ? win.bt : (pos === "bottom" ? win.height : win.width) - win.bt;
                    return slot.mapFromItem(null, e, e);
                }
                visible: !slot.pill && slot.lit
                opacity: slot.panelOwner ? 1 : 0.35
                x: Config.vertical ? (pos === "left" ? edge.x - 2 : edge.x) : 0
                y: Config.vertical ? 0 : (pos === "top" ? edge.y - 2 : edge.y)
                width: Config.vertical ? 2 : slot.width
                height: Config.vertical ? slot.height : 2
                color: Config.fgColor
            }
        }
    }
}
