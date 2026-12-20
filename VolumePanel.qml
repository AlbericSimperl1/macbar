// VolumePanel.qml - Now Playing (MediaPane, alleen als media samen met volume staat), uitgang (volume, apparaten en volume per app) en invoer (microfoon + apparaten)
import QtQuick
import QtQuick.Layouts
import Quickshell.Services.Pipewire

TuiPanel {
    id: root

    readonly property var sink: Pipewire.defaultAudioSink
    readonly property var audio: sink ? sink.audio : null
    readonly property real vol: audio ? (audio.volume || 0) : 0
    readonly property bool muted: audio ? audio.muted : false
    readonly property var sinks: Pipewire.nodes.values.filter(n => n.isSink && !n.isStream && n.audio)

    readonly property var source: Pipewire.defaultAudioSource
    readonly property var micAudio: source ? source.audio : null
    readonly property real micVol: micAudio ? (micAudio.volume || 0) : 0
    readonly property bool micMuted: micAudio ? micAudio.muted : false
    readonly property var sources: Pipewire.nodes.values.filter(n => !n.isSink && !n.isStream && n.audio)

    // afspelende apps
    readonly property var streams: Pipewire.nodes.values.filter(n => n.isSink && n.isStream && n.audio)

    function nameOf(n) {
        return n ? (n.description || n.nickname || n.name) : "No Output";
    }
    function appOf(n) {
        return String(n.properties["application.name"] || n.description || n.name || "App");
    }
    // soort aansluiting als woord in de detailkolom
    function kindOf(n) {
        const id = ((n.name || "") + " " + (n.description || "")).toLowerCase();
        return id.includes("bluez") ? "Bluetooth" : id.includes("hdmi") || id.includes("displayport") ? "HDMI" : id.includes("usb") ? "USB" : id.includes("easyeffects") ? "Effects" : id.includes("analog") ? "Built-in" : "";
    }
    function pct(v) {
        return Math.round(v * 100) + "%";
    }
    function setVol(v) {
        if (!audio)
            return;
        audio.muted = false;
        audio.volume = Math.max(0, Math.min(1.5, v));
    }

    // audio props are only valid on bound nodes
    PwObjectTracker {
        objects: root.sinks.concat(root.sources, root.streams)
    }

    // los van media (Config.mediaIsland) staat Now Playing in zijn eigen panel
    MediaPane {
        id: nowPlaying
        visible: nowPlaying.hasPlayer && !Config.mediaIsland
    }

    TuiPane {
        title: "Output · " + (root.muted ? "Muted" : root.pct(root.vol))

        RowLayout {
            Layout.fillWidth: true
            Layout.preferredHeight: 34
            Layout.rightMargin: 4
            spacing: 8

            SIconBtn {
                Layout.preferredWidth: 32
                Layout.preferredHeight: 28
                icon: root.muted || root.vol === 0 ? "volume-x" : root.vol < 0.33 ? "volume-0" : root.vol < 0.66 ? "volume-1" : "volume-2"
                iconSize: 16
                onActivated: if (root.audio)
                    root.audio.muted = !root.audio.muted
            }
            TuiMeter {
                from: 0
                to: 1.5
                tick: 1
                value: root.vol
                muted: root.muted
                wheelStep: 0.05
                label: root.pct(root.vol)
                onMoved: v => root.setVol(v)
            }
        }

        Repeater {
            model: root.sinks

            delegate: TuiLine {
                required property var modelData
                required property int index
                number: String(index + 1)
                text: root.nameOf(modelData)
                current: modelData === root.sink
                detail: root.kindOf(modelData)
                hint: "switch output"
                onClicked: Pipewire.preferredDefaultAudioSink = modelData
            }
        }

        // afspelende apps, elk met een eigen volume
        Repeater {
            model: root.streams

            delegate: RowLayout {
                id: app
                required property var modelData
                required property int index
                readonly property var a: modelData.audio
                Layout.fillWidth: true
                Layout.preferredHeight: Tui.lineH
                Layout.rightMargin: 4
                spacing: 12

                Text {
                    Layout.leftMargin: 8
                    Layout.preferredWidth: 110
                    text: root.appOf(app.modelData)
                    elide: Text.ElideRight
                    color: Tui.text
                    font.family: Tui.family
                    font.pixelSize: Tui.size
                }
                TuiMeter {
                    from: 0
                    to: 1
                    value: app.a ? app.a.volume : 0
                    muted: app.a ? app.a.muted : false
                    wheelStep: 0.05
                    label: app.a ? Math.round(app.a.volume * 100) + "" : ""
                    onMoved: v => {
                        if (app.a)
                            app.a.volume = v;
                    }
                }
            }
        }
    }

    TuiPane {
        visible: root.sources.length > 0
        title: "Input · " + (root.micMuted ? "Muted" : root.pct(root.micVol))

        RowLayout {
            Layout.fillWidth: true
            Layout.preferredHeight: 34
            Layout.rightMargin: 4
            spacing: 8

            SIconBtn {
                Layout.preferredWidth: 32
                Layout.preferredHeight: 28
                icon: root.micMuted ? "mic-off" : "mic"
                iconSize: 16
                onActivated: if (root.micAudio)
                    root.micAudio.muted = !root.micAudio.muted
            }
            TuiMeter {
                from: 0
                to: 1
                value: root.micVol
                muted: root.micMuted
                wheelStep: 0.05
                label: root.pct(root.micVol)
                onMoved: v => {
                    if (!root.micAudio)
                        return;
                    root.micAudio.muted = false;
                    root.micAudio.volume = v;
                }
            }
        }

        Repeater {
            model: root.sources

            delegate: TuiLine {
                required property var modelData
                required property int index
                number: String(root.sinks.length + index + 1)
                text: root.nameOf(modelData)
                current: modelData === root.source
                detail: root.kindOf(modelData)
                hint: "switch input"
                onClicked: Pipewire.preferredDefaultAudioSource = modelData
            }
        }
    }
}
