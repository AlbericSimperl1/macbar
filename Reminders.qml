// Reminders.qml - reminders per dag, bewaard in ~/.local/state/quickshell/reminders.json.
// Meldingen gaan via notify-send (dus via onze eigen notificatieserver); een reminder verdwijnt
// als hij afgevinkt wordt of als zijn dag voorbij is.
pragma Singleton
import QtQuick
import Quickshell
import Quickshell.Io

Singleton {
    id: root

    // { id, date: "yyyy-MM-dd", time: "HH:mm" of "", part: "ochtend"/"middag"/"avond" of "" (hele dag), title, notify: [key], fired: [ms] }, op volgorde
    property var items: []
    property date now: new Date()
    property string focusDate: ""   // "open" vanuit een melding: de kalender springt naar die dag
    property bool _loaded: false

    // dagdelen melden zich op deze tijd
    readonly property var parts: ({
            ochtend: "09:00",
            middag: "13:00",
            avond: "19:00"
        })
    readonly property var notifyOptions: [
        {
            key: "at",
            label: "op het moment"
        },
        {
            key: "1h",
            label: "1 uur ervoor"
        },
        {
            key: "1d",
            label: "dag ervoor"
        },
        {
            key: "1w",
            label: "week ervoor"
        },
        {
            key: "daily",
            label: "elke dag tot dan"
        }
    ]

    readonly property string _dir: Quickshell.env("HOME") + "/.local/state/quickshell"
    readonly property var _loc: Qt.locale(Config.dateLocale)

    function key(d) {
        return Qt.formatDate(d, "yyyy-MM-dd");
    }
    function parse(k) {
        const p = k.split("-");
        return new Date(+p[0], +p[1] - 1, +p[2]);
    }
    function daysUntil(k) {
        return Math.round((parse(k) - parse(key(now))) / 86400000);
    }

    // hele-dag reminders melden zich om 09:00
    function _clock(r) {
        return r.time || parts[r.part] || "09:00";
    }
    function _due(r) {
        const d = parse(r.date);
        const t = _clock(r).split(":");
        d.setHours(+t[0], +t[1], 0, 0);
        return d;
    }
    function _before(due, days, hours) {
        const d = new Date(due);
        d.setDate(d.getDate() - days);
        d.setHours(d.getHours() - hours);
        return d.getTime();
    }
    // alle meldmomenten; "elke dag" gaat tot 60 dagen terug, wat al voorbij was bij het aanmaken staat in fired
    function _triggers(r) {
        const due = _due(r);
        const out = [];
        r.notify.forEach(n => {
            if (n === "at")
                out.push(due.getTime());
            else if (n === "1h")
                out.push(_before(due, 0, 1));
            else if (n === "1d")
                out.push(_before(due, 1, 0));
            else if (n === "1w")
                out.push(_before(due, 7, 0));
            else if (n === "daily")
                for (let i = 1; i <= 60; i++)
                    out.push(_before(due, i, 0));
        });
        return out;
    }

    function scheduleLabel(r) {
        const labels = notifyOptions.filter(o => r.notify.indexOf(o.key) >= 0).map(o => o.label);
        return labels.length ? labels.join(" · ") : "geen melding";
    }
    function whenLabel(r) {
        const d = parse(r.date);
        const day = _loc.dayName(d.getDay(), Locale.ShortFormat).replace(/\./g, "").toLowerCase();
        const mon = _loc.monthName(d.getMonth(), Locale.ShortFormat).replace(/\./g, "").toLowerCase();
        return day + " " + d.getDate() + " " + mon + (r.time || r.part ? " · " + (r.time || r.part) : "");
    }

    function add(date, time, title, notify, part) {
        const r = {
            id: Date.now(),
            date: date,
            time: time,
            part: part || "",
            title: title,
            notify: notify,
            fired: []
        };
        const t = Date.now();
        r.fired = _triggers(r).filter(x => x <= t);
        items = items.concat([r]).sort((a, b) => (a.date + (a.time || a.part ? _clock(a) : "00:00")).localeCompare(b.date + (b.time || b.part ? _clock(b) : "00:00")));
        _save();
    }

    function complete(id) {
        items = items.filter(r => r.id !== id);
        _save();
    }

    function tick() {
        now = new Date();
        const today = key(now);
        const t = now.getTime();
        let changed = false;
        const keep = [];
        items.forEach(r => {
            if (r.date < today) {
                changed = true;
                return;
            }
            const due = _triggers(r).filter(x => x <= t && r.fired.indexOf(x) < 0);
            if (due.length > 0) {
                // gemiste momenten (pc stond uit) worden samen één melding
                _notify(r);
                r = Object.assign({}, r, {
                    fired: r.fired.concat(due)
                });
                changed = true;
            }
            keep.push(r);
        });
        if (changed) {
            items = keep;
            _save();
        }
    }

    function _notify(r) {
        const body = whenLabel(r) + (r.date === key(now) && !r.time && !r.part ? " · vandaag" : "");
        notifier.createObject(root, {
            rid: r.id,
            date: r.date,
            command: ["notify-send", "-a", "reminder", "-u", "critical", "-A", "open=open", "-A", "done=klaar", r.title, body]
        }).running = true;
    }

    function _save() {
        if (_loaded)
            store.setText(JSON.stringify(items, null, 2));
    }

    // notify-send -A wacht tot er een actie gekozen is en print die
    Component {
        id: notifier
        Process {
            id: proc
            property real rid
            property string date
            stdout: SplitParser {
                onRead: line => {
                    const a = line.trim();
                    if (a === "done") {
                        root.complete(proc.rid);
                    } else if (a === "open") {
                        root.focusDate = proc.date;
                        BarState.show("calendar");
                    }
                }
            }
            onExited: destroy()
        }
    }

    FileView {
        id: store
        path: root._dir + "/reminders.json"
        printErrors: false
        onLoaded: {
            try {
                const d = JSON.parse(store.text());
                if (Array.isArray(d))
                    root.items = d;
            } catch (e) {
                // corrupt bestand: niet overschrijven
                return;
            }
            root._loaded = true;
            root.tick();
        }
        onLoadFailed: root._loaded = true   // bestaat nog niet
    }

    Timer {
        interval: 30000
        running: root._loaded
        repeat: true
        onTriggered: root.tick()
    }

    Component.onCompleted: Quickshell.execDetached(["mkdir", "-p", root._dir])
}
