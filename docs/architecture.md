# ZoneScope Architecture

## Overview

ZoneScope is a single-screen iOS app that reads a user's workouts and heart-rate
samples from HealthKit and visualizes how much time they spent in each of five
heart-rate training zones. A segmented picker offers three modes: **Day** and
**Week**, each a swipeable carousel of dated cards showing that period's per-zone
breakdown (page back through previous days/weeks), and a **Trends** mode showing a
stacked-bar time-series across the past year at a selectable granularity — one bar
per day or one bar per week. Each zone can be shown
or hidden individually (at least one always visible) to focus on the zones of
interest. It is a read-only client of Apple Health: it writes nothing back, has
no network layer, no accounts, and stores no domain data of its own — it persists
two UI preferences (which zones are visible, and the Trends granularity) via `@AppStorage`.

- **Platform:** iOS 26.0+ (deployment target), iPhone and iPad
- **Language / UI:** Swift, SwiftUI, with `@Observable` for shared state
- **Data source:** HealthKit (`HKHealthStore`)
- **Concurrency:** Swift structured concurrency (`async/await`), with
  `SWIFT_DEFAULT_ACTOR_ISOLATION = MainActor` so types are main-actor-isolated by
  default
- **Dependencies:** None third-party. Uses the first-party **Swift Charts**
  (`import Charts`) framework for the daily and weekly history charts; no Swift
  Package dependencies.
- **Bundle identifier:** `com.roedesigns.zonescope`

## File structure

```
ZoneScope/
├── ZoneScope/                     # App source
│   ├── ZoneScopeApp.swift         # @main entry point / WindowGroup
│   ├── ContentView.swift          # Root view: mode picker, state routing, toolbar, About
│   ├── ModeContentView.swift      # The chosen mode's screen: Trends, Day, Week or Overview
│   ├── ZoneFilterMenu.swift       # Toolbar menu that shows or hides zones
│   ├── AuthPromptView.swift       # Empty-state view prompting HealthKit access
│   ├── AboutView.swift            # About sheet (intro, features, privacy, version)
│   ├── AboutFeatureRow.swift      # One capability row in the About sheet
│   ├── ZonePeriodCarousel.swift   # Day/Week mode: paged carousel of period cards
│   ├── ZonePeriodCard.swift       # One card page: zone breakdown / rest state
│   ├── ZonePeriodHeader.swift     # The still card title and previous/next buttons
│   ├── AdaptiveSplitView.swift    # Portrait-stacked / landscape-side-by-side layout
│   ├── ZoneChartView.swift        # A period's breakdown: four or five zone rows + total
│   ├── ZoneRowView.swift          # One zone's bar + labels
│   ├── ZoneBarChart.swift         # Shared card chart: 7-day (week) or 24-hour (day) bars
│   ├── ZoneChartScale.swift       # Shared y-axis bound so carousel cards don't rescale
│   ├── TrendsView.swift           # Trends mode: daily/weekly chart selection
│   ├── ZoneHistoryChart.swift     # Shared Trends chart: stacked bar per day or week
│   ├── ZoneHistoryPoint.swift     # Protocol the period series conform to
│   ├── NoWorkoutDataView.swift    # Shared "No Workout Data" empty state
│   ├── NoHealthDataView.swift     # First-run state: no heart-rate workouts at all
│   ├── HealthKitManager.swift     # Observable model: HealthKit access + zone math
│   ├── HealthKitManager+NoData.swift # hasWorkoutData + foreground-refresh rule
│   ├── Sequence+ZoneHistoryPoint.swift # containsWorkoutData for any series
│   ├── HealthKitManager+Series.swift # Series bucketing, averages, publishSeries
│   ├── HealthKitManager+SampleData.swift # DEBUG: made-up year for the Simulator
│   ├── OverviewView.swift         # iPad Overview: linked week + day carousels
│   ├── WeekCarousel.swift         # Week cards with their seven-day charts
│   ├── DayCarousel.swift          # Day cards with their hourly charts
│   ├── CardPaging.swift           # A card's previous/next button actions
│   ├── ResolvedWorkout.swift      # A cached workout resolved against current HR params
│   ├── Array+ZoneHistoryPoint.swift # Carousel leading trim (optionally week-aligned)
│   ├── DaySelection.swift         # Shared selected day, clamped; week paging
│   ├── DisplayMode.swift          # Picker selection: day / week / trends
│   ├── DisplayModePicker.swift    # Segmented mode picker (inline or nav bar)
│   ├── ZoneLayout.swift           # Compact (iPhone-style) or regular (iPad) layout
│   ├── TrendGranularityPicker.swift # Trends Daily · Weekly segmented control
│   ├── TrendGranularity.swift     # Trends granularity: daily / weekly
│   ├── TrendWindow.swift          # How many Trends bars fit a chart width
│   ├── TrendBars.swift            # Placing the Trends window (newest bars, rotation)
│   ├── TrendScrollAnchor.swift    # Non-observed Trends scroll position
│   ├── TrendAxisLabels.swift      # Precomputed Trends axis-label decisions
│   ├── TrendCallout.swift         # Selected Trends bar's breakdown on the chart (iPhone)
│   ├── TrendCalloutFrame.swift    # Where the callout is, so a tap on it closes it
│   ├── TrendInspectorView.swift   # Selected Trends bar's breakdown in an inspector (iPad)
│   ├── InspectorSwipe.swift       # Swipe-to-close logic for the Trends inspector
│   ├── PeriodTitle.swift          # "Today" / "Last Week" / date-range titles
│   ├── ZoneMinutes.swift          # Per-zone minutes value type (+ summation)
│   ├── Zone.swift                 # Shared zone metadata (number / name / color)
│   ├── ZoneVisibility.swift       # Persisted set of visible zones (bitmask)
│   ├── WeeklyZoneData.swift       # One week's ZoneMinutes keyed by week start
│   ├── DailyZoneData.swift        # One day's ZoneMinutes + 24 hours, keyed by day start
│   ├── HourlyZoneData.swift       # One clock hour's ZoneMinutes keyed by hour start
│   ├── Calendar+ZoneScope.swift   # Monday-first calendar (Calendar.zoneScope)
│   ├── CachedWorkout.swift        # One workout reduced to per-hour BPM histograms
│   ├── HourlyHeartRateHistogram.swift # Minutes per BPM in an hour; BPM → zone
│   ├── WorkoutCacheStore.swift    # Persists the workout cache between launches
│   ├── Signposts.swift            # os_signpost / Logger instrumentation for fetch cost
│   ├── TimeFormatting.swift       # formatTime() free function
│   ├── ZoneScope.entitlements     # HealthKit entitlement
│   ├── PrivacyInfo.xcprivacy      # Privacy manifest (no tracking; UserDefaults reason)
│   ├── AppIcon.icon/              # App icon (Icon Composer)
│   └── Assets.xcassets/           # Accent color
├── ZoneScopeTests/                # Swift Testing unit tests (hosted in the app)
├── Config/                        # .xcconfig files: build settings (see below)
├── ZoneScope.xcodeproj/           # Xcode project: app + unit test target,
│                                  #   ZoneScope-Development / -Production schemes
├── ZoneScope.xctestplan           # Test plan used by ZoneScope-Development
├── design/                        # App-icon concepts (SVG)
├── docs/
│   ├── architecture.md            # This document
│   ├── app-store-readiness.md     # Store-submission audit
│   ├── privacy-policy.md          # Source of the published privacy policy
│   ├── standards-adoption.md      # dev-standards adoption notes
│   ├── plans/                     # Design plans for upcoming work
│   └── code-reviews/              # Dated code reviews, YYYY-MM-DD.md
├── CLAUDE.md                      # Agent entry point: commands, exceptions
├── STANDARDS.md / AGENTS.md /     # dev-standards rules (managed by Copier)
│   SCHEMES.md / .swiftlint.yml
└── CHANGELOG.md                   # Notable changes per release
```

There is one application target, `ZoneScope` (iPhone and iPad), and one unit test
target, `ZoneScopeTests`, which uses Swift Testing and is hosted in the app so it
can `@testable import ZoneScope`.

### Build configuration

Following [`SCHEMES.md`](../SCHEMES.md), every build setting lives in `Config/`, and
all `buildSettings` blocks in `project.pbxproj` are empty:

- `Project-Debug.xcconfig` / `Project-Release.xcconfig` (managed by dev-standards):
  the project's base configurations. They include `Project-Shared` and add the
  per-configuration optimization and debug-info settings.
- `Project-Shared.xcconfig` (managed): signing team, Swift language settings and
  compiler warnings shared by every target. It includes `Project-App` last.
- `Project-App.xcconfig` (app-owned): iPhone and iPad only, the iOS 26.0
  deployment target, project-wide `SWIFT_DEFAULT_ACTOR_ISOLATION = MainActor`
  (the tests rely on it), and `MARKETING_VERSION` / `CURRENT_PROJECT_VERSION` for
  every target.
- `ZoneScope.xcconfig` / `ZoneScopeTests.xcconfig` (app-owned): per-target
  identity, Info.plist keys, entitlements, and the test host.

`Config/` sits outside the synchronized `ZoneScope/` folder on purpose. Anything
placed inside `ZoneScope/` gets copied into the app bundle.

There are two shared schemes, split by environment:

- **ZoneScope-Development** builds the app and tests. Run, Test, and Analyze use
  Debug; Profile and Archive use Release. Tests run from `ZoneScope.xctestplan`.
- **ZoneScope-Production** is for archiving only (Release) and builds no tests.

The two schemes share the `Debug` and `Release` configurations; no setting differs
between the environments.

## Layered design

The app has a clean, if small, separation between the data/domain layer and the
presentation layer. All state flows one direction: `HealthKitManager` owns the
truth, views observe it and render.

### Data & domain layer

The domain types each live in their own file; `HealthKitManager.swift` holds the
model class, and `HealthKitManager+Series.swift` the static functions that bucket
resolved workouts into the period series:

- **`ZoneMinutes`** (`ZoneMinutes.swift`) — a value type accumulating minutes
  across the five zones, with a `total`, an integer `subscript(zone:)`, and `+` /
  `+=` operators used to sum entries when aggregating.
- **`Zone`** (`Zone.swift`) — display metadata (number, name, SwiftUI `Color`)
  with a `static let all`; the single source of truth for zone identity shared by
  `ZoneChartView` and `ZoneHistoryChart`.
- **`ZoneVisibility`** (`ZoneVisibility.swift`) — the set of visible zones,
  `RawRepresentable` as an `Int` bitmask so it persists in `@AppStorage`. Owns the
  "at least one zone visible" invariant (`setVisible`, `isLocked`, `isAllVisible`).
- **`WeeklyZoneData`** (`WeeklyZoneData.swift`) — one week's `ZoneMinutes` keyed
  by that week's start date, plus `days` (its seven `DailyZoneData`, Monday–Sunday,
  future days empty) for the weekly card's per-day chart; the element type of the
  weekly series (Week carousel and weekly Trends).
- **`DailyZoneData`** (`DailyZoneData.swift`) — one day's `ZoneMinutes` keyed by
  that day's start date, plus `hours` (its 24 `HourlyZoneData`, 00:00–23:00, empty
  hours zero) for the day card's per-hour chart; the element type of the daily series
  (Day carousel and daily Trends).
- **`HourlyZoneData`** (`HourlyZoneData.swift`) — one clock hour's `ZoneMinutes` keyed
  by that hour's start date; the element type of a day's per-hour chart.
- **`ZoneHistoryPoint`** (`ZoneHistoryPoint.swift`) — a `nonisolated` protocol
  (`date` + `zoneMinutes`) that `WeeklyZoneData`, `DailyZoneData`, and `HourlyZoneData`
  conform to, so one generic chart and one generic carousel render any series.
- **`DaySelection`** (`DaySelection.swift`) — the one selected day shared by the Day
  and Week carousels. Always a day start clamped to `bounds`: from the first day with
  a card through today. `moveWeek(by:)` and `selectWeek(startingOn:)` keep the
  weekday, clamping into the current or first week (week differences are counted in
  calendar days, so a spring DST week still counts as one); `moveDay(by:)` crosses
  week boundaries; `weekStart` derives the week; `canSelect(_:)` rejects future days
  and days without cards. `bounds(for:)` computes the range from the daily series.
- **`DisplayMode`** (`DisplayMode.swift`) — the picker's selection (`.day`,
  `.week`, `.history`, labeled "Trends"). Pure helpers adapt it to the layout:
  `cases(for:)` (Overview · Trends when regular), `title(in:)` (`.week` reads
  "Overview" when regular) and `resolved(for:)` (`.day` renders as `.week` when
  regular). The stored mode is never rewritten on a resize, so a window that turns
  regular and back keeps the user's choice.
- **`ZoneLayout`** (`ZoneLayout.swift`) — `.compact` or `.regular`, built from both
  size classes: regular only when horizontal **and** vertical are regular (an iPad
  window of about half the screen or more). An iPhone Pro Max in landscape and narrow
  iPad windows stay compact. Size classes pick the layout's structure; measured width
  still picks density inside views.
- **`TrendGranularity`** (`TrendGranularity.swift`) — the trends bar granularity
  (`.daily`, `.weekly`), `RawRepresentable` as a `String` so the user's choice
  persists in `@AppStorage`.
- **`CachedWorkout`** (`CachedWorkout.swift`) — a per-workout cache entry: its UUID,
  start/end dates, and `histogram`. It holds **no** zone minutes and no HR parameters,
  so an entry stays valid for the life of the workout and can be persisted.
- **`HourlyHeartRateHistogram`** (`HourlyHeartRateHistogram.swift`) — minutes spent at
  each whole BPM within one clock hour, plus
  `zoneMinutes(maxHeartRate:restingHeartRate:)`. This is the single place a heart rate is
  classified into a zone, so freshly computed and cache-derived results agree by
  construction. Being independent of the HR parameters is what makes the cache worth
  persisting: a resting-HR drift or a birthday costs a re-bucket, not a refetch.
- **`WorkoutCacheStore`** (`WorkoutCacheStore.swift`) — `nonisolated` `async` load/save of
  the cache to `Application Support/ZoneScope/workout-cache.plist` (binary plist, ~718 KB
  for ~573 workouts). Written atomically with complete file protection and
  `isExcludedFromBackup` — App Review prohibits storing health data in iCloud. A
  `schemaVersion` mismatch or any decode failure discards the file and rebuilds; every
  operation is best-effort, since the cache is purely an optimization.
- **`ResolvedWorkout`** (`ResolvedWorkout.swift`) — a cached workout with
  its zone minutes resolved against the *current* HR parameters, rebuilt on each
  recompute.
- **`HealthKitManager`** — a `@MainActor @Observable final class` that is the
  single source of truth for authorization state, loading state, the `weeklyHistory`
  and `dailyHistory` series (which feed both the carousels and the Trends charts),
  the `weekdayAverages` / `hourlyAveragesByWeekday` baselines behind the card charts,
  and the HR parameters (`maxHeartRate`, `restingHeartRate`).

### Presentation layer (SwiftUI views)

Views are small, single-responsibility structs in separate files (per the
project's style guidelines):

- **`ContentView`** — owns the `HealthKitManager` via `@State` and routes between
  mutually exclusive UI states (see State machine below). Derives the `ZoneLayout`
  from the size classes: in the compact layout the `DisplayModePicker` sits under the
  title, in the regular layout it moves to the navigation bar (`.principal`), as in
  Calendar, and reads Overview · Trends. Also owns the
  `@AppStorage("zoneVisibility")` preference, derives the visible `[Zone]` list
  passed to the chart views, and exposes the per-zone toggles (plus a "Show All
  Zones" reset) through `ZoneFilterMenu` in the trailing toolbar (shown only when
  `accessPhase == .ready`). Once there is workout data it hands the screen for the
  chosen mode to `ModeContentView`, passing the resolved mode, the carousel bindings
  and the day-selection actions; `ModeContentView` also computes the shared week and
  day chart scales. (`ContentView` keeps the state; the split keeps it under
  SwiftLint's type-length limit.) Owns the shared selected day as `@State selectedDay:
  Date?` (`nil` means today and follows the date, so an app left open overnight still
  opens on today), read through a `DaySelection` clamped to the current data. The Day
  carousel binds to the day and the Week carousel to its week, so swiping either moves
  the other's position, and tapping a day in a week card's chart (`showDay`) selects it
  and switches to Day mode. Also owns the persisted
  `@AppStorage("trendGranularity")` preference and renders its **Daily · Weekly**
  segmented control (`TrendGranularityPicker`) — shown only while the Trends charts
  are on screen (`isShowingTrends`) — in a bottom `safeAreaInset` in the compact
  layout, or in the toolbar beside the Zones menu in the regular layout. A leading
  `info.circle` toolbar button — shown always, independent of `accessPhase` — presents the `AboutView`
  sheet.
- **`AuthPromptView`** — pure presentational empty state; takes an `action`
  closure invoked when the user taps "Grant Access."
- **`TrendsView`** — the Trends mode. Renders a `ZoneHistoryChart` for the
  granularity it is handed (passing the day/week series and the matching
  `Calendar.Component`), applying the per-series "no data" check and falling back
  to `NoWorkoutDataView` when the selected granularity has no non-zero data. The
  Daily · Weekly control itself lives in `ContentView`'s bottom bar (iPhone) or
  toolbar (iPad). It owns the Trends **selection** (the tapped bar's start date,
  cleared when the granularity changes) and, on iPad, presents `TrendInspectorView`
  in an `.inspector` while a bar is selected. The inspector modifier is attached in
  the regular layout only: on iPhone it stopped the chart from respecting
  `ContentView`'s bottom picker inset. On iPhone the chart shows `TrendCallout`
  instead. The inspector closes when the selected bar is tapped again, from its Close
  button (also Esc, `.keyboardShortcut(.cancelAction)`), with the VoiceOver escape
  gesture, or with a swipe toward its trailing edge. For the swipe, `TrendInspectorView`
  slides and fades its contents with the finger and closes the inspector once the drag
  passes a third of the panel's width, or a flick is predicted to pass half of it.
  Otherwise the contents spring back. The decisions live in `InspectorSwipe`, so they can
  be unit tested. The gesture is a `simultaneousGesture` so the breakdown's vertical
  `ScrollView` keeps scrolling. It locks to the axis of its first movement, so a
  vertical scroll never moves the panel. It works in local coordinates, which SwiftUI
  mirrors for right-to-left layouts, so it checks no layout direction. With Reduce Motion
  on, the contents stay still, but the swipe still closes the inspector.
  A closing swipe holds the contents where they were let go while the column collapses.
  `TrendsView` therefore gives the inspector's contents a new identity
  (`inspectorOpening`) each time the selection goes from none to a bar, so a reopened
  inspector never inherits that offset.
  In the iPad toolbar the segmented Daily · Weekly picker hides the
  toolbar's shared glass background (`sharedBackgroundVisibility(.hidden)`) and a
  `ToolbarSpacer` separates it from the zones menu: otherwise iOS 26 draws the shared
  capsule around the picker's own capsule, a visible double edge.
- **`AboutView`** — a sheet (grouped `List`) with the app intro, a Features list
  (built from `AboutFeatureRow`s), how zones are calculated, a privacy note, the
  health disclaimer, and the bundle version. Depends on no HealthKit
  data, so it's fully previewable and Simulator-testable.
- **`ZonePeriodCarousel`** — the Day/Week mode. A horizontally paged carousel
  (`ScrollView(.horizontal)` + `.scrollTargetBehavior(.viewAligned)` +
  `containerRelativeFrame(.horizontal)`) generic over `ZoneHistoryPoint`, fed the
  day or week series and the matching `Calendar.Component`. Opens on the current
  period (`.defaultScrollAnchor(.trailing)`) and swipes back in time. Trims
  **leading** empty periods (`trimmedToFirstData(alignedTo:)` in
  `Array+ZoneHistoryPoint.swift`): the first card is the earliest period with data
  (or the current period if there is no data at all), so you never swipe through
  empty history before your first workout. The Day carousel aligns that start back to
  the Monday of the first week with data, so every day in the first week card's chart
  has a day card. An optional `selection: Binding<Date?>` drives a `ScrollPosition`
  (cards are identified by their start date): the carousel opens on it, writes back
  as the user swipes, and pages there when it is set from outside. Unbound, it opens
  on the current period. With `showsPagingButtons` (the Overview), the header gets
  previous/next actions that page the carousel, disabled at either end.

  **The card stays still; only its contents slide.** The carousel draws the card's
  background and its `ZonePeriodHeader` (title and previous/next buttons) once, around
  the scroll view, and each page is just a `ZonePeriodCard` body, so the title and
  buttons stay in place while the pages slide inside the card. The header describes the
  shown card (`ArraySlice.shownIndex(viewID:selection:)`: the scroll view's card, else
  the selection, else the newest) and its title fades when that changes. The reason:
  when whole cards slid, fast flicks made the bright titles, the thin chevrons and the
  card edges strobe into a row of copies (a "phantom array" in the eye). This was
  diagnosed on device on 2026-12-13: an Instruments trace showed a frame for nearly
  every 120 Hz refresh at about 2 ms of work each, and an on-screen recording showed
  every frame drawn once and correctly. Apple's apps that page bright text strobe the
  same way.
- **`WeekCarousel`** / **`DayCarousel`** — the Week and Day carousels with their card
  charts (seven days against the weekday averages; 24 hours against that weekday's
  hourly averages), so iPhone Day/Week mode and the Overview build them identically.
- **`OverviewView`** — the iPad Overview (regular layout, `.week` mode): the Week
  carousel and the Day carousel in an `AdaptiveSplitView`, side by side when the window
  is wider than tall and stacked when taller. Both bind to the shared selected day, so
  they stay in step; tapping a day in the week chart selects it in place
  (`selectDayInPlace`) rather than switching modes, and the week chart marks the
  selected day. Its preview loads the sample data at an iPad size.
- **`ZonePeriodCard`** — one carousel page, generic over `ZoneHistoryPoint` and an
  optional secondary-view `Detail`: the page's body only (the carousel owns the
  background and header) — the summary
  (`ZoneChartView`) when the period has data, a "Rest Day"/"Rest Week"
  `ContentUnavailableView` for an empty *past* period, or `NoWorkoutDataView` for the
  empty *current* period. In the has-data branch the summary is paired with the
  `detail` view via `AdaptiveSplitView`; a convenience init (`Detail == EmptyView`)
  gives the Day card the summary alone.
- **`ZonePeriodHeader`** — the carousel's still header: the shown period's title
  (`PeriodTitle`: relative "Today"/"This Week"/"Yesterday"/"Last Week", else a date or
  week range, shared with the Trends inspector and callout) and, with a `CardPaging`,
  previous/next buttons (icon-only, labeled "Previous Week" etc. for VoiceOver).
- **`AdaptiveSplitView`** — a small reusable layout that places two views at roughly
  equal size, stacking them vertically when its space is taller than wide (portrait)
  and horizontally when wider than tall (landscape), chosen by measured aspect ratio
  (`onGeometryChange`) so it is orientation- and device-agnostic. Collapses to the
  primary alone when the secondary is `EmptyView`. Pairs each card's summary with its
  chart.
- **`ZoneChartView`** — a single period's breakdown, shown inside a card. Receives a
  `ZoneMinutes` value, HR parameters, and the visible `[Zone]` list. Renormalizes
  bar widths to the max of the *visible* zones and shows a total summed over only
  those zones. Derives per-zone BPM boundary labels from the HR parameters via a
  `zoneLimit(for:)` lookup.
- **`ZoneRowView`** — renders one zone: name/number, a proportional bar, and the
  minutes/BPM-range labels.
- **`ZoneBarChart`** — the shared card secondary view, generic over `ZoneHistoryPoint`
  and parameterized by a `Calendar.Component`: a compact, non-scrolling Swift Charts
  stacked `BarMark` chart used by both cards — the week card's seven days
  (`component: .day`, from `WeeklyZoneData.days`, weekday-initial labels) and the day
  card's 24 hours (`component: .hour`, from `DailyZoneData.hours`, hour labels every
  6h: 12A/6A/12P/6P). No legend, Monday-first (`.environment(\.calendar, .zoneScope)`),
  labels centered on their bars (per-bar mark + `AxisValueLabel(centered:)`, thinned by
  a `barIndex % labelStride` gate). Empty/future points render as zero-height bars.
  Not scrollable — it shows every point at once, which also avoids conflicting with the
  carousel's horizontal page-swipe. An optional `onSelect` makes the bars tappable: a
  `SpatialTapGesture` through `chartGesture` (a tap, not drag selection, so it doesn't
  compete with the page swipe) is snapped to its bar with `period(containing:)`, and
  each started bar also gets a VoiceOver action ("Show Monday, December 7"). Future
  bars are never offered. The week card passes it to open the tapped day. An optional
  `highlighted` date draws a faint full-height `RectangleMark` band behind that bar
  (the Overview's selected day), leaving the zone colors untouched. Behind each bar it draws that slot's 12-week average
  (`averages`, parallel to `points`) as a faint "high water mark" reference, stacked per
  zone in `zone.color.opacity(0.15)` — the same track treatment as `ZoneRowView`. The
  background uses explicit `yStart`/`yEnd` cumulative ranges so it stays out of the
  foreground's automatic stacking, and both layers honor `visibleZones`. The Week card
  passes the per-weekday averages; the Day card passes the card weekday's hourly
  averages. The y-axis is **not** auto-scaled: the chart applies a caller-supplied
  `upperBound` (`chartYScale`) so every card in a carousel shares one scale and bars stay
  comparable while paging.
- **`ZoneChartScale`** — derives that bound: the tallest bar across the whole carousel's
  history (plus its averages), summed over the **visible** zones only, rounded up to a
  readable step. Nothing clips, axis labels stay tidy, and the bound only moves when a
  new bar crosses a step or the zone filter changes. `ContentView` computes one bound per
  carousel (`weeklyChartUpperBound`, `dailyChartUpperBound`); Day and Week keep separate
  bounds since an hour's minutes and a day's minutes aren't comparable.
- **`ZoneHistoryChart`** — the shared Trends chart, generic over `ZoneHistoryPoint`
  and parameterized by a `Calendar.Component` (`.day` or `.weekOfYear`). A Swift
  Charts stacked `BarMark` chart, one bar per component (height = total minutes,
  segments colored by the visible zones), horizontally scrollable with the most
  recent bars anchored initially; renders only the visible `[Zone]` list it is
  given (hidden zones drop their segment and legend entry). A `SpatialTapGesture`
  through `chartGesture` (not a drag, so scrolling still works) selects a bar via
  `TrendBars.bar(containing:)`; the selected bar gets the Overview's faint band, and on
  iPhone a `TrendCallout` annotation placed on the side toward the middle of the
  visible window. The band is declared before the bars so it sits behind them, but the
  callout hangs off a clear copy of the band declared *after* the bars: an annotation
  draws with its mark, so on the band itself later bars drew over the callout. The
  callout is a card (solid background, since materials don't render in annotations,
  plus a hairline border and shadow). Tapping it clears the selection. Swift Charts
  delivers no touches to annotation views (a `Button` there never fires), so a tap on
  the callout reaches only `chartGesture`. Nor can the callout report where it is:
  Charts lays annotations out apart from the chart, so only their measured *size* is
  right. The callout stores that size in a non-observed `TrendCalloutFrame`, and the tap
  handler works out the callout's frame as Charts places it: beside the band
  (`proxy.position(forX:)` of its edges), `TrendCalloutFrame.spacing` away, top-aligned
  with the plot area. The annotation sets that spacing and disables overflow
  resolution so the drawing matches, and the side (leading or trailing) is decided
  once per body so scrolling can't make the two disagree. A tap inside that frame clears
  the selection; any other tap selects as before. VoiceOver closes the callout through
  an accessibility action.
  When opening the inspector narrows the chart,
  `updateWidth` also scrolls just enough to keep the selected bar in view
  (`TrendBars.start(_:revealing:bars:)`). The number of bars on
  screen, `visibleBars`, comes from the measured chart width via
  `TrendWindow.visibleBars(forWidth:component:)`: one bar per 32 pt slot, at least 12
  (every iPhone) and at most 28 days or 26 weeks (a full-screen iPad), so a wider
  screen shows more history rather than wider bars. Both granularities use the same
  count at a given width, so daily and weekly bars render at an identical width. The
  visible window spans that many *calendar* bars, so a window across a DST change still
  covers whole bars. Bars (`unit:`) and axis marks (`.stride(by:)`) are given
  `Calendar.zoneScope` explicitly: Swift Charts ignores the `\.calendar` environment
  for both and would otherwise bin weeks with the system calendar (Sunday-first in many
  regions), placing each weekly bar a day left of its Monday-first slot, selection band
  and tap target.

  **Scrolling performance.** Nothing the chart's body depends on changes while the user
  scrolls, so Swift Charts scrolls without rebuilding the marks:
  - The scroll position is bound to a `TrendScrollAnchor`, a plain reference type that
    is deliberately not observable. Charts writes it every scroll frame for free. (An
    `@State` binding there invalidated the view and rebuilt about 1,800 marks per frame.)
  - Axis-label decisions are precomputed once per body in `TrendAxisLabels` (a lookup
    keyed by bar start), and the chart keeps one `Calendar.zoneScope` instead of
    computing it in every axis-mark closure. The lookup rounds each mark's date to its
    bar, which also labels the current week's bar.
  - Empty zone segments draw no marks. The x-axis domain is therefore set explicitly
    (`chartXScale`), from the first bar to the end of the last, so a day without a
    workout yet still has its slot.

  **Window placement.** `TrendBars` places the window in calendar units. On the first
  measurement the chart opens on the newest bars. When the bar count changes (rotation,
  resize), `updateWidth` recomputes the start *before* the new width takes effect,
  keeping the newest bar in view and rounding to the nearest whole bar. `.id` on the
  bar count (and on the first measurement) recreates the chart, which then reads the
  anchor. Scrolling is not snapped to bars: Swift Charts' date-based `valueAligned`
  snapping sometimes opened a window that crossed a DST change one bar early.
  Two-line X-axis labels (bold month over day-of-month) are centered on their bars
  via a per-bar axis mark with `AxisValueLabel(centered:)`, with label density
  thinned by a width-derived stride — so labels stay centered at any width or
  orientation regardless of stride. The month name shows on the first labeled bar
  of each *label period*: weekly uses the calendar month, while daily subdivides
  the month at the 1st/11th/21st so a month label always stays on screen within the
  visible window (shifting to the next labeled day if thinning skips an anchor).
- **`NoWorkoutDataView`** — shared empty state for an empty *current* period, or a
  Trends granularity with no data, once some workout data exists.
- **`NoHealthDataView`** — the first-run state, shown instead of every mode when the
  whole history window has no heart-rate data (`hasWorkoutData == false`). Because
  HealthKit hides read denial, it explains both causes — access not allowed (with the
  Settings path) and no heart-rate workouts recorded — and offers **Check Again**,
  which runs `fetchAllZoneData()` (a `ProgressView` replaces it while loading).

The views are strictly driven by data passed in; none of them touch HealthKit
directly. `HealthKitManager` is injected only into `ContentView`; the chart views
receive plain value types, which keeps them trivially previewable and testable.

## Runtime dynamics

### State machine (`ContentView`)

`ContentView` first shows `ContentUnavailableView` ("HealthKit Unavailable") when
HealthKit is unavailable; otherwise it renders on `HealthKitManager.accessPhase`:

1. **`.determining`** → `ProgressView` (the brief launch check; avoids flashing the
   auth explainer for a returning user).
2. **`.needsAuthorization`** → `AuthPromptView` (tapping triggers
   `requestAuthorization()`).
3. **`.ready`** → `ProgressView` while the first fetch is pending
   (`isLoading || lastFetchDate == nil`); then `NoHealthDataView` if the history
   has no heart-rate data at all (`hasWorkoutData`, which checks `weeklyHistory` with
   `containsWorkoutData`); otherwise `switch selectedMode.resolved(for: layout)`:
   - **`.day` / `.week`** (compact) → `DayCarousel` / `WeekCarousel` over
     `dailyHistory` / `weeklyHistory`; each card owns its own empty state (rest vs.
     no-data).
   - **`.week`** (regular; `.day` resolves to it) → `OverviewView`.
   - **`.history`** → `TrendsView` renders a `ZoneHistoryChart` for the selected
     granularity (else `NoWorkoutDataView`), with the Daily/Weekly control pinned
     in `ContentView`'s bottom `safeAreaInset`.

Each card's data-present check keys on the *full* `zoneMinutes.total`, not the
filtered total, so a period whose only data is Zone 1 still shows the breakdown
(with empty 2–5 bars and a 0:00 visible total) rather than a rest/no-data state.
The trailing options toolbar menu appears whenever `accessPhase == .ready`,
regardless of which branch is showing; the leading About (`info.circle`) button is
present in every phase, since it depends on no HealthKit state.

### Authorization and data-load flow

HealthKit authorization **persists across sessions** at the OS level, so ZoneScope
never re-prompts a returning user. On launch `ContentView.task` calls `start()`:

```
start()  (on launch)
   │  getRequestStatusForAuthorization(toShare: [], read: …)
   ├─ .unnecessary  (asked in a prior session) ─► activate()
   └─ .shouldRequest / .unknown ─► accessPhase = .needsAuthorization
                                    (show AuthPromptView; "Grant Access" →
                                     requestAuthorization() → activate())

activate()   (shared post-authorization setup)
   ├─► accessPhase = .ready
   ├─► loadMaxHeartRate()        (220 − age, from date of birth)
   ├─► loadRestingHeartRate()    (most recent restingHeartRate sample)
   ├─► startObservingWorkouts()  (HKObserverQuery on workoutType)
   └─► fetchAllZoneData()
```

The read types are `heartRate`, `restingHeartRate`, `workoutType`, and
`dateOfBirth`. `maxHeartRate` defaults to 190 and `restingHeartRate` to 60 when
the underlying data is unavailable.

The app stores **no** authorization token of its own. Apple deliberately hides
*read* authorization (`authorizationStatus(for:)` reports "denied" even when
granted), so `getRequestStatusForAuthorization` — which only reports whether a
prompt is still needed, never the grant result — is the correct API. A returning
user who previously *denied* access is `.unnecessary` too: `activate()` runs, the
queries return nothing, and the app shows `NoHealthDataView` (denied and
genuinely-empty are indistinguishable by design, so that view explains both).

### The zone-data pipeline (`fetchAllZoneData`)

This is the core of the app and is designed around an incremental,
UUID-keyed cache (`workoutCache: [UUID: CachedWorkout]`) so that re-fetches only
recompute what actually changed. The cache is **loaded from disk in `activate()`** before
any HealthKit access and published straight away, so a launch paints from the previous
session instead of waiting:

1. **Fetch workout metadata** for the history window (`historyStartDate`, the
   start of the week ~52 weeks ago) — a single `HKSampleQuery` for `workoutType`,
   no heart-rate data yet.
2. **Diff UUIDs** against the cache to find added and deleted workouts.
3. **Detect modified** workouts (same UUID, different `endDate`).
4. **Evict** deleted and modified entries. There is no HR-parameter invalidation step:
   cached histograms don't depend on max/resting heart rate.
5. **Fetch heart-rate samples** for the added and modified workouts only
   (`fetchHistogram` → `buildHistogram`), reducing them to per-hour BPM histograms.
   These run concurrently in a `withTaskGroup` bounded to `maxConcurrentQueries` (6),
   since each spends most of its time waiting on HealthKit.
6. **Resolve and recompute** via `publishSeries()`, which maps every cached histogram
   through `zoneMinutes(maxHeartRate:restingHeartRate:)` into `ResolvedWorkout`s and then
   rebuilds the series (below). Pure CPU — an HR-parameter change costs only this.
7. **Persist** the cache when it actually changed (added/modified/deleted non-empty),
   after pruning entries older than `historyStartDate`, so routine refreshes don't
   rewrite the file.

The series rebuilt in step 6 come purely from the resolved cache — no additional
   HealthKit queries: `weeklyHistory(from:start:now:calendar:)` buckets workouts into
   contiguous calendar weeks (`historyWeeks = 52`) to build the `weeklyHistory`
   series — and in the same pass buckets each week's seven days (Monday–Sunday) into
   `WeeklyZoneData.days` for the weekly card's chart — and
   `dailyHistory(from:start:now:calendar:)` buckets them into contiguous calendar days
   over the same window (from the first Monday through today) to build
   `dailyHistory`, and — from the resolved per-hour maps — each day's 24 hours into
   `DailyZoneData.hours` for the day card's chart. Both include empty buckets so the
   timelines have no gaps — and both feed the Day/Week carousels as well as the Trends
   charts. `averages(from:now:calendar:)` then derives the card charts' baselines from the same
   data: average zone minutes **per weekday** (`weekdayAverages`) and **per hour within
   each weekday** (`hourlyAveragesByWeekday`) over the `averageWeeks = 12` most recent
   *complete* weeks — the current partial week is excluded so it can't dilute them, and
   the divisor is always 12 (rest days count as zero), giving a true "average Monday".

`isLoading` guards against overlapping runs (early-return if already loading),
and `lastFetchDate` records the run time to drive throttled refreshes.

### Sample data (Debug only)

The Simulator has no HealthKit data, so Debug builds launched with
`-ZoneScopeSampleData` skip `start()` and the foreground refresh and call
`loadSampleData()` instead (`HealthKitManager+SampleData.swift`). It generates a
deterministic year of workouts (seeded SplitMix64: morning and evening sessions, about
two rest days a week, volume building over the year, always a session today) as
`ResolvedWorkout`s and publishes them through the same `publishSeries(from:now:)` as
real data. The file is wrapped in `#if DEBUG`, so Release builds don't contain it.
Debug builds also accept `-ZoneScopeMode Day|Week|Trends` to open in a mode, and
`-trendGranularity Daily|Weekly` (the `@AppStorage` key) to pick the Trends chart, so
any screen can be captured with `simctl launch` and `simctl io screenshot`.

### Measuring the fetch (`Signposts.swift`)

The read path is instrumented with `OSSignposter` intervals — `Startup`,
`Fetch zone data`, `Workout metadata query`, `Heart-rate queries` (with a nested
`Heart-rate query` per workout), `Resting heart-rate query`, and `Recompute series` —
plus `Logger` summary lines with phase timings and workout/sample counts. All values are
logged `.public`, so Console shows real numbers. Lines that carry workout or sample counts
(the fetch summary and cache load/save) log at `.debug`, so they aren't persisted to the
system log: stream them live in Console with debug messages included. The startup lines
and cache errors stay at `.notice`; the cache errors log their description `.private`,
since it can include a file path.

`Load cache` and `Save cache` intervals cover the persistence layer. Read it all in
Console (filter subsystem `com.roedesigns.zonescope`) or with the **os_signpost**
instrument. Note the Simulator has no HealthKit data — a real device is required for a
meaningful measurement.

This quantified the cold-launch cost that motivated the persistent cache: **3.3 s across
573 serialized heart-rate queries** (~5.8 ms each), paid on every launch because
`workoutCache` was in-memory only. With the cache persisted, a launch should issue **0**
heart-rate queries.

### Zone calculation (`buildHistogram` → `zoneMinutes(maxHeartRate:restingHeartRate:)`)

Zone math is split in two so the expensive half can be cached. `buildHistogram` reduces
raw samples to per-hour BPM histograms (no HR parameters involved), and
`HourlyHeartRateHistogram.zoneMinutes(maxHeartRate:restingHeartRate:)` turns those into
zones on demand.

Given time-ordered heart-rate samples for one workout:

- Each sample "owns" the interval until the next sample's start (or the workout
  end for the last sample). That raw duration is **clamped to 5 minutes** to
  avoid a single stale sample inflating a zone across a gap.
- Those minutes are recorded against the sample's heart rate **rounded to a whole BPM**,
  in the clock hour the sample started in.
- Intensity is then computed with the **Heart Rate Reserve (Karvonen)** method:
  `pct = (hr − restingHR) / (maxHR − restingHR)`.
- The percentage is bucketed into five zones at boundaries **60% / 70% / 80% /
  90%** (Zone 1 `<60%` … Zone 5 `≥90%`).
- In the same pass, each sample's minutes are also added to the **clock hour** it
  started in, producing the workout's sample-accurate `hourlyZoneMinutes` map (the
  day card's hourly chart) at no extra query cost.

`ZoneChartView` mirrors these same boundaries via its `zoneLimit(for:)` lookup to
render the human-readable BPM range labels shown next to each zone, and renders
only the currently visible zones (see Zone display filter below).

### Zone display filter

Each of the five zones can be shown or hidden independently via per-zone toggles
in the toolbar `Menu`, plus a "Show All Zones" reset. The filter is:

- **Persisted** as `@AppStorage("zoneVisibility")` on `ContentView`. The stored
  type, `ZoneVisibility`, is `RawRepresentable` as an `Int` bitmask, so the whole
  visible set round-trips through a single `@AppStorage` key.
- **Invariant-guarded.** `ZoneVisibility` guarantees at least one zone is always
  visible: `setVisible(_:_:)` refuses to hide the last one, and the menu disables
  the sole remaining zone's toggle (`isLocked`) so the invalid state can't be
  reached. "Show All Zones" restores every zone and is disabled once
  `isAllVisible`.
- **Centralized and presentation-layer only.** `ContentView` derives the visible
  `[Zone]` list once (`Zone.all.filter { zoneVisibility.isVisible($0.number) }`)
  and passes it to the carousels and Trends chart, which are pure renderers with no
  filter knowledge. The visibility set never reaches `HealthKitManager`, the workout
  cache, or any HealthKit query — the domain layer always computes all five
  zones, so toggling re-renders from the already-computed data instantly with no
  data access.

Given the visible list, `ZoneChartView` renormalizes bar widths to the largest
*visible* zone and sums the "Total" over the visible zones only; the shared
`ZoneHistoryChart` draws only the visible segments (and legend entries) in every
bar.

### Refresh triggers

Data is refreshed on four occasions:

- **On appear** — `ContentView.task` calls `start()`, which activates and fetches
  when access already persisted.
- **On workout changes** — an `HKObserverQuery` fires `fetchAllZoneData()`
  whenever HealthKit reports new/changed workouts.
- **On foreground** — `onChange(of: scenePhase)` refetches when the app becomes
  active and `accessPhase == .ready`, as decided by
  `HealthKitManager.shouldRefreshOnForeground`: when the last fetch is more than 15
  minutes old (throttling), or on every return while there is no workout data yet,
  so access granted in Settings shows up as soon as the user comes back.
- **Check Again** — the button in `NoHealthDataView`.

Because both history series are recomputed from the cache and feed every mode,
switching the segmented `DisplayMode` picker (Day / Week / Trends), paging the
carousels, and toggling the Trends Daily/Weekly control are all instantaneous and
trigger no HealthKit access.

## Concurrency model

- The project sets `SWIFT_DEFAULT_ACTOR_ISOLATION = MainActor`, so types are
  main-actor-isolated by default; `HealthKitManager` is additionally annotated
  `@MainActor @Observable`.
- HealthKit's callback-based `HKSampleQuery` APIs are bridged to `async/await`
  with `withCheckedContinuation`, so the manager exposes only structured-
  concurrency methods. There is no GCD (`DispatchQueue`) usage.
- Because state is main-actor-isolated, SwiftUI observation and mutation are
  free of data races by construction. The observer query's completion handler
  hops back onto the main actor via a `Task`.

## Design notes, constraints, and trade-offs

- **Cached, not re-read.** The workout cache is persisted between launches
  (`WorkoutCacheStore`), so only genuinely new workouts are read from HealthKit. It
  stores HR-parameter-independent histograms specifically so a resting-HR drift — which
  happens most days — can't invalidate it; that was the trap that would have made a
  naive cache almost worthless. UI preferences (`zoneVisibility`, `trendGranularity`)
  remain in `@AppStorage`. The cache is derived data: deleting it costs one slow launch.
- **Whole-BPM resolution.** Histograms round heart rates to whole BPM, so a sample within
  0.5 BPM of a zone boundary may land either side. Immaterial against the `Int`-rounded
  boundaries already shown in the UI, and applied identically on both the fresh and
  cached paths so results never disagree.
- **Display-only filter.** The per-zone visibility filter changes only what is
  shown, never what is fetched or computed; the domain layer is unaware of it.
- **Fixed ~52-week query horizon.** Everything is derived from a single
  `historyStartDate` fetch (`historyWeeks = 52`), which bounds cost but also caps
  the weekly views (Week carousel and weekly Trends) at the last ~52 weeks and
  excludes anything older. The daily views (Day carousel and daily Trends) cover the
  same window from the same cached data — no separate fetch.
- **Calendar periods, not rolling windows.** The Day and Week carousels page over
  calendar days and calendar weeks (the pageable units from `dailyHistory` /
  `weeklyHistory`), so the current Week card is the partial calendar week — not a
  rolling last-7-days total. This replaced the earlier `TimePeriod`/`zoneData`
  rolling-window aggregates, which are gone.
- **Weeks start Monday.** All week bucketing, card titles, and the weekly chart use
  `Calendar.zoneScope` (`Calendar+ZoneScope.swift`) — the user's calendar with
  `firstWeekday = 2` — to match Apple's Fitness app. `ZoneHistoryChart` also injects
  it via `.environment(\.calendar, .zoneScope)` so Swift Charts bins weekly bars and
  places axis marks on the same Monday boundaries as the data.
- **HR-zone model is derived, not read.** ZoneScope computes zones itself from
  raw heart-rate samples rather than reading any zone data Apple/Watch may
  provide, which gives full control over the boundary definitions but ties
  accuracy to the max/resting HR estimates.
- **No error surfacing.** Failures in authorization or queries are swallowed
  (e.g., `accessPhase = .needsAuthorization`, empty results); there is no
  user-facing error state beyond the "unavailable"/"no data" empty states.
- **Read-only entitlement.** The entitlements request HealthKit read access only
  (`toShare: []`), matching the `NSHealthShareUsageDescription` string. The Info.plist
  also has `NSHealthUpdateUsageDescription`, saying the app never writes: App Store Connect
  rejects uploads of HealthKit apps without it, but iOS never shows it to a read-only app.

## Known gaps (from code review)

See `docs/code-reviews/2026-04-09.md` for the full report. Open items at that
time included several force-unwraps on `HKObjectType` lookups, `TimePeriod` and
`ZoneMinutes` living in `HealthKitManager.swift` rather than their own files,
hardcoded frame widths in `ZoneRowView`, and — most significant architecturally —
**no unit tests** despite several pure, testable units
(`calculateZoneMinutes`, the `ZoneMinutes` subscript, `TimePeriod.startDate`, and
the cache diff/invalidation logic).

Subsequent work cleared several of those items: the Zone 1 filter refactor fixed
the `Array(zones.enumerated())` violation and made the zone list a `static let`,
and the weekly-history work moved `ZoneMinutes` into its own file (resolving the
type-placement item); the carousel work then removed `TimePeriod` and `zoneData`
entirely. The force-unwraps on `HKObjectType` lookups, hardcoded frame widths in
`ZoneRowView` remain open. A test target now exists (`ZoneScopeTests`), but so far it
only covers `ZoneVisibility`. The pure logic added since —
`buildHistogram` and `HourlyHeartRateHistogram.zoneMinutes(maxHeartRate:restingHeartRate:)`,
the weekly/daily series bucketing (now covered by `HistorySeriesTests`), the
`ZoneMinutes` `+` operator, `ZoneVisibility` (bitmask round-trip and the
"at least one visible" invariant), `visibleTotal`, `zoneLimit(for:)`, `ZoneChartScale`,
and the carousel's leading-empty trim (now covered) — are the next candidates for
coverage.
