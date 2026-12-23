// Icons.qml - lijniconen uit het design: 24×24 SVG-paden. s = lijnen (1.7 dik, ronde uiteinden), f = gevuld
pragma Singleton
import QtQuick
import Quickshell

Singleton {
    readonly property string _arc1: "M8.5 15.5a5.5 5.5 0 0 1 7 0"
    readonly property string _arc2: "M5 12a10.5 10.5 0 0 1 14 0"
    readonly property string _arc3: "M2 8.5a15 15 0 0 1 20 0"
    readonly property string _dot: "M10.8 19a1.2 1.2 0 1 0 2.4 0a1.2 1.2 0 1 0 -2.4 0"
    readonly property string _speaker: "M4 9h4l5-4v14l-5-4H4z"
    readonly property string _wave1: "M16.5 8.5a5 5 0 0 1 0 7"
    readonly property string _wave2: "M19 6a8.5 8.5 0 0 1 0 12"
    readonly property string _bell: "M6 16v-5a6 6 0 0 1 12 0v5l2 2H4zM10 21h4"
    // gevulde bel in twee helften, met een open strook voor de schuine streep (zoals stille modus in iOS)
    readonly property string _bellCut: "M9.6 5.5A6 6 0 0 1 18 11V13.9zM6.06 10.16A6 6 0 0 0 6 11V16l-2 2H13.9z"
    readonly property string _mic: "M12 3a3 3 0 0 1 3 3v5a3 3 0 0 1-6 0V6a3 3 0 0 1 3-3zM5 11a7 7 0 0 0 14 0M12 18v3"
    readonly property string _gear: "M10.3 4.3c.4-1.8 2.9-1.8 3.4 0a1.7 1.7 0 0 0 2.6 1.1c1.5-.9 3.3.8 2.4 2.4a1.7 1.7 0 0 0 1 2.6c1.8.4 1.8 2.9 0 3.4a1.7 1.7 0 0 0-1 2.6c.9 1.5-.8 3.3-2.4 2.4a1.7 1.7 0 0 0-2.6 1c-.4 1.8-2.9 1.8-3.4 0a1.7 1.7 0 0 0-2.6-1c-1.5.9-3.3-.8-2.4-2.4a1.7 1.7 0 0 0-1-2.6c-1.8-.4-1.8-2.9 0-3.4a1.7 1.7 0 0 0 1-2.6c-.9-1.5.8-3.3 2.4-2.4c1 .6 2.3.1 2.6-1.1zM9 12a3 3 0 1 0 6 0a3 3 0 1 0 -6 0"  // filled: odd-even fill keeps the centre hole open
    readonly property string _slash: "M3 3l18 18"

    readonly property var paths: ({
            "wifi": {
                s: _arc1 + _arc2 + _arc3,
                f: _dot
            },
            "wifi-1": {
                s: _arc1,
                f: _dot
            },
            "wifi-2": {
                s: _arc1 + _arc2,
                f: _dot
            },
            "wifi-3": {
                s: _arc1 + _arc2 + _arc3,
                f: _dot
            },
            "wifi-off": {
                s: _arc1 + _arc2 + _arc3 + _slash,
                f: _dot
            },
            "ethernet": {
                s: "M5.5 7L1.5 12l4 5M18.5 7l4 5-4 5",
                f: "M6.1 12a1.5 1.5 0 1 0 3 0a1.5 1.5 0 1 0 -3 0M10.5 12a1.5 1.5 0 1 0 3 0a1.5 1.5 0 1 0 -3 0M14.9 12a1.5 1.5 0 1 0 3 0a1.5 1.5 0 1 0 -3 0"
            },
            "bluetooth": {
                s: "M7 7l10 10-5 5V2l5 5L7 17"
            },
            "headphones": {
                s: "M4 14v-2a8 8 0 0 1 16 0v2M4.5 14h1a1.5 1.5 0 0 1 1.5 1.5v3a1.5 1.5 0 0 1-1.5 1.5h-1A1.5 1.5 0 0 1 3 18.5v-3A1.5 1.5 0 0 1 4.5 14zM18.5 14h1a1.5 1.5 0 0 1 1.5 1.5v3a1.5 1.5 0 0 1-1.5 1.5h-1a1.5 1.5 0 0 1-1.5-1.5v-3a1.5 1.5 0 0 1 1.5-1.5z"
            },
            "mouse": {
                s: "M12 3a6 6 0 0 1 6 6v6a6 6 0 0 1-12 0V9a6 6 0 0 1 6-6zM12 7v4"
            },
            "keyboard": {
                s: "M4 6h16a1 1 0 0 1 1 1v10a1 1 0 0 1-1 1H4a1 1 0 0 1-1-1V7a1 1 0 0 1 1-1zM7 10h0M11 10h0M15 10h0M8 14h8"
            },
            "phone": {
                s: "M8 2h8a2 2 0 0 1 2 2v16a2 2 0 0 1-2 2H8a2 2 0 0 1-2-2V4a2 2 0 0 1 2-2zM11 18h2"
            },
            "monitor": {
                s: "M5 4h14a2 2 0 0 1 2 2v8a2 2 0 0 1-2 2H5a2 2 0 0 1-2-2V6a2 2 0 0 1 2-2zM8 20h8M12 16v4"
            },
            "sun": {
                s: "M8 12a4 4 0 1 0 8 0a4 4 0 1 0 -8 0M12 2v2M12 20v2M2 12h2M20 12h2M4.9 4.9l1.4 1.4M17.7 17.7l1.4 1.4M4.9 19.1l1.4-1.4M17.7 6.3l1.4-1.4"
            },
            "moon": {
                s: "M20 14.5A8 8 0 1 1 9.5 4a6.5 6.5 0 0 0 10.5 10.5z"
            },
            "sunset": {
                s: "M7 16a5 5 0 0 1 10 0M3 16h18M6 20h12M12 4v4M4.9 9.4l1.4 1.4M19.1 9.4l-1.4 1.4"
            },
            "coffee": {
                s: "M5 9h11v4a5 5 0 0 1-5 5h-1a5 5 0 0 1-5-5zM16 10.5h1.5a2.5 2.5 0 0 1 0 5H15.5M4 21h14M8.5 3.5v2.5M12 3.5v2.5"
            },
            "volume-0": {
                s: _speaker,
                f: _speaker
            },
            "volume-1": {
                s: _speaker + _wave1,
                f: _speaker
            },
            "volume-2": {
                s: _speaker + _wave1 + _wave2,
                f: _speaker
            },
            "volume-x": {
                s: _speaker + "M16 9l5 6M21 9l-5 6",
                f: _speaker
            },
            "mic": {
                s: _mic
            },
            "mic-off": {
                s: _mic + _slash
            },
            "alarm": {
                s: "M4 13a8 8 0 1 0 16 0a8 8 0 1 0 -16 0M12 9v4l2 2M5 3L2 6M22 6l-3-3M6.4 18.7L4 21M17.6 18.7L20 21"
            },
            "bell": {
                s: _bell,
                f: "M6 16v-5a6 6 0 0 1 12 0v5l2 2H4z"
            },
            "bell-off": {
                s: _bellCut + "M10 21h4" + _slash,
                f: _bellCut
            },
            "gear": {
                s: _gear,
                f: _gear
            },
            "menu": {
                s: "M4 6h16M4 12h16M4 18h16"
            },
            "sliders": {
                s: "M4 6h9M19 6h1M4 12h3M11 12h9M4 18h11M19 18h1M14 6a2 2 0 1 0 4 0a2 2 0 1 0 -4 0M7 12a2 2 0 1 0 4 0a2 2 0 1 0 -4 0M15 18a2 2 0 1 0 4 0a2 2 0 1 0 -4 0"
            },
            "power": {
                s: "M12 3v9M6.3 6.8a8 8 0 1 0 11.4 0"
            },
            "lock": {
                s: "M7 11h10a2 2 0 0 1 2 2v6a2 2 0 0 1-2 2H7a2 2 0 0 1-2-2v-6a2 2 0 0 1 2-2zM8 11V8a4 4 0 0 1 8 0v3"
            },
            "logout": {
                s: "M15 4h4v16h-4M10 8l-4 4 4 4M6 12h10"
            },
            "restart": {
                s: "M20 12a8 8 0 1 1-2.3-5.6M20 4v4h-4"
            },
            "gauge": {
                s: "M4 17a8 8 0 1 1 16 0M12 17l4-5"
            },
            "play": {
                f: "M7 5l12 7-12 7z"
            },
            "pause": {
                f: "M7 5h2a1 1 0 0 1 1 1v12a1 1 0 0 1-1 1H7a1 1 0 0 1-1-1V6a1 1 0 0 1 1-1zM15 5h2a1 1 0 0 1 1 1v12a1 1 0 0 1-1 1h-2a1 1 0 0 1-1-1V6a1 1 0 0 1 1-1z"
            },
            "next": {
                s: "M19 5v14",
                f: "M5 5l10 7-10 7z"
            },
            "prev": {
                s: "M5 5v14",
                f: "M19 5L9 12l10 7z"
            },
            "shuffle": {
                s: "M3 7h3l9 10h5M3 17h3l3-3.3M14 8.5L15 7h5M17 4l3 3-3 3M17 14l3 3-3 3"
            },
            "repeat": {
                s: "M4 11V9a3 3 0 0 1 3-3h12l-3-3M20 13v2a3 3 0 0 1-3 3H5l3 3"
            },
            "music": {
                s: "M9 18V5l11-2v13M3 18a3 3 0 1 0 6 0a3 3 0 1 0 -6 0M14 16a3 3 0 1 0 6 0a3 3 0 1 0 -6 0"
            },
            "camera": {
                s: "M5 6h2l1.5-2h7L17 6h2a2 2 0 0 1 2 2v9a2 2 0 0 1-2 2H5a2 2 0 0 1-2-2V8a2 2 0 0 1 2-2zM8.5 12.5a3.5 3.5 0 1 0 7 0a3.5 3.5 0 1 0 -7 0"
            },
            "check": {
                s: "M5 12l5 5 9-10"
            },
            "x": {
                s: "M6 6l12 12M18 6L6 18"
            },
            "plus": {
                s: "M12 5v14M5 12h14"
            },
            "chevron-left": {
                s: "M15 6l-6 6 6 6"
            },
            "chevron-right": {
                s: "M9 6l6 6-6 6"
            },
            "chevron-up": {
                s: "M6 15l6-6 6 6"
            },
            "chevron-down": {
                s: "M6 9l6 6 6-6"
            },
            "rotate": {
                s: "M4 12a8 8 0 0 1 13.7-5.6M20 4v4h-4M20 12a8 8 0 0 1-13.7 5.6M4 20v-4h4"
            },
            // schermopname: ring met een stip
            "record": {
                s: "M4 12a8 8 0 1 0 16 0a8 8 0 1 0 -16 0",
                f: "M8.5 12a3.5 3.5 0 1 0 7 0a3.5 3.5 0 1 0 -7 0"
            },
            // wallpaper: lijstje met een berg en een zon
            "image": {
                s: "M6 4h12a2 2 0 0 1 2 2v12a2 2 0 0 1-2 2H6a2 2 0 0 1-2-2V6a2 2 0 0 1 2-2zM4 16l4.5-4.5 4 4 2.5-2.5 5 5",
                f: "M13.8 8.8a1.6 1.6 0 1 0 3.2 0a1.6 1.6 0 1 0 -3.2 0"
            },
            "search": {
                s: "M4 10.5a6.5 6.5 0 1 0 13 0a6.5 6.5 0 1 0 -13 0M15.3 15.3L20 20"
            },
            // Bedieningspaneel: control-center.svg uit lickintosh (bovenste schakelaar open, onderste gevuld met uitgespaard bolletje)
            "control": {
                s: "M6.5 2.6h11a3.9 3.9 0 0 1 0 7.8h-11a3.9 3.9 0 0 1 0-7.8z",
                f: "M4.15 6.5a2.35 2.35 0 1 0 4.7 0a2.35 2.35 0 1 0 -4.7 0M6.5 12.8h11a4.7 4.7 0 0 1 0 9.4h-11a4.7 4.7 0 0 1 0-9.4zM15.15 17.5a2.35 2.35 0 1 0 4.7 0a2.35 2.35 0 1 0 -4.7 0"
            },
            "cloud": {
                s: "M7 18a4.5 4.5 0 0 1-.6-8.96A6 6 0 0 1 17.7 9.6a4.2 4.2 0 0 1-.7 8.4z"
            },
            "cloud-sun": {
                s: "M8 2.5v1.5M3 7.5h1.5M4.5 4l1 1M11.5 4l-1 1M5.2 10.3a3.2 3.2 0 0 1 5.4-4.3M9 20a3.5 3.5 0 0 1-.5-6.97A4.8 4.8 0 0 1 17.6 12.4a3.4 3.4 0 0 1-.6 7.6z"
            },
            "rain": {
                s: "M7 15a4.5 4.5 0 0 1-.6-8.96A6 6 0 0 1 17.7 6.6a4.2 4.2 0 0 1-.7 8.4zM8.5 18.5l-1 2.5M12.5 18.5l-1 2.5M16.5 18.5l-1 2.5"
            },
            "snow": {
                s: "M7 15a4.5 4.5 0 0 1-.6-8.96A6 6 0 0 1 17.7 6.6a4.2 4.2 0 0 1-.7 8.4zM8 19h.01M12 19h.01M16 19h.01M10 21.5h.01M14 21.5h.01"
            },
            "storm": {
                s: "M7 15a4.5 4.5 0 0 1-.6-8.96A6 6 0 0 1 17.7 6.6a4.2 4.2 0 0 1-.7 8.4zM13 15l-2.5 3.5h3.5L11.5 22"
            },
            "fog": {
                s: "M6 9a6 6 0 0 1 12 0M4 13h16M6 17h12M8 21h8"
            },
            "drop": {
                s: "M12 3.5c3 4 6 7 6 10.5a6 6 0 0 1-12 0c0-3.5 3-6.5 6-10.5z"
            },
            "wind": {
                s: "M3 8h10a3 3 0 1 0-3-3M3 12h15a3 3 0 1 1-3 3M3 16h6"
            },
            "thermo": {
                s: "M10 13.5V5a2 2 0 0 1 4 0v8.5a4 4 0 1 1-4 0zM12 9v6"
            }
        })

    function has(name) {
        return paths[name] !== undefined;
    }
}
