//
//  ZoneHistoryChart.swift
//  ZoneScope
//
//  Created by Stephen Roe on 3/12/26.
//

import SwiftUI
import Charts

/// The trends histogram: stacked zone minutes over time, one bar per `component`
/// (day or week). Shared by both granularities so their bars are the same width.
///
/// Scrolling stays smooth because nothing the chart body depends on changes while
/// scrolling: the scroll position lives in a non-observed `TrendScrollAnchor`, and the
/// axis-label decisions are precomputed (`TrendAxisLabels`). The body is rebuilt only
/// when the data, the zones or the bar count change.
struct ZoneHistoryChart<Point: ZoneHistoryPoint>: View {
    let points: [Point]
    /// The calendar unit each bar spans — `.day` or `.weekOfYear`.
    let component: Calendar.Component
    let visibleZones: [Zone]
    /// The selected bar's start, set by tapping a bar; tapping it again, or past either
    /// end of the series, clears it. Changing it rebuilds the chart once, not per frame.
    @Binding var selection: Date?
    /// Whether the selected bar shows its breakdown on the chart (iPhone). iPad shows
    /// it in an inspector instead, so the chart only marks the bar.
    let showsCallout: Bool

    /// Built once per chart rather than per axis mark: `Calendar.zoneScope` is computed.
    private let calendar: Calendar

    /// The leading-edge date. Charts writes it as the user scrolls; the chart reads it
    /// when created, including after a bar-count change (see `updateWidth`).
    @State private var scroll: TrendScrollAnchor

    @State private var chartWidth: CGFloat = 0

    /// The callout's measured size, for working out its frame when tapped (see
    /// `TrendCalloutFrame`).
    @State private var calloutFrame = TrendCalloutFrame()

    init(
        points: [Point],
        component: Calendar.Component,
        visibleZones: [Zone],
        selection: Binding<Date?> = .constant(nil),
        showsCallout: Bool = false
    ) {
        self.points = points
        self.component = component
        self.visibleZones = visibleZones
        _selection = selection
        self.showsCallout = showsCallout
        let calendar = Calendar.zoneScope
        self.calendar = calendar
        let start = Self.bounds(of: points).map {
            TrendBars(component: component, bounds: $0, calendar: calendar)
                .start(endingAt: $0.upperBound, bars: TrendWindow.minimumBars)
        }
        _scroll = State(initialValue: TrendScrollAnchor(start: start ?? Date()))
    }

    /// Number of bars shown at once before scrolling is required: more on wider
    /// screens (see `TrendWindow`). The same for both granularities at a given width,
    /// so daily and weekly bars render at an identical width.
    private var visibleBars: Int {
        TrendWindow.visibleBars(forWidth: chartWidth, component: component)
    }

    /// Approximate width a two-line date label ("Mar" / "10") needs to avoid overlap.
    private let minLabelWidth: CGFloat = 30

    /// Seconds spanned by one bar, used to size the scrollable visible domain.
    private var secondsPerBar: TimeInterval {
        component == .weekOfYear ? 7 * 24 * 3600 : 24 * 3600
    }

    /// Label every Nth bar so dated labels never overlap at the current width.
    private var labelStride: Int {
        guard chartWidth > 0 else { return 1 }
        let maxLabels = max(2, Int(chartWidth / minLabelWidth))
        return max(1, Int((Double(visibleBars) / Double(maxLabels)).rounded(.up)))
    }

    /// The first and last bar starts.
    private static func bounds(of points: [Point]) -> ClosedRange<Date>? {
        guard let first = points.first?.date, let last = points.last?.date, first <= last else { return nil }
        return first...last
    }

    /// The whole x-axis: from the first bar's start to the end of the last bar. Set
    /// explicitly because empty bars draw no marks, so the data alone would end the
    /// axis at the last bar with minutes (e.g. yesterday, before today's workout).
    private var xDomain: ClosedRange<Date> {
        guard let bounds = Self.bounds(of: points),
              let end = calendar.date(byAdding: component, value: 1, to: bounds.upperBound) else {
            return Date()...Date()
        }
        return bounds.lowerBound...end
    }

    /// The visible window's length in seconds: `visibleBars` calendar bars from the
    /// anchor, so a window across a DST change still spans whole bars.
    ///
    /// Scrolling is deliberately not snapped to bars: Swift Charts' date-based
    /// `valueAligned` snapping sometimes opened a window that crossed a DST change one
    /// bar early. Rotation stays exact without it, because `TrendWindow` rounds to the
    /// nearest whole bar.
    private var visibleLength: TimeInterval {
        let start = scroll.start
        guard let end = calendar.date(byAdding: component, value: visibleBars, to: start) else {
            return TimeInterval(visibleBars) * secondsPerBar
        }
        return end.timeIntervalSince(start)
    }

    /// The bar series, for placing the window and resolving taps.
    private var bars: TrendBars? {
        Self.bounds(of: points).map { TrendBars(component: component, bounds: $0, calendar: calendar) }
    }

    /// The selected bar, if it is one of this chart's bars.
    private var selectedPoint: Point? {
        guard let selection else { return nil }
        return points.first { $0.date == selection }
    }

    /// The callout sits beside the selected bar, on the side toward the middle of the
    /// visible window, so it doesn't run off the chart's edge. Read when the selection
    /// changes; the chart isn't rebuilt while scrolling.
    private func calloutIsLeading(for date: Date) -> Bool {
        let middle = calendar.date(byAdding: component, value: visibleBars / 2, to: scroll.start) ?? scroll.start
        return date >= middle
    }

    /// Selects the tapped bar, or clears the selection when the tap is on the selected
    /// bar or past either end of the series.
    private func select(at date: Date) {
        let bar = bars?.bar(containing: date)
        selection = bar == selection ? nil : bar
    }

    /// Before a new width takes effect, moves the scroll anchor so the right edge stays
    /// put if the bar count changes. Done here, synchronously, so the chart recreated
    /// for the new count (`.id(visibleBars)`) opens at the right place.
    private func updateWidth(_ width: CGFloat) {
        let oldBars = visibleBars
        let newBars = TrendWindow.visibleBars(forWidth: width, component: component)
        guard let bars else {
            chartWidth = width
            return
        }
        let bounds = bars.bounds
        if chartWidth == 0 {
            // First measurement: the user hasn't scrolled yet, so open on the newest
            // bars. (Charts may have written a stray position while laid out at zero
            // width, so the anchor can't be trusted here.)
            scroll.start = bars.start(endingAt: bounds.upperBound, bars: newBars)
            // A selection kept across a re-created chart (an iPad window resized
            // across the iPhone layout) stays in view.
            if let selection {
                scroll.start = bars.start(scroll.start, revealing: selection, bars: newBars)
            }
        } else if newBars != oldBars {
            scroll.start = bars.start(keepingEndOf: scroll.start, from: oldBars, to: newBars)
            // Opening the inspector narrows the chart: keep the selected bar in view.
            if let selection {
                scroll.start = bars.start(scroll.start, revealing: selection, bars: newBars)
            }
        }
        chartWidth = width
    }

    var body: some View {
        let labels = TrendAxisLabels(
            barStarts: points.map(\.date), component: component, stride: labelStride, calendar: calendar
        )
        let scroll = scroll
        let selected = selectedPoint
        // Decided once per body, like the callout's placement: the tap gesture below
        // captures the same value, so scrolling can't make it disagree with the drawing.
        let calloutLeading = selected.map { calloutIsLeading(for: $0.date) } ?? false
        let callout = calloutFrame
        Chart {
            // The selection band, declared first so it sits behind the bars.
            if let selected, let end = calendar.date(byAdding: component, value: 1, to: selected.date) {
                RectangleMark(xStart: .value("Date", selected.date), xEnd: .value("Date", end))
                    .foregroundStyle(Color.primary.opacity(0.08))
            }
            ForEach(points) { point in
                TrendBarMarks(point: point, component: component, visibleZones: visibleZones, calendar: calendar)
            }
            // The callout, on a clear copy of the band declared after the bars: an
            // annotation draws with its mark, so on the band itself later bars covered it.
            if showsCallout, let selected,
               let end = calendar.date(byAdding: component, value: 1, to: selected.date) {
                RectangleMark(xStart: .value("Date", selected.date), xEnd: .value("Date", end))
                    .foregroundStyle(.clear)
                    .accessibilityHidden(true)
                    // An explicit spacing and no overflow resolution, so the callout is
                    // exactly where `TrendCalloutFrame` works it out to be.
                    .annotation(
                        position: calloutLeading ? .leading : .trailing,
                        alignment: .top,
                        spacing: TrendCalloutFrame.spacing,
                        overflowResolution: .init(x: .disabled, y: .disabled)
                    ) {
                        TrendCallout(
                            title: PeriodTitle.string(for: selected.date, component: component, calendar: calendar),
                            zoneMinutes: selected.zoneMinutes,
                            visibleZones: visibleZones
                        ) {
                            self.selection = nil
                        }
                        // Only the size: Charts lays annotations out apart from the chart,
                        // so their measured position isn't where they appear.
                        .onGeometryChange(for: CGSize.self) { $0.size } action: { size in
                            callout.size = size
                        }
                    }
            }
        }
        .chartForegroundStyleScale(
            domain: visibleZones.map(\.name),
            range: visibleZones.map(\.color)
        )
        .chartXScale(domain: xDomain)
        .chartXVisibleDomain(length: visibleLength)
        .chartScrollableAxes(.horizontal)
        .chartScrollPosition(x: Binding(get: { scroll.start }, set: { scroll.start = $0 }))
        // A tap, not a drag, so horizontal scrolling still works. Charts doesn't deliver
        // touches to the callout, so this gesture also gets taps on it: one inside the
        // callout's worked-out frame closes it instead of selecting the bar underneath.
        .chartGesture { proxy in
            SpatialTapGesture().onEnded { value in
                if showsCallout, let selected,
                   let end = calendar.date(byAdding: component, value: 1, to: selected.date),
                   let bandStart = proxy.position(forX: selected.date),
                   let bandEnd = proxy.position(forX: end),
                   let plotBottom = proxy.position(forY: 0.0),
                   let frame = callout.frame(
                       band: bandStart...max(bandStart, bandEnd),
                       isLeading: calloutLeading,
                       top: plotBottom - proxy.plotAreaSize.height
                   ),
                   frame.contains(value.location) {
                    selection = nil
                    return
                }
                if let date: Date = proxy.value(atX: value.location.x) {
                    select(at: date)
                }
            }
        }
        .chartXAxis {
            AxisMarks(values: .stride(by: component, calendar: calendar)) { value in
                AxisGridLine()
                if let date = value.as(Date.self), let label = labels.label(for: date) {
                    AxisValueLabel(centered: true) {
                        VStack(spacing: 0) {
                            Text(date, format: .dateTime.month(.abbreviated))
                                .foregroundStyle(.primary)
                                .bold()
                                .opacity(label.showsMonth ? 1 : 0)
                            Text(date, format: .dateTime.day())
                        }
                    }
                }
            }
        }
        // A new bar count recreates the chart, which then reads the scroll anchor. So
        // does the first measurement: a chart first laid out at zero width keeps a
        // slightly wrong position, even when the bar count stays at the minimum.
        .id(chartWidth > 0 ? visibleBars : 0)
        .onGeometryChange(for: CGFloat.self) { $0.size.width } action: { updateWidth($0) }
        // Monday-first, like the data. Charts doesn't use this environment calendar to
        // bin `unit:` bars or place `stride` axis marks (it uses the system calendar,
        // Sunday-first in many regions), so those are given `calendar` explicitly too;
        // without it weekly bars sat a day left of their slot and selection band.
        .environment(\.calendar, calendar)
        .padding(.horizontal)
    }
}

/// One bar's stacked zone segments. Empty segments draw nothing, so they get no marks.
private struct TrendBarMarks<Point: ZoneHistoryPoint>: ChartContent {
    let point: Point
    let component: Calendar.Component
    let visibleZones: [Zone]
    /// Bins the bar into its Monday-first week, matching the selection band and taps.
    let calendar: Calendar

    var body: some ChartContent {
        ForEach(visibleZones) { zone in
            let minutes = point.zoneMinutes[zone.number]
            if minutes > 0 {
                BarMark(
                    x: .value("Date", point.date, unit: component, calendar: calendar),
                    y: .value("Minutes", minutes)
                )
                .foregroundStyle(by: .value("Zone", zone.name))
            }
        }
    }
}

#Preview("Daily") {
    ZoneHistoryChart(points: DailyZoneData.samples, component: .day, visibleZones: Zone.all)
        .frame(height: 320)
}

#Preview("Weekly") {
    ZoneHistoryChart(points: WeeklyZoneData.samples, component: .weekOfYear, visibleZones: Zone.all)
        .frame(height: 320)
}

#Preview("Callout") {
    @Previewable @State var selection: Date? = DailyZoneData.samples[DailyZoneData.samples.count - 6].date
    ZoneHistoryChart(
        points: DailyZoneData.samples, component: .day, visibleZones: Zone.all,
        selection: $selection, showsCallout: true
    )
    .frame(height: 320)
}

#Preview("Subset of zones") {
    ZoneHistoryChart(
        points: WeeklyZoneData.samples,
        component: .weekOfYear,
        visibleZones: Zone.all.filter { $0.number != 1 && $0.number != 3 }
    )
    .frame(height: 320)
}

private extension DailyZoneData {
    /// Ninety days of varied sample data for previews, with some rest days mixed in.
    static var samples: [DailyZoneData] {
        let calendar = Calendar.current
        let today = calendar.startOfDay(for: Date())
        return (0..<90).reversed().map { offset in
            let start = calendar.date(byAdding: .day, value: -offset, to: today) ?? today
            // Roughly every third day is a rest day with no zone minutes.
            let minutes: ZoneMinutes = offset % 3 == 0
                ? ZoneMinutes()
                : {
                    let scale = Double((offset % 5) + 1)
                    return ZoneMinutes(
                        zone1: 20 + scale * 5,
                        zone2: 15 + scale * 4,
                        zone3: 10 + scale * 3,
                        zone4: 6 + scale * 2,
                        zone5: 3 + scale
                    )
                }()
            return DailyZoneData(dayStart: start, zoneMinutes: minutes)
        }
    }
}

private extension WeeklyZoneData {
    /// Twelve weeks of varied sample data for previews.
    static var samples: [WeeklyZoneData] {
        let calendar = Calendar.current
        let now = Date()
        return (0..<12).reversed().map { offset in
            let start = calendar.date(byAdding: .weekOfYear, value: -offset, to: now) ?? now
            let scale = Double((offset % 4) + 1)
            return WeeklyZoneData(
                weekStart: calendar.dateInterval(of: .weekOfYear, for: start)?.start ?? start,
                zoneMinutes: ZoneMinutes(
                    zone1: 120 + scale * 20,
                    zone2: 60 + scale * 15,
                    zone3: 40 + scale * 8,
                    zone4: 20 + scale * 5,
                    zone5: 8 + scale * 2
                )
            )
        }
    }
}
