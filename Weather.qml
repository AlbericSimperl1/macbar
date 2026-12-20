// Weather.qml - weer van wttr.in (geen sleutel; zonder Config.weatherLocation zoekt wttr de plek bij het IP-adres)
pragma Singleton
import QtQuick
import Quickshell
import Quickshell.Io

Singleton {
    id: w

    property var data: null
    property bool failed: false
    property date updated

    readonly property var cur: data && data.current_condition ? data.current_condition[0] : null
    readonly property bool ready: cur !== null
    readonly property string place: data && data.nearest_area ? data.nearest_area[0].areaName[0].value : ""
    readonly property int temp: ready ? parseInt(cur.temp_C) : 0
    readonly property int feels: ready ? parseInt(cur.FeelsLikeC) : 0
    readonly property int humidity: ready ? parseInt(cur.humidity) : 0
    readonly property int wind: ready ? parseInt(cur.windspeedKmph) : 0
    readonly property int uv: ready ? parseInt(cur.uvIndex) : 0
    readonly property string desc: ready ? cur.weatherDesc[0].value.trim() : ""
    readonly property string tempText: ready ? temp + "°" : "--"
    readonly property var today: data && data.weather ? data.weather[0] : null
    readonly property int high: today ? parseInt(today.maxtempC) : 0
    readonly property int low: today ? parseInt(today.mintempC) : 0

    // nacht tussen zonsondergang en -opkomst van vandaag ("07:45 AM")
    readonly property bool night: {
        if (!today)
            return false;
        const a = today.astronomy[0], n = new Date(), m = n.getHours() * 60 + n.getMinutes();
        return m < mins(a.sunrise) || m > mins(a.sunset);
    }
    readonly property string icon: ready ? iconFor(cur.weatherCode, night) : "cloud"
    // grove soort voor de kleur van de kaart: clear | cloudy | rain | night
    readonly property string mood: !ready ? "cloudy" : night ? "night" : ["sun", "cloud-sun"].indexOf(icon) >= 0 ? "clear" : ["rain", "storm", "snow"].indexOf(icon) >= 0 ? "rain" : "cloudy"

    function mins(s) {
        const m = /(\d+):(\d+)\s*(AM|PM)/i.exec(s || "");
        if (!m)
            return -1;
        return (parseInt(m[1]) % 12 + (m[3].toUpperCase() === "PM" ? 12 : 0)) * 60 + parseInt(m[2]);
    }

    // WWO-weercodes van wttr.in -> icoon
    function iconFor(code, isNight) {
        const c = parseInt(code);
        if (c === 113)
            return isNight ? "moon" : "sun";
        if (c === 116)
            return isNight ? "cloud" : "cloud-sun";
        if (c === 119 || c === 122)
            return "cloud";
        if ([143, 248, 260].indexOf(c) >= 0)
            return "fog";
        if ([200, 386, 389, 392, 395].indexOf(c) >= 0)
            return "storm";
        if ([179, 182, 227, 230, 317, 320, 323, 326, 329, 332, 335, 338, 350, 362, 365, 368, 371, 374, 377].indexOf(c) >= 0)
            return "snow";
        return "rain";
    }

    // de komende uren in stappen van 3 uur: [{ label, icon, temp }]
    readonly property var hours: {
        if (!data || !data.weather)
            return [];
        const now = Date.now(), out = [];
        data.weather.forEach(d => d.hourly.forEach(h => {
                const t = new Date(d.date + "T00:00:00");
                t.setHours(parseInt(h.time) / 100);
                if (t.getTime() > now - 90 * 60000)
                    out.push({
                        label: out.length === 0 ? "Now" : Qt.formatTime(t, "HH"),
                        icon: iconFor(h.weatherCode, t.getHours() < 6 || t.getHours() >= 21),
                        temp: parseInt(h.tempC) + "°"
                    });
            }));
        return out.slice(0, 6);
    }

    // de dagen: [{ label, icon, min, max, rain }]
    readonly property var days: !data || !data.weather ? [] : data.weather.map((d, i) => ({
                label: i === 0 ? "Today" : Qt.formatDate(new Date(d.date + "T12:00:00"), "ddd"),
                icon: iconFor(d.hourly[4].weatherCode, false),
                min: parseInt(d.mintempC),
                max: parseInt(d.maxtempC),
                rain: Math.max.apply(null, d.hourly.map(h => parseInt(h.chanceofrain) || 0))
            }))

    function refresh() {
        fetch.running = true;
    }

    Process {
        id: fetch
        command: ["curl", "-sf", "--max-time", "15", "https://wttr.in/" + encodeURIComponent(Config.weatherLocation) + "?format=j1"]
        stdout: StdioCollector {
            onStreamFinished: {
                try {
                    w.data = JSON.parse(text);
                    w.failed = false;
                    w.updated = new Date();
                } catch (e) {
                    w.failed = true;
                }
            }
        }
        onExited: code => {
            if (code !== 0)
                w.failed = true;
        }
    }

    Timer {
        interval: 30 * 60000
        running: true
        repeat: true
        triggeredOnStart: true
        onTriggered: w.refresh()
    }

    Connections {
        target: Config
        function onWeatherLocationChanged() {
            w.refresh();
        }
    }
}
