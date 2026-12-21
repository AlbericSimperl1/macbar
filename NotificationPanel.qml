// NotificationPanel.qml - meldingen per app, nieuwste eerst; klik klapt een melding uit, niet storen in de kop
import QtQuick
import QtQuick.Layouts

TuiPanel {
    id: root

    // [{ app, items }] in volgorde van de nieuwste melding per app
    readonly property var groups: {
        const out = [];
        const byApp = {};
        Notifications.history.forEach(n => {
            const app = n.appName || "System";
            if (!byApp[app]) {
                byApp[app] = {
                    app: app,
                    items: []
                };
                out.push(byApp[app]);
            }
            byApp[app].items.push(n);
        });
        return out;
    }

    // 14.28 vandaag, anders de dag
    function stamp(t) {
        const d = new Date(t);
        const now = new Date(Notifications.now);
        if (d.toDateString() === now.toDateString())
            return Qt.formatDateTime(d, "HH:mm");
        return d.toLocaleDateString(Qt.locale(Config.dateLocale), "d MMM");
    }

    header: TuiHeader {
        title: "Notifications" + (Notifications.history.length > 0 ? " · " + Notifications.history.length : "")
        detail: "Do Not Disturb"
        hasSwitch: true
        checked: Notifications.dndEnabled
        onToggled: Notifications.toggleDnd()
    }

    buttons: [
        TuiAction {
            visible: Notifications.history.length > 0
            key: "c"
            text: "Clear All"
            font.pixelSize: Tui.statusSize
            onClicked: Notifications.clearAll()
        }
    ]

    TuiLine {
        visible: Notifications.history.length === 0
        numbered: false
        selectable: false
        text: "No Notifications"
        textColor: Tui.dim
    }

    Repeater {
        model: root.groups

        delegate: TuiPane {
            id: group
            required property var modelData
            title: modelData.app + " · " + modelData.items.length

            Repeater {
                model: group.modelData.items

                delegate: Item {
                    id: card
                    required property var modelData
                    readonly property var n: modelData
                    readonly property bool tuiStop: true
                    readonly property bool expanded: Notifications.expandedKey === n.key
                    readonly property bool selected: visible && (Tui.keys ? Tui.cursor === card : cardHover.hovered)
                    readonly property string hint: expanded ? "collapse" : "expand"

                    Layout.fillWidth: true
                    implicitHeight: col.implicitHeight

                    onSelectedChanged: {
                        if (selected)
                            Tui.cursor = card;
                        else if (Tui.cursor === card && !Tui.keys)
                            Tui.cursor = null;
                    }

                    function rowActions() {
                        return Tui.actionsIn([cardActions]);
                    }
                    function activate() {
                        Notifications.toggleExpand(n.key);
                    }

                    Rectangle {
                        anchors.fill: parent
                        visible: card.selected
                        radius: 8
                        color: Tui.hover
                    }

                    MouseArea {
                        anchors.fill: parent
                        acceptedButtons: Qt.LeftButton | Qt.RightButton
                        onClicked: mouse => {
                            if (mouse.button === Qt.RightButton)
                                Notifications.invokeDefault(card.n.key);
                            else
                                Notifications.toggleExpand(card.n.key);
                        }
                    }

                    HoverHandler {
                        id: cardHover
                        cursorShape: Qt.PointingHandCursor
                    }

                    // melding zoals in het Berichtencentrum: app-icoon, vette titel met de tijd rechts, tekst eronder
                    RowLayout {
                        id: col
                        anchors.left: parent.left
                        anchors.right: parent.right
                        anchors.leftMargin: 8
                        anchors.rightMargin: 10
                        spacing: 10

                        Item {
                            Layout.alignment: Qt.AlignTop
                            Layout.topMargin: 9
                            Layout.preferredWidth: 30
                            Layout.preferredHeight: 30
                            Image {
                                id: appIcon
                                anchors.fill: parent
                                source: card.n.icon || ""
                                sourceSize: Qt.size(60, 60)
                                fillMode: Image.PreserveAspectFit
                                asynchronous: true
                            }
                            Rectangle {
                                visible: appIcon.status !== Image.Ready
                                anchors.fill: parent
                                radius: 8
                                color: Tui.off
                                Icon {
                                    anchors.centerIn: parent
                                    name: "bell"
                                    size: 15
                                    color: "#ffffff"
                                }
                            }
                        }

                        ColumnLayout {
                            Layout.fillWidth: true
                            Layout.topMargin: 8
                            Layout.bottomMargin: 8
                            spacing: 1

                            RowLayout {
                                Layout.fillWidth: true
                                spacing: 8
                                Text {
                                    Layout.fillWidth: true
                                    text: card.n.summary
                                    elide: Text.ElideRight
                                    color: card.n.urgency === 2 ? Tui.danger : Tui.text
                                    font.family: Tui.family
                                    font.pixelSize: 13
                                    font.weight: Font.DemiBold
                                }
                                Text {
                                    text: root.stamp(card.n.time)
                                    color: Tui.dim
                                    font.family: Tui.family
                                    font.pixelSize: 11
                                    font.weight: Tui.dimWeight
                                }
                            }
                            Text {
                                visible: card.n.body !== ""
                                Layout.fillWidth: true
                                text: card.expanded ? card.n.body : card.n.body.replace(/\s+/g, " ")
                                wrapMode: card.expanded ? Text.Wrap : Text.NoWrap
                                maximumLineCount: card.expanded ? 40 : 2
                                elide: Text.ElideRight
                                color: card.expanded ? Tui.text : Tui.dim
                                font.family: Tui.family
                                font.pixelSize: card.expanded ? 13 : 12
                                font.weight: card.expanded ? Font.Normal : Tui.dimWeight
                            }
                            RowLayout {
                                id: cardActions
                                visible: card.selected
                                Layout.topMargin: 6
                                spacing: 6

                                Repeater {
                                    model: card.n.actions ? card.n.actions : []
                                    delegate: TuiAction {
                                        required property var modelData
                                        visible: modelData.text !== ""
                                        text: modelData.text
                                        onClicked: Notifications.invoke(card.n.key, modelData.identifier)
                                    }
                                }
                                TuiAction {
                                    text: "Dismiss"
                                    onClicked: Notifications.remove(card.n.key)
                                }
                            }
                        }
                    }
                }
            }
        }
    }
}
