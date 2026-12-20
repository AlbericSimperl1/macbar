// node ClockModel.test.js - checks the pure helpers in ClockModel.js
const assert = require("assert");
const M = new Function(require("fs").readFileSync(__dirname + "/ClockModel.js", "utf8") +
  "; return { parseDuration, formatDuration, alarmDue, pomoNext, dayKey };")();

assert.strictEqual(M.parseDuration("25"), 25 * 60000);
assert.strictEqual(M.parseDuration("1:30"), 90000);
assert.strictEqual(M.parseDuration("1:02:03"), 3723000);
assert.strictEqual(M.parseDuration("1h30m"), 5400000);
assert.strictEqual(M.parseDuration("45m 10s"), 2710000);
assert.strictEqual(M.parseDuration("90s"), 90000);
assert.strictEqual(M.parseDuration("1:75"), 0);
assert.strictEqual(M.parseDuration("abc"), 0);
assert.strictEqual(M.parseDuration("5x"), 0);
assert.strictEqual(M.parseDuration(""), 0);

assert.strictEqual(M.formatDuration(25 * 60000), "25:00");
assert.strictEqual(M.formatDuration(3723000), "1:02:03");
assert.strictEqual(M.formatDuration(400), "0:01");
assert.strictEqual(M.formatDuration(-5), "0:00");

const mon730 = new Date(2026, 11, 21, 7, 30);   // monday
const sat730 = new Date(2026, 11, 19, 7, 30);
const a = { on: true, time: "07:30", repeat: "weekdays", last: "" };
assert.strictEqual(M.alarmDue(a, mon730), true);
assert.strictEqual(M.alarmDue(a, sat730), false);
assert.strictEqual(M.alarmDue(Object.assign({}, a, { repeat: "weekends" }), sat730), true);
assert.strictEqual(M.alarmDue(Object.assign({}, a, { last: "2026-12-21" }), mon730), false);
assert.strictEqual(M.alarmDue(Object.assign({}, a, { on: false }), mon730), false);
assert.strictEqual(M.alarmDue(a, new Date(2026, 11, 21, 7, 31)), false);

assert.deepStrictEqual(M.pomoNext("focus", 1, 4), { phase: "short", round: 1 });
assert.deepStrictEqual(M.pomoNext("short", 1, 4), { phase: "focus", round: 2 });
assert.deepStrictEqual(M.pomoNext("focus", 4, 4), { phase: "long", round: 4 });
assert.deepStrictEqual(M.pomoNext("long", 4, 4), { phase: "focus", round: 1 });

console.log("ok");
