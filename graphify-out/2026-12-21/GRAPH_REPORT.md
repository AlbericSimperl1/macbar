# Graph Report - macmac  (2026-12-21)

## Corpus Check
- 85 files · ~43,051 words
- Verdict: corpus is large enough that graph structure adds value.

## Summary
- 399 nodes · 771 edges · 14 communities (9 shown, 5 thin omitted)
- Extraction: 100% EXTRACTED · 0% INFERRED · 0% AMBIGUOUS
- Token cost: 0 input · 0 output

## Community Hubs (Navigation)
- Tui Building Blocks and Settings
- Bar State, Config and Widgets
- Notifications and OSD
- Timers, Alarms and Pomodoro
- Wifi Data Model
- Calendar and Reminders
- Control Center Tiles
- Bluetooth Panel
- Shell Window and Zones
- JavaScript Model Tests
- Weather Service

## God Nodes (most connected - your core abstractions)
1. `isCursor()` - 13 edges
2. `widgetScale()` - 11 edges
3. `fontPx()` - 11 edges
4. `toggle()` - 9 edges
5. `connectionStats()` - 5 edges
6. `open()` - 5 edges
7. `close()` - 5 edges
8. `iconPx()` - 5 edges
9. `setBrightness()` - 5 edges
10. `wrapValue()` - 4 edges

## Surprising Connections (you probably didn't know these)
- None detected - all connections are within the same source files.

## Import Cycles
- None detected.

## Communities (14 total, 5 thin omitted)

### Community 0 - "Tui Building Blocks and Settings"
Cohesion: 0.05
Nodes (8): actionsIn(), enter(), isCursor(), jump(), reset(), sideways(), step(), stopsIn()

### Community 1 - "Bar State, Config and Widgets"
Cohesion: 0.07
Nodes (24): toggle(), addSpacer(), fontPx(), hoverTint(), iconPx(), isEnabled(), isSpacer(), moveInZone() (+16 more)

### Community 2 - "Notifications and OSD"
Cohesion: 0.06
Nodes (6): clearAll(), invoke(), invokeDefault(), osd(), remove(), toggleExpand()

### Community 3 - "Timers, Alarms and Pomodoro"
Cohesion: 0.09
Nodes (17): alarmDue(), dayKey(), addAlarm(), addTimer(), fmt(), parse(), pomoLength(), pomoReset() (+9 more)

### Community 4 - "Wifi Data Model"
Cohesion: 0.10
Nodes (18): bandLabel(), bandSectionTitle(), bandTooltip(), connectionIcon(), connectionStats(), decodeIwSsid(), formatBits(), formatBytes() (+10 more)

### Community 5 - "Calendar and Reminders"
Cohesion: 0.10
Nodes (8): show(), add(), complete(), daysUntil(), key(), parse(), scheduleLabel(), whenLabel()

### Community 6 - "Control Center Tiles"
Cohesion: 0.13
Nodes (6): open(), has(), dismissToast(), toggleDnd(), setBrightness(), usedTotal()

### Community 9 - "Shell Window and Zones"
Cohesion: 0.10
Nodes (5): close(), panelHeightFor(), panelWidthFor(), widgetsForZone(), componentFor()

### Community 11 - "JavaScript Model Tests"
Cohesion: 0.14
Nodes (11): a, assert, M, mon730, sat730, assert, e, empty (+3 more)

## Knowledge Gaps
- **5 thin communities (<3 nodes) omitted from report** — run `graphify query` to explore isolated nodes.

## Suggested Questions
_Questions this graph is uniquely positioned to answer:_

- **Why does `isCursor()` connect `Tui Building Blocks and Settings` to `Timers, Alarms and Pomodoro`, `Calendar and Reminders`?**
  _High betweenness centrality (0.007) - this node is a cross-community bridge._
- **Should `Tui Building Blocks and Settings` be split into smaller, more focused modules?**
  _Cohesion score 0.0525879917184265 - nodes in this community are weakly interconnected._
- **Why does `widgetScale()` connect `Bar State, Config and Widgets` to `Shell Window and Zones`?**
  _High betweenness centrality (0.003) - this node is a cross-community bridge._
- **Should `Bar State, Config and Widgets` be split into smaller, more focused modules?**
  _Cohesion score 0.06777493606138107 - nodes in this community are weakly interconnected._
- **Why does `close()` connect `Shell Window and Zones` to `Tui Building Blocks and Settings`, `Bar State, Config and Widgets`, `Control Center Tiles`?**
  _High betweenness centrality (0.002) - this node is a cross-community bridge._
- **Should `Notifications and OSD` be split into smaller, more focused modules?**
  _Cohesion score 0.06116642958748222 - nodes in this community are weakly interconnected._
- **Should `Timers, Alarms and Pomodoro` be split into smaller, more focused modules?**
  _Cohesion score 0.09475806451612903 - nodes in this community are weakly interconnected._