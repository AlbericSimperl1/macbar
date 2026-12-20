// bar/horizontaal/NotificationToast.qml
import QtQuick
import QtQuick.Layouts
import Quickshell
import Quickshell.Wayland
import Quickshell.Widgets

PanelWindow {
    id: toastWindow
    visible: Notifications.toasts.count > 0
    implicitWidth: 340
    implicitHeight: 700
    color: "transparent"
    exclusiveZone: 0

    WlrLayershell.namespace: "quickshell"
    WlrLayershell.layer: WlrLayer.Overlay
    WlrLayershell.keyboardFocus: WlrKeyboardFocus.None

    // Midden bovenaan
    anchors {
        top: true
        left: true
        right: true
    }
    margins {
        top: 8
        left: 0
        right: 0
    }

    // Alleen de toasts zelf vangen input
    mask: Region {
        item: toastCol
    }

    // Container die de toasts horizontaal centreert
    Item {
        id: centerBox
        anchors.top: parent.top
        anchors.horizontalCenter: parent.horizontalCenter
        width: toastCol.width
        height: toastCol.height

        Column {
            id: toastCol
            width: Config.toastWidth
            spacing: 8

            Repeater {
                model: Notifications.toasts

                delegate: Rectangle {
                    id: toast
                    required property string tid
                    required property string appName
                    required property string icon
                    required property string glyph
                    required property string title
                    required property string body
                    required property real value
                    required property int timeout
                    required property int token

                    // volume/brightness: icoon, balk en waarde op één rij
                    readonly property bool slider: value >= 0
                    // korte osd (mic, uitgang): icoon, waarde vet, wat het is gedimd
                    readonly property bool compact: !slider && appName === "" && icon === "" && glyph !== "music" && Icons.has(glyph)
                    readonly property bool muted: body === "Muted"

                    width: toastCol.width
                    height: Math.max(slider || compact ? 46 : Config.toastMinHeight, (slider ? osdRow : compact ? compactRow : toastRow).implicitHeight + (slider || compact ? 0 : 26))
                    radius: slider || compact ? 12 : 14
                    // zelfde glas als de panels; Hyprland blurt erachter (layer_rule op namespace "quickshell")
                    color: Config.panelBg
                    border.width: 1
                    border.color: Config.borderColor

                    onTokenChanged: life.restart()

                    Timer {
                        id: life
                        interval: toast.timeout > 0 ? toast.timeout : 5000
                        running: true
                        onTriggered: Notifications.dismissToast(toast.tid)
                    }

                    MouseArea {
                        anchors.fill: parent
                        cursorShape: Qt.PointingHandCursor
                        onClicked: Notifications.dismissToast(toast.tid)
                    }

                    RowLayout {
                        id: osdRow
                        visible: toast.slider
                        x: 16
                        anchors.verticalCenter: parent.verticalCenter
                        width: parent.width - 32
                        spacing: 12

                        Icon {
                            name: Icons.has(toast.glyph) ? toast.glyph : "volume-2"
                            size: 18
                        }
                        TuiMeter {
                            interactive: false
                            muted: toast.muted
                            value: toast.value * 100
                        }
                        Text {
                            // vaste breedte zodat de balk niet verspringt
                            Layout.preferredWidth: pctMetrics.width
                            horizontalAlignment: Text.AlignRight
                            text: toast.muted ? "mute" : toast.body.replace("%", "")
                            color: Config.fgColor
                            font.family: Config.fontFamily
                            font.pixelSize: Tui.size

                            TextMetrics {
                                id: pctMetrics
                                text: "mute"
                                font.family: Config.fontFamily
                                font.pixelSize: Tui.size
                            }
                        }
                    }

                    RowLayout {
                        id: compactRow
                        visible: toast.compact
                        x: 16
                        anchors.verticalCenter: parent.verticalCenter
                        width: parent.width - 32
                        spacing: 12

                        Icon {
                            name: toast.glyph
                            size: 18
                            color: toast.muted ? Tui.danger : Config.fgColor
                        }
                        Text {
                            Layout.fillWidth: true
                            text: toast.body
                            elide: Text.ElideRight
                            color: toast.muted ? Tui.danger : Config.fgColor
                            font.family: Config.fontFamily
                            font.pixelSize: Tui.size
                            font.bold: true
                        }
                        Text {
                            text: toast.title
                            color: Tui.dim
                            font.family: Config.fontFamily
                            font.pixelSize: Tui.size - 2
                        }
                    }

                    RowLayout {
                        id: toastRow
                        visible: !toast.slider && !toast.compact
                        x: 14
                        anchors.verticalCenter: parent.verticalCenter
                        width: parent.width - 28
                        spacing: 12

                        // app-icoon: afbeelding van de melding, anders een lijnicoon of glyph op grijs
                        // ClippingRectangle: gewone clip negeert radius, de cover had scherpe hoeken
                        ClippingRectangle {
                            // muziek: cover zo hoog als de tekst, van "now playing" tot artiest
                            readonly property real side: toast.glyph === "music" ? textCol.implicitHeight : 44
                            Layout.preferredWidth: side
                            Layout.preferredHeight: side
                            Layout.alignment: Qt.AlignTop
                            radius: 8
                            color: "#3a3a3c"

                            Image {
                                id: toastImg
                                anchors.fill: parent
                                source: toast.icon
                                fillMode: Image.PreserveAspectCrop
                                asynchronous: true
                                sourceSize.width: 128
                                sourceSize.height: 128
                                visible: status === Image.Ready
                            }
                            Icon {
                                anchors.centerIn: parent
                                visible: toastImg.status !== Image.Ready && Icons.has(toast.glyph || "bell")
                                name: toast.glyph || "bell"
                                size: 20
                            }
                            Text {
                                anchors.centerIn: parent
                                visible: toastImg.status !== Image.Ready && toast.glyph !== "" && !Icons.has(toast.glyph)
                                text: toast.glyph
                                color: Config.fgColor
                                font.family: "MesloLGL Nerd Font Propo"
                                font.pixelSize: 24
                            }
                        }

                        Column {
                            id: textCol
                            Layout.fillWidth: true
                            spacing: 2

                            Row {
                                width: parent.width
                                Text {
                                    width: parent.width - nowText.width
                                    text: toast.appName !== "" ? toast.appName : "now playing"
                                    color: Tui.dim
                                    font.family: Config.fontFamily
                                    font.pixelSize: Config.toastAppFontSize
                                    elide: Text.ElideRight
                                }
                                Text {
                                    id: nowText
                                    text: "now"
                                    color: Tui.dim
                                    font.family: Config.fontFamily
                                    font.pixelSize: Config.toastAppFontSize
                                }
                            }

                            Text {
                                visible: toast.title !== ""
                                width: parent.width
                                text: toast.title
                                color: Config.fgColor
                                font.family: Config.fontFamily
                                font.pixelSize: Config.toastTitleFontSize
                                font.bold: true
                                wrapMode: Text.Wrap
                                maximumLineCount: 2
                                elide: Text.ElideRight
                            }

                            Text {
                                visible: toast.body !== ""
                                width: parent.width
                                text: toast.body
                                color: Tui.dim
                                font.family: Config.fontFamily
                                font.pixelSize: Config.toastBodyFontSize
                                wrapMode: Text.Wrap
                                maximumLineCount: 3
                                elide: Text.ElideRight
                            }
                        }
                    }
                }
            }
        }
    }
}
