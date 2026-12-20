// Timers.qml - timers, wekkers en pomodoro voor het timerpanel (klik op de klok). Bewaard in ~/.local/state/quickshell/timers.json,
// dus ze lopen door als het panel dicht is of de shell herstart. Afgelopen: melding via notify-send (eigen notificatieserver) + geluid.
pragma Singleton
import QtQuick
import Quickshell
import Quickshell.Io
import "ClockModel.js" as CM

Singleton {
    id: root

    property real now: Date.now()
    // { id, title, total (ms), end (ms, 0 = gepauzeerd), left (ms over als gepauzeerd) }
    property var timers: []
    // { id, time: "HH:mm", title, repeat: once | daily | weekdays | weekends, on, last: "yyyy-MM-dd" (laatst afgegaan) }
    property var alarms: []
    // instellingen (minuten) en stand: phase focus | short | long, round, end (0 = staat stil), left (ms over als gepauzeerd, 0 = vol)
    property var pomo: ({
            focus: 25,
            short: 5,
            long: 15,
            rounds: 4,
            auto: true,
            title: "",
            phase: "focus",
            round: 1,
            end: 0,
            left: 0
        })
    property bool _loaded: false

    readonly property var repeats: [
        {
            key: "once",
            label: "once"
        },
        {
            key: "daily",
            label: "daily"
        },
        {
            key: "weekdays",
            label: "weekdays"
        },
        {
            key: "weekends",
            label: "weekends"
        }
    ]
    readonly property var phaseNames: ({
            focus: "Focus",
            short: "Short break",
            long: "Long break"
        })

    function remaining(t) {
        return t.end ? Math.max(0, t.end - now) : t.left;
    }
    function fmt(ms) {
        return CM.formatDuration(ms);
    }
    function parse(text) {
        return CM.parseDuration(text);
    }

    // ── timers ──
    function addTimer(title, ms) {
        if (ms <= 0)
            return;
        timers = timers.concat([{
                id: Date.now(),
                title: title,
                total: ms,
                end: Date.now() + ms,
                left: 0
            }]);
        _save();
    }
    function _mapTimer(id, f) {
        timers = timers.map(t => t.id === id ? f(Object.assign({}, t)) : t);
        _save();
    }
    function toggleTimer(id) {
        _mapTimer(id, t => {
            if (t.end) {
                t.left = Math.max(0, t.end - Date.now());
                t.end = 0;
            } else {
                t.end = Date.now() + t.left;
                t.left = 0;
            }
            return t;
        });
    }
    function removeTimer(id) {
        timers = timers.filter(t => t.id !== id);
        _save();
    }

    // ── wekkers ──
    function addAlarm(time, title, repeat) {
        alarms = alarms.concat([{
                id: Date.now(),
                time: time,
                title: title,
                repeat: repeat,
                on: true,
                last: ""
            }]).sort((a, b) => a.time.localeCompare(b.time));
        _save();
    }
    function toggleAlarm(id) {
        // aanzetten op de minuut zelf mag nog vandaag afgaan
        alarms = alarms.map(a => a.id === id ? Object.assign({}, a, {
                on: !a.on,
                last: ""
            }) : a);
        _save();
    }
    function removeAlarm(id) {
        alarms = alarms.filter(a => a.id !== id);
        _save();
    }
    function repeatLabel(a) {
        return (repeats.find(r => r.key === a.repeat) || repeats[0]).label;
    }

    // ── pomodoro ──
    function pomoLength(phase) {
        return (phase === "focus" ? pomo.focus : phase === "short" ? pomo.short : pomo.long) * 60000;
    }
    readonly property bool pomoRunning: pomo.end > 0
    readonly property real pomoLeft: pomo.end ? Math.max(0, pomo.end - now) : (pomo.left || pomoLength(pomo.phase))
    function _setPomo(changes) {
        pomo = Object.assign({}, pomo, changes);
        _save();
    }
    function setPomo(key, value) {
        _setPomo({
            [key]: value
        });
    }
    function pomoStartPause() {
        if (pomoRunning)
            _setPomo({
                left: Math.max(1, pomo.end - Date.now()),
                end: 0
            });
        else
            _setPomo({
                end: Date.now() + (pomo.left || pomoLength(pomo.phase)),
                left: 0
            });
    }
    function pomoSkip() {
        _pomoAdvance(pomoRunning);
    }
    function pomoReset() {
        _setPomo({
            phase: "focus",
            round: 1,
            end: 0,
            left: 0
        });
    }
    function _pomoAdvance(run) {
        const n = CM.pomoNext(pomo.phase, pomo.round, pomo.rounds);
        _setPomo({
            phase: n.phase,
            round: n.round,
            end: run ? Date.now() + pomoLength(n.phase) : 0,
            left: 0
        });
    }

    // ── elke seconde ──
    function tick() {
        now = Date.now();
        const done = timers.filter(t => t.end && t.end <= now);
        if (done.length > 0) {
            timers = timers.filter(t => done.indexOf(t) < 0);
            done.forEach(t => _notify(t.title || "Timer", "Timer · " + fmt(t.total) + " done", [["again", "Restart"]], a => {
                    if (a === "again")
                        root.addTimer(t.title, t.total);
                }));
            _save();
        }
        const d = new Date(now);
        const ring = alarms.filter(a => CM.alarmDue(a, d));
        if (ring.length > 0) {
            const today = CM.dayKey(d);
            alarms = alarms.map(a => ring.indexOf(a) < 0 ? a : Object.assign({}, a, {
                    last: today,
                    on: a.repeat !== "once"
                }));
            ring.forEach(a => _notify(a.title || "Alarm", "Alarm · " + a.time, [["snooze", "Snooze 9 min"]], act => {
                    if (act === "snooze")
                        root.addTimer((a.title || "Alarm") + " (snoozed)", 9 * 60000);
                }));
            _save();
        }
        if (pomo.end && pomo.end <= now) {
            const was = pomo.phase;
            const next = CM.pomoNext(pomo.phase, pomo.round, pomo.rounds).phase;
            _pomoAdvance(pomo.auto);
            _notify(was === "focus" ? (pomo.title || "Focus") + " done" : phaseNames[was] + " over", (pomo.auto ? "Now: " : "Next: ") + phaseNames[next] + " · " + fmt(pomoLength(next)), pomo.auto ? [] : [["start", "Start"]], act => {
                    if (act === "start" && !root.pomoRunning)
                        root.pomoStartPause();
                });
        }
    }

    // ── melding + geluid; notify-send -A wacht op de gekozen actie en print die ──
    function _notify(title, body, actions, handler) {
        Quickshell.execDetached(["pw-play", "/usr/share/sounds/freedesktop/stereo/alarm-clock-elapsed.oga"]);
        const cmd = ["notify-send", "-a", "Clock", "-u", "critical"];
        actions.forEach(a => cmd.push("-A", a[0] + "=" + a[1]));
        notifier.createObject(root, {
            handler: handler,
            command: cmd.concat([title, body])
        }).running = true;
    }
    Component {
        id: notifier
        Process {
            id: proc
            property var handler
            stdout: SplitParser {
                onRead: line => proc.handler(line.trim())
            }
            onExited: destroy()
        }
    }

    // ── opslag ──
    readonly property string _dir: Quickshell.env("HOME") + "/.local/state/quickshell"
    function _save() {
        if (_loaded)
            store.setText(JSON.stringify({
                timers: timers,
                alarms: alarms,
                pomo: pomo
            }, null, 2));
    }
    FileView {
        id: store
        path: root._dir + "/timers.json"
        printErrors: false
        onLoaded: {
            try {
                const d = JSON.parse(store.text());
                if (Array.isArray(d.timers))
                    root.timers = d.timers;
                if (Array.isArray(d.alarms))
                    root.alarms = d.alarms;
                if (d.pomo)
                    root.pomo = Object.assign({}, root.pomo, d.pomo);
            } catch (e) {
                return;   // corrupt bestand: niet overschrijven
            }
            root._loaded = true;
            root.tick();
        }
        onLoadFailed: root._loaded = true   // bestaat nog niet
    }
    Timer {
        interval: 1000
        running: root._loaded
        repeat: true
        onTriggered: root.tick()
    }
    Component.onCompleted: Quickshell.execDetached(["mkdir", "-p", root._dir])
}
