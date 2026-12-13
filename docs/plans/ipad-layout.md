# Use the larger iPad screen

**Status: done** (2026-12-12). Phases 1–7 are committed. Items under "Open /
deferred" remain ideas for later.

## Goal

On iPad, ZoneScope is the iPhone layout scaled up. Each Day or Week card fills the
screen, so the zone bars stretch to more than 1,000 pt and the hourly or 7-day chart
takes up half the display. Trends always shows 12 bars, each very wide. The space is
used, but it adds nothing.

This plan makes the iPad layout show more at once, in the way other iPad apps do:

- **Overview** (iPad): the week and a selected day of that week on one screen. Tap a
  day in the week's chart to see that day. Paging either card keeps the two in step.
- **Mode picker in the navigation bar** (iPad), as in Calendar's Day/Week/Month/Year
  control, which frees a row of vertical space.
- **Trends** shows more bars as the width grows. Selecting a bar shows that period's
  zone breakdown: in an inspector panel on iPad, and in a chart annotation on iPhone.
- **Tap a day on iPhone too**: tapping a bar in the week card's chart opens that day in
  Day mode, so both devices share the same week → day drill-down.

The iPhone layout doesn't change otherwise.

## Decisions

Settled with the user (2026-12-11):

1. **Linked Overview on iPad**, not two independent carousels or several cards per
   page. On iPad, the Day and Week modes merge into one **Overview** mode, so the
   picker reads **Overview · Trends**.
2. **The segmented picker moves into the navigation bar** (`.principal`) on iPad. The
   iPhone keeps it under the title. No `TabView`.
   - **No phase may remove existing functionality**, even temporarily (2026-12-12).
     The iPad picker keeps Day · Week · Trends until the Overview exists. It changes
     to Overview · Trends in the same phase that builds the Overview (phase 4).
3. **Trends gets a width-scaled window plus selection**: an inspector on iPad, an
   annotation on iPhone.
4. **Tap-a-day applies on iPhone too.**
5. Not in scope: keyboard shortcuts and menu bar commands, pointer hover effects,
   multiple windows (see Open / deferred).

Defaults chosen while writing the plan. Change any of them before building:

6. **The layout depends on both size classes.** The regular layout applies only when
   `horizontalSizeClass == .regular && verticalSizeClass == .regular`. In practice
   that means an iPad window of at least about half the screen. An iPhone Pro Max in
   landscape is regular × compact, so it keeps the iPhone layout: a two-card dashboard
   would not fit in 440 pt of height. Narrow iPad windows (Split View, Slide Over, small
   iPadOS 26 windows) get the iPhone layout automatically.
   - Size classes choose the **structure** (Overview or carousels, inspector or
     annotation, where the picker goes). The measured width (`onGeometryChange`)
     chooses the **density** (bar count, label stride). `AdaptiveSplitView` already
     works this way.
7. **Switching layouts keeps your place.** One `selectedDay` survives a window resize.
   Going from regular to compact turns Overview into Week mode, and Day mode still opens
   on the selected day. Going from compact to regular turns Day or Week into Overview.
   `DisplayMode` keeps its three cases, and in the regular layout `.day` renders as
   `.week`. A resize never resets the mode.
8. **Paging the week keeps the weekday.** Paging Wednesday's week back one selects that
   week's Wednesday. In the current week, the choice is clamped to today, so a future
   day is never selected. Paging the day card past Monday or Sunday moves the week card
   with it.
9. **The selected day is today when Overview first opens.**
10. **The daily series covers the whole ~52-week window** (`historyDays` from 90 days to
    match `historyWeeks`), so every week's days have hourly data and can be selected.
    There is no extra HealthKit cost: it is more buckets from the same cache. It is a
    visible change on iPhone: the Day carousel and daily Trends now scroll back a year
    instead of 90 days.
11. **The Day carousel's leading trim aligns to a week start.** It starts on the Monday
    of the first week with data, not on the first day with data, so every day in the
    first week's chart has a matching day card. This adds at most six leading "Rest
    Day" cards.
12. **The selected day is marked in the week chart** with a faint full-height band
    behind its bar, so the zone colors stay as they are. This applies in Overview only.
    On iPhone, a tap navigates away, so there is nothing to mark.
13. **On iPad, the Trends Daily · Weekly control moves into the toolbar**, beside the
    Zones menu, so it sits near the mode picker rather than at the far bottom of a
    1,366 pt screen. On iPhone it stays in the bottom inset.
14. **Overview cards get previous/next chevron buttons** in their headers. Swiping
    still works. The buttons serve pointer users, and VoiceOver users who can't easily
    make a paging swipe.

## Approach

### Layout detection

- New `ZoneLayout` enum (`.compact`, `.regular`) with a pure
  `init(horizontal:vertical:)` mapping from the two `UserInterfaceSizeClass?` values
  (decision 6). `ContentView` reads both size classes from the environment and builds
  one `ZoneLayout`. Child views receive it as a value and don't read size classes
  themselves, so previews can force either layout.
- In phase 4, `DisplayMode` gains `static func cases(for: ZoneLayout)`
  (`[.day, .week, .history]` or `[.week, .history]`), `func title(in: ZoneLayout)`
  (`.week` reads "Overview" in the regular layout), and
  `func resolved(for: ZoneLayout)` (`.day` → `.week` in the regular layout), all pure.
  The picker's selection binding passes through `resolved` so the stored mode never
  changes on a resize (decision 7).

### Shared day selection

- New `DaySelection` value type (`DaySelection.swift`), owned by `ContentView` as
  `@State`. It stores `day: Date` (a day start) and the valid range (from the Monday of
  the first week with data through today). It provides:
  - `weekStart`: derived, using `Calendar.zoneScope`.
  - `select(_ day:)`: clamps to the range.
  - `moveWeek(by:)`: keeps the weekday, clamped to the range (decision 8).
  - `moveDay(by:)`.

  It is pure value logic, so it is fully unit-testable.
- `ZonePeriodCarousel` gains an optional `position: Binding<Date?>` that drives
  `.scrollPosition(id:)`. Existing call sites pass nothing and behave exactly as now. In
  Overview, two bindings, one per carousel, are derived from the single `DaySelection`
  (week binding: get `weekStart`, set → `moveWeek`; day binding: get `day`, set →
  `select`). That way, swiping either card updates the other.
- The leading trim in `ZonePeriodCarousel.cards` gains an `alignedTo` option: the
  daily carousel trims to the start of the week containing the first day with data
  (decision 11). Move the trim into a static function so it can be tested.

### Week chart tap → day

- `ZoneBarChart` gains an optional `onSelect: ((Date) -> Void)?` and an optional
  `highlighted: Date?`. Taps use `chartGesture` with a `SpatialTapGesture`, read
  through `ChartProxy.value(atX:)` and snapped to the bar's start date. This needs the
  tap location, which is the exception `AGENTS.md` allows. It is a tap, not drag
  selection (`chartXSelection`), so it can't fight the carousel's horizontal page
  swipe. With no `onSelect`, the chart behaves as now. The day card's hourly chart
  passes nothing.
- Accessibility: when `onSelect` is set, the chart adds one
  `.accessibilityActions` entry per day ("Show Monday, Mar 9", …), so VoiceOver users
  can drill down without tapping a location.
- The `highlighted` band is a `RectangleMark` spanning the day's x-range at low-opacity
  `.secondary`, drawn behind the average and data layers (decision 12).

### iPhone wiring

The Week carousel's chart sets `onSelect` to: `daySelection.select(date)`, then
`selectedMode = .day`. The Day carousel takes its `position` from `daySelection`, so it
opens on the tapped day. Day mode also sets `daySelection` as you swipe, so switching
modes keeps your place.

### Overview (iPad)

- New `OverviewView.swift`. It contains two `ZonePeriodCarousel`s, Week and Day, bound
  to `DaySelection` as above and laid out with the existing `AdaptiveSplitView`: side
  by side when the window is wider than tall, stacked when it is taller. Each card keeps
  its own `AdaptiveSplitView` for summary + chart. In landscape each card is taller
  than wide, so the zone rows sit above the chart. In portrait each card is wider than
  tall, so they sit side by side. Both read well and need no new layout code.
- The Week card's chart passes `onSelect: { daySelection.select($0) }` and
  `highlighted: daySelection.day`.
- `ZonePeriodCard` gains optional `onPrevious` / `onNext` closures that show chevron
  buttons in its header (`Button("Previous Week", systemImage: "chevron.left")`, with
  labels hidden visually but kept for accessibility). They are disabled at the ends of
  the range. Only Overview passes them.
- Each card keeps its own shared y-scale. `weeklyChartUpperBound` and
  `dailyChartUpperBound` move from `ContentView` computed properties to plain values
  passed into both `OverviewView` and the carousels. They are unchanged otherwise.

### Navigation bar picker

- In the regular layout, the `Picker` moves into `ToolbarItem(placement: .principal)`
  (segmented), and the in-content picker row is omitted. The navigation title stays
  "ZoneScope" for the window/app switcher but isn't shown inline. In the compact layout,
  nothing changes.
- In the regular layout, the Trends granularity picker becomes a segmented
  `ToolbarItem(placement: .topBarTrailing)` placed before the Zones menu, shown only
  while `isShowingTrends` (decision 13). In the compact layout, it stays in the bottom
  `safeAreaInset`.

### Trends: width-scaled window

- Replace the `visibleBars = 12` constant in `ZoneHistoryChart` with a value computed
  from the measured chart width it already tracks (`chartWidth`). Use a pure
  `TrendWindow.visibleBars(forWidth:component:)`:
  `clamp(floor(width / 32), lower: 12, upper: component == .day ? 28 : 26)`.
  - An iPhone (about 370 pt of chart) stays at 12 bars.
  - A full-screen iPad shows 4 weeks of days, or 6 months of weeks.
  - The 32 pt slot is roughly today's iPhone bar width, so bars look the same on every
    device.
- Daily and weekly bars stay the same width at any given width, as now.
- The label stride and the month-anchor logic already derive from the width and the bar
  count, so they follow automatically. Check that the daily 1st/11th/21st anchors still
  keep a month label on screen at 28 bars. They should, since the window only gets
  wider.

### Trends: selection

- `TrendsView` / `ZoneHistoryChart` gain `selection: Binding<Date?>`, set by a
  `SpatialTapGesture` through `chartGesture`, not by drag selection, so horizontal
  scrolling still works. Tapping the selected bar again, or tapping empty space, clears
  it. The selected bar is marked with the same band as decision 12.
- **Regular layout**: `.inspector(isPresented:)` bound to `selection != nil`. It shows
  the period title and a `ZoneChartView` of that bar's `zoneMinutes`, with the current
  HR parameters and the visible zones. `ZoneChartView` already renders in about 320 pt.
- **Compact layout**: an `.annotation(position: .top, overflowResolution: .fit)` on a
  `RuleMark` at the selected bar. It shows the period title, the visible total, and one
  caption line per visible zone, using the zone colors.
- Extract the period title logic from `ZonePeriodCard.title` into a
  `PeriodTitle.string(for:component:now:)` function. The card, the inspector and the
  annotation all use it, and it becomes testable (it isn't today).
- Opening the inspector narrows the chart, which lowers the bar count. Keep the
  selected bar in view: when `visibleBars` changes, scroll to the selected date (the
  chart already uses `chartScrollPosition`).
- `selection` lives in `ContentView` as `@State` and is cleared when the granularity
  changes, since a day's date isn't a week bar.

### Data

- `HealthKitManager.historyDays` changes from 90 to cover the whole window
  (decision 10). The simplest version derives it from `historyStartDate`, so the daily
  and weekly windows can't drift apart.
- `recomputeDailyHistory(from:)` is private and not tested. Make the bucketing a
  `nonisolated static` function so a test can check that the daily series spans the
  same range as the weekly one.
- Check the cost with the existing `Recompute series` signpost on a device. Expect
  about 4× the daily buckets (364 × 24 hourly values), which is still trivial. Check
  `dailyChartUpperBound` too, since it now scans about 8.7k hourly values.

### Files

| File | Change |
|---|---|
| `ZoneLayout.swift` | New: compact/regular from the two size classes |
| `DaySelection.swift` | New: selected day, week derivation, clamped moves |
| `OverviewView.swift` | New: linked Week + Day carousels (iPad) |
| `TrendWindow.swift` | New: bar count for a width |
| `PeriodTitle.swift` | New: relative/absolute period titles, extracted |
| `TrendInspectorView.swift` | New: the selected bar's breakdown (iPad) |
| `ContentView.swift` | Layout routing, picker placement, `DaySelection` and Trends selection state |
| `DisplayMode.swift` | Cases, title and resolution per layout |
| `ZonePeriodCarousel.swift` | Optional `position` binding; week-aligned trim |
| `ZonePeriodCard.swift` | Optional chevrons; uses `PeriodTitle` |
| `ZoneBarChart.swift` | Optional `onSelect`, `highlighted`, accessibility actions |
| `ZoneHistoryChart.swift` | Width-scaled bars, tap selection, compact annotation |
| `TrendsView.swift` | Passes selection; hosts the inspector |
| `HealthKitManager.swift` | `historyDays` spans the window; testable bucketing |

## Phases

Each phase builds, passes the tests and lint, and can be committed on its own.

1. **Layout detection and the navigation bar picker.** Add `ZoneLayout`. On iPad, put
   the Day · Week · Trends picker in `.principal` and the granularity control in the
   toolbar. The modes stay the same as on iPhone. Tests: size-class mapping.
2. **A full-window daily series and `DaySelection`.** Extend `historyDays`, make the
   bucketing static, add `DaySelection` and the week-aligned Day trim. CHANGELOG: the
   Day carousel and daily Trends go back a year. Tests: series ranges match;
   `DaySelection` clamping and weekday-preserving moves (including the current week,
   year boundaries and a DST week); trim alignment.
3. **Tap a day (iPhone).** `ZoneBarChart` `onSelect` and accessibility actions; the
   carousel `position` binding; the iPhone wiring. Tests: snapping a date to a bar
   start (pure helper). Device check: tapping each weekday, including a future day in
   the current week (ignored) and a day in the oldest week.
4. **Overview (iPad).** `OverviewView`, chevrons, the highlight band, and the
   `DisplayMode` layout helpers that change the iPad picker to Overview · Trends.
   Tests: `DisplayMode` cases, titles and resolution per layout. Add previews
   that use iPad traits with fixture data. The Simulator has no HealthKit data, so
   previews are the main way to check layouts before a device run.
5. **Width-scaled Trends.** `TrendWindow` and its use in `ZoneHistoryChart`. Tests:
   bar counts at iPhone, iPad mini, 11" and 13" widths, for both components.
6. **Trends selection.** *(Done 2026-12-12. The selection lives in `TrendsView`, not
   `ContentView`, which is at SwiftLint's type-length limit.)* `PeriodTitle` extraction, tap selection, the inspector
   (regular) and the annotation (compact). Tests: `PeriodTitle` for today, yesterday,
   this week, last week, older dates and a week that spans a year boundary.
7. **Docs and release prep.** *(Done 2026-12-12. Candidate 13" iPad screenshots were
   made in the Simulator with the sample data; see `docs/app-store-readiness.md`.)* Update `docs/architecture.md` (Overview, `DaySelection`,
   `ZoneLayout`, the 52-week daily series, Trends selection; replace the "seam for a
   future iPad multi-card layout" note), the CHANGELOG `[Unreleased]` section, and the
   About sheet's feature list. Retake the iPad App Store screenshots, and note them in
   `docs/app-store-readiness.md`.

Phases 1, 5 and 6 don't depend on 2–4, so they could land first if Trends matters
more.

## Tests

**Unit tests (Swift Testing)** cover the pure pieces: `ZoneLayout`, the `DisplayMode`
layout helpers, `DaySelection`, the week-aligned trim, tap-to-bar snapping,
`TrendWindow`, `PeriodTitle`, and the matching daily and weekly series ranges.

**Previews**: Overview and Trends at iPad 13" in landscape and portrait, iPad mini in
portrait, and iPhone, each with fixture data. Include a rest day and a selected day in
the current week.

**Device matrix**: these need real HealthKit data, so they run on hardware.

| Device / window | Expect |
|---|---|
| iPhone SE-size and iPhone 17, portrait | Unchanged layout; tap-a-day works |
| iPhone Pro Max, landscape | Compact layout (no Overview) |
| iPad mini, portrait and landscape | Overview, stacked and side by side; Trends inspector |
| iPad Pro 13", both orientations | Overview; Trends shows 26–28 bars |
| iPad, Split View ⅓ or a narrow window | Compact layout |
| Resize an iPad window across the threshold while in Overview with a selected day, and in Trends with a selection | Mode and day are kept; no crash; the inspector becomes the annotation |
| VoiceOver: week chart day actions, chevrons, Trends selection | All reachable without tapping a location |
| Largest Dynamic Type sizes | Overview cards and the inspector stay usable |

## Open / deferred

- **Keyboard shortcuts and menu bar commands** (⌘1/⌘2, ←/→, ⌘R). Not chosen this time.
  They would need `focusedSceneValue` plumbing for the selection and the mode. This is
  the next iPad convention worth adding.
- **Snapping Trends scrolling to whole bars** (2026-12-12). Tried in phase 5 and
  removed: Swift Charts' date-based `valueAligned` snapping sometimes opened a window
  that crossed a DST change one bar early. A reliable version would plot bars by index
  (0, 1, 2 …) with date labels, so snapping never involves clock time.
- **Pointer hover** on the chart bars. Easy to add once tap selection exists.
- **Multiple windows.** These would need `HealthKitManager` to move up to the `App`
  scene so the windows share one fetch.
- **The fixed widths in `ZoneRowView`** (80 / 75 pt, a known gap from the 2026-04-09
  review) limit large Dynamic Type sizes in the narrower Overview cards and in the
  inspector. If the Dynamic Type check in the device matrix fails, fix them here.
- ~~A sample-data mode for the Simulator~~: added in phase 4 (`-ZoneScopeSampleData`),
  since command-line agents can't view Xcode Previews.
- **Sample data beyond Debug builds** (idea from the user, 2026-12-12). The same data
  could produce App Store screenshots for devices the developer doesn't own, and let
  App Review (or anyone unwilling to grant Health access) try the app without Health
  data. This needs a visible, user-facing entry point, such as a "Try with Sample Data"
  button on the access and no-data screens, because a launch argument isn't available
  on a reviewer's device. It also needs a clear "Sample Data" label while active, and a
  mention in the App Review notes so it isn't treated as a hidden feature. The sample
  data never goes into HealthKit.
- **A Trends inspector on iPhone** as a sheet, instead of the annotation, if the
  annotation turns out too cramped with five zones visible.
