// ClockModel.js - pure helpers for the timer panel (Timers.qml / TimerPanel.qml). Tested by node ClockModel.test.js

// "25" = 25 min, "1:30" = 1 min 30 s, "1:02:03" = h:mm:ss, "1h30m", "90s", "45m 10s"; 0 when unreadable
function parseDuration(text) {
  var s = String(text || "").trim().toLowerCase();
  if (s === "") return 0;
  if (/^\d+(\.\d+)?$/.test(s)) return Math.round(parseFloat(s) * 60000);
  if (/^\d+(:\d{1,2}){1,2}$/.test(s)) {
    var p = s.split(":").map(Number);
    if (p.slice(1).some(function (v) { return v > 59; })) return 0;
    return (p.length === 3 ? p[0] * 3600 + p[1] * 60 + p[2] : p[0] * 60 + p[1]) * 1000;
  }
  var re = /(\d+)\s*(h|m|s)/g, m, total = 0, rest = s;
  while ((m = re.exec(s)) !== null) {
    total += Number(m[1]) * (m[2] === "h" ? 3600 : m[2] === "m" ? 60 : 1);
    rest = rest.replace(m[0], "");
  }
  return rest.trim() === "" ? total * 1000 : 0;
}

// 25:00, 1:02:03; rounds up so a timer never shows 0:00 while it still runs
function formatDuration(ms) {
  var t = Math.max(0, Math.ceil(ms / 1000));
  var h = Math.floor(t / 3600), m = Math.floor((t % 3600) / 60), sec = t % 60;
  var pad = function (v) { return (v < 10 ? "0" : "") + v; };
  return h > 0 ? h + ":" + pad(m) + ":" + pad(sec) : m + ":" + pad(sec);
}

function dayKey(d) {
  var pad = function (v) { return (v < 10 ? "0" : "") + v; };
  return d.getFullYear() + "-" + pad(d.getMonth() + 1) + "-" + pad(d.getDate());
}

// does the alarm go off at `now` (a Date)? on, same HH:mm, a day its repeat allows, not yet fired today
function alarmDue(alarm, now) {
  if (!alarm.on) return false;
  var hm = alarm.time.split(":").map(Number);
  if (now.getHours() !== hm[0] || now.getMinutes() !== hm[1]) return false;
  if (alarm.last === dayKey(now)) return false;
  var wd = now.getDay(), weekend = wd === 0 || wd === 6;
  if (alarm.repeat === "weekdays") return !weekend;
  if (alarm.repeat === "weekends") return weekend;
  return true;   // once, daily
}

// the next phase after `phase` finished: a long break after every `rounds` focus sessions
function pomoNext(phase, round, rounds) {
  if (phase === "focus")
    return { phase: round % rounds === 0 ? "long" : "short", round: round };
  return { phase: "focus", round: phase === "long" ? 1 : round + 1 };
}
