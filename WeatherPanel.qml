// WeatherPanel.qml - zoals de Weer-widget van macOS: een luchtkaart met plaats, temperatuur en de komende uren,
// daaronder de dagen met temperatuurbalkjes en een paar details in tegels
import QtQuick
import QtQuick.Layouts

TuiPanel {
    id: root

    onVisibleChanged: if (visible && (!Weather.ready || Date.now() - Weather.updated.getTime() > 10 * 60000))
        Weather.refresh()

    readonly property int lo: Math.min.apply(null, Weather.days.map(d => d.min).concat([Weather.low]))
    readonly property int hi: Math.max.apply(null, Weather.days.map(d => d.max).concat([Weather.high]))

    // temperatuur -> kleur van het balkje, koud blauw tot warm oranje
    function tint(t) {
        return t <= 0 ? "#5ac8fa" : t <= 10 ? "#64d2ff" : t <= 18 ? "#a8e063" : t <= 25 ? "#ffd60a" : "#ff9f0a";
    }

    TuiLine {
        visible: !Weather.ready
        numbered: false
        selectable: false
        text: Weather.failed ? "Weather isn't available right now" : "Loading weather…"
        textColor: Tui.dim
    }

    // ── luchtkaart ──
    Rectangle {
        visible: Weather.ready
        Layout.fillWidth: true
        implicitHeight: sky.implicitHeight + 28
        radius: 18
        gradient: Gradient {
            GradientStop {
                position: 0
                color: ({ clear: "#3d8eea", night: "#1c2a4f", rain: "#5a6b80", cloudy: "#6b8099" })[Weather.mood]
            }
            GradientStop {
                position: 1
                color: ({ clear: "#1f63c4", night: "#0b1328", rain: "#323d4c", cloudy: "#3d4b5e" })[Weather.mood]
            }
        }

        ColumnLayout {
            id: sky
            anchors.fill: parent
            anchors.margins: 14
            spacing: 2

            RowLayout {
                Layout.fillWidth: true
                Text {
                    Layout.fillWidth: true
                    text: Weather.place
                    elide: Text.ElideRight
                    color: "#ffffff"
                    font.family: Tui.family
                    font.pixelSize: 16
                    font.weight: Font.DemiBold
                }
                Icon {
                    name: Weather.icon
                    size: 26
                    stroke: 1.8
                    color: "#ffffff"
                }
            }
            Text {
                text: Weather.tempText
                color: "#ffffff"
                font.family: Tui.family
                font.pixelSize: 54
                font.weight: Font.Light
            }
            Text {
                text: Weather.desc
                color: "#ffffff"
                font.family: Tui.family
                font.pixelSize: 13
                font.weight: Font.Medium
            }
            Text {
                text: "H:" + Weather.high + "°  L:" + Weather.low + "°"
                color: "#e6ffffff"
                font.family: Tui.family
                font.pixelSize: 13
                font.weight: Font.Medium
            }

            Rectangle {
                Layout.fillWidth: true
                Layout.topMargin: 10
                Layout.bottomMargin: 8
                implicitHeight: 1
                color: "#33ffffff"
            }

            RowLayout {
                Layout.fillWidth: true
                spacing: 0
                Repeater {
                    model: Weather.hours
                    delegate: ColumnLayout {
                        required property var modelData
                        Layout.fillWidth: true
                        Layout.preferredWidth: 1
                        Layout.maximumWidth: Number.POSITIVE_INFINITY  // anders begrenzen de teksten de breedte
                        spacing: 6
                        Text {
                            Layout.alignment: Qt.AlignHCenter
                            text: modelData.label
                            color: "#e6ffffff"
                            font.family: Tui.family
                            font.pixelSize: 12
                            font.weight: Font.Medium
                        }
                        Icon {
                            Layout.alignment: Qt.AlignHCenter
                            name: modelData.icon
                            size: 20
                            color: "#ffffff"
                        }
                        Text {
                            Layout.alignment: Qt.AlignHCenter
                            text: modelData.temp
                            color: "#ffffff"
                            font.family: Tui.family
                            font.pixelSize: 14
                            font.weight: Font.Medium
                        }
                    }
                }
            }
        }
    }

    // ── de komende dagen ──
    TuiPane {
        visible: Weather.days.length > 0
        title: Weather.days.length + "-Day Forecast"

        Repeater {
            model: Weather.days
            delegate: RowLayout {
                id: day
                required property var modelData
                required property int index
                Layout.fillWidth: true
                Layout.preferredHeight: Tui.lineH + 4
                Layout.leftMargin: 8
                Layout.rightMargin: 8
                spacing: 10

                Text {
                    Layout.preferredWidth: 52
                    text: day.modelData.label
                    color: Tui.text
                    font.family: Tui.family
                    font.pixelSize: Tui.size
                    font.weight: Font.Medium
                }
                ColumnLayout {
                    Layout.preferredWidth: 30
                    spacing: 0
                    Icon {
                        Layout.alignment: Qt.AlignHCenter
                        name: day.modelData.icon
                        size: 18
                        color: Tui.text
                    }
                    Text {
                        visible: day.modelData.rain >= 30
                        Layout.alignment: Qt.AlignHCenter
                        text: day.modelData.rain + "%"
                        color: "#64d2ff"
                        font.family: Tui.family
                        font.pixelSize: 10
                        font.weight: Font.DemiBold
                    }
                }
                Text {
                    Layout.preferredWidth: 30
                    horizontalAlignment: Text.AlignRight
                    text: day.modelData.min + "°"
                    color: Tui.dim
                    font.family: Tui.family
                    font.pixelSize: Tui.size - 1
                    font.weight: Tui.dimWeight
                }
                // het balkje: waar deze dag valt binnen het bereik van alle dagen
                Item {
                    Layout.fillWidth: true
                    implicitHeight: 5
                    Rectangle {
                        anchors.fill: parent
                        radius: 2.5
                        color: "#24ffffff"
                    }
                    Rectangle {
                        readonly property real span: Math.max(1, root.hi - root.lo)
                        x: (day.modelData.min - root.lo) / span * parent.width
                        width: Math.max(height, (day.modelData.max - day.modelData.min) / span * parent.width)
                        height: parent.height
                        radius: 2.5
                        gradient: Gradient {
                            orientation: Gradient.Horizontal
                            GradientStop {
                                position: 0
                                color: root.tint(day.modelData.min)
                            }
                            GradientStop {
                                position: 1
                                color: root.tint(day.modelData.max)
                            }
                        }
                    }
                    // vandaag: een stip op de huidige temperatuur
                    Rectangle {
                        visible: day.index === 0
                        x: (Weather.temp - root.lo) / Math.max(1, root.hi - root.lo) * parent.width - width / 2
                        anchors.verticalCenter: parent.verticalCenter
                        width: 7
                        height: 7
                        radius: 3.5
                        color: "#ffffff"
                        border.width: 1.5
                        border.color: "#40000000"
                    }
                }
                Text {
                    Layout.preferredWidth: 30
                    text: day.modelData.max + "°"
                    color: Tui.text
                    font.family: Tui.family
                    font.pixelSize: Tui.size
                }
            }
        }
    }

    // ── details als kleine tegels ──
    GridLayout {
        visible: Weather.ready
        Layout.fillWidth: true
        Layout.topMargin: 4
        columns: 2
        columnSpacing: 8
        rowSpacing: 8

        Repeater {
            model: [
                {
                    icon: "thermo",
                    title: "Feels Like",
                    value: Weather.feels + "°"
                },
                {
                    icon: "drop",
                    title: "Humidity",
                    value: Weather.humidity + "%"
                },
                {
                    icon: "wind",
                    title: "Wind",
                    value: Weather.wind + " km/h"
                },
                {
                    icon: "sun",
                    title: "UV Index",
                    value: String(Weather.uv)
                }
            ]
            delegate: Rectangle {
                required property var modelData
                Layout.fillWidth: true
                implicitHeight: 64
                radius: 14
                color: BarState.glassLiquid ? "transparent" : Tui.card

                CcGlass {
                    visible: BarState.glassLiquid
                    anchors.fill: parent
                    radius: parent.radius
                    tint: 0.32
                }

                Column {
                    anchors.left: parent.left
                    anchors.top: parent.top
                    anchors.margins: 11
                    spacing: 6
                    Row {
                        spacing: 5
                        Icon {
                            anchors.verticalCenter: parent.verticalCenter
                            name: modelData.icon
                            size: 12
                            color: Tui.dim
                        }
                        Text {
                            text: modelData.title.toUpperCase()
                            color: Tui.dim
                            font.family: Tui.family
                            font.pixelSize: 10
                            font.weight: Tui.dimWeight
                        }
                    }
                    Text {
                        text: modelData.value
                        color: Tui.text
                        font.family: Tui.family
                        font.pixelSize: 20
                        font.weight: Font.Medium
                    }
                }
            }
        }
    }

    Text {
        visible: Weather.ready
        Layout.alignment: Qt.AlignRight
        Layout.rightMargin: 6
        text: "Updated " + Qt.formatTime(Weather.updated, "HH:mm") + " · wttr.in"
        color: Tui.dim
        font.family: Tui.family
        font.pixelSize: 10
        font.weight: Tui.dimWeight
    }
}
