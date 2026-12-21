# Graph Report - macmac  (2026-12-21)

## Corpus Check
- 6 files · ~2,825 words
- Verdict: corpus is large enough that graph structure adds value.
- Unclassified: 86 file(s) not represented in the graph (top: .qml 81, .conf 1, (none) 1)
- WARNING: 86 of 92 files seen (93%) have no supported extractor and are missing from this graph entirely. It may look complete while representing only part of the codebase.

## Summary
- 401 nodes · 772 edges · 20 communities (8 shown, 12 thin omitted)
- Extraction: 100% EXTRACTED · 0% INFERRED · 0% AMBIGUOUS
- Token cost: 0 input · 0 output

## Graph Freshness
- Built from commit: `6fbc1d4d`
- Run `git rev-parse HEAD` and compare to check if the graph is stale.
- Run `graphify update .` after code changes (no API cost).

## Community Hubs (Navigation)
- Bar State, Config and Widgets
- Notifications and OSD
- Timers, Alarms and Pomodoro
- Wifi Data Model
- Calendar and Reminders
- BarState.qml
- Bluetooth Panel
- TuiLine.qml
- JavaScript Model Tests
- isCursor
- Tui.qml
- SysStats.qml
- CLAUDE.md

## God Nodes (most connected - your core abstractions)
1. `isCursor()` - 13 edges
2. `fontPx()` - 11 edges
3. `widgetScale()` - 11 edges
4. `toggle()` - 9 edges
5. `connectionStats()` - 5 edges
6. `iconPx()` - 5 edges
7. `open()` - 5 edges
8. `setBrightness()` - 5 edges
9. `close()` - 5 edges
10. `isSpacer()` - 4 edges

## Surprising Connections (you probably didn't know these)
- None detected - all connections are within the same source files.

## Import Cycles
- None detected.

## Communities (20 total, 12 thin omitted)

### Community 1 - "Bar State, Config and Widgets"
Cohesion: 0.06
Nodes (26): toggle(), addSpacer(), fontPx(), hoverTint(), iconPx(), isEnabled(), isSpacer(), moveInZone() (+18 more)

### Community 2 - "Notifications and OSD"
Cohesion: 0.06
Nodes (7): clearAll(), invoke(), invokeDefault(), osd(), remove(), toggleDnd(), toggleExpand()

### Community 3 - "Timers, Alarms and Pomodoro"
Cohesion: 0.09
Nodes (17): alarmDue(), dayKey(), addAlarm(), addTimer(), fmt(), parse(), pomoLength(), pomoReset() (+9 more)

### Community 4 - "Wifi Data Model"
Cohesion: 0.10
Nodes (18): bandLabel(), bandSectionTitle(), bandTooltip(), connectionIcon(), connectionStats(), decodeIwSsid(), formatBits(), formatBytes() (+10 more)

### Community 5 - "Calendar and Reminders"
Cohesion: 0.12
Nodes (8): show(), add(), complete(), daysUntil(), key(), parse(), scheduleLabel(), whenLabel()

### Community 6 - "BarState.qml"
Cohesion: 0.08
Nodes (7): close(), open(), panelHeightFor(), panelWidthFor(), has(), dismissToast(), refresh()

### Community 11 - "JavaScript Model Tests"
Cohesion: 0.14
Nodes (11): a, assert, M, mon730, sat730, assert, e, empty (+3 more)

### Community 14 - "Tui.qml"
Cohesion: 0.33
Nodes (6): enter(), jump(), reset(), sideways(), step(), stopsIn()

## Knowledge Gaps
- **12 thin communities (<3 nodes) omitted from report** — run `graphify query` to explore isolated nodes.

## Suggested Questions
_Questions this graph is uniquely positioned to answer:_

- **Why does `isCursor()` connect `isCursor` to `VolumePanel.qml`, `Timers, Alarms and Pomodoro`, `Calendar and Reminders`, `BarState.qml`, `Tui.qml`, `SSlider.qml`, `TuiMeter.qml`, `TuiTabs.qml`?**
  _High betweenness centrality (0.007) - this node is a cross-community bridge._
- **Should `Bar State, Config and Widgets` be split into smaller, more focused modules?**
  _Cohesion score 0.058596491228070174 - nodes in this community are weakly interconnected._
- **Why does `close()` connect `BarState.qml` to `Bar State, Config and Widgets`, `Tui.qml`?**
  _High betweenness centrality (0.002) - this node is a cross-community bridge._
- **Should `Notifications and OSD` be split into smaller, more focused modules?**
  _Cohesion score 0.06072874493927125 - nodes in this community are weakly interconnected._
- **Should `Timers, Alarms and Pomodoro` be split into smaller, more focused modules?**
  _Cohesion score 0.09475806451612903 - nodes in this community are weakly interconnected._
- **Should `Wifi Data Model` be split into smaller, more focused modules?**
  _Cohesion score 0.10317460317460317 - nodes in this community are weakly interconnected._
- **Should `Calendar and Reminders` be split into smaller, more focused modules?**
  _Cohesion score 0.12121212121212122 - nodes in this community are weakly interconnected._