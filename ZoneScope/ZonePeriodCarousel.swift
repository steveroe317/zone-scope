//
//  ZonePeriodCarousel.swift
//  ZoneScope
//
//  Created by Stephen Roe on 3/12/26.
//

import SwiftUI

/// A horizontally paged carousel of `ZonePeriodCard`s — one card per day or week —
/// so the user can swipe back through previous periods. Generic over the period
/// type and driven by the shared history series, so the Day and Week modes reuse it.
///
/// The card itself stays still: its background, title and previous/next buttons
/// (`ZonePeriodHeader`) don't move, and only the pages' contents slide inside it. Fast
/// flicks of bright titles and chevrons otherwise strobe (see `ZonePeriodHeader`).
///
/// The visible range starts at the first period that has data (or the current period
/// if none), trimming leading empty periods; the Day carousel moves that start back to
/// the Monday of its week. The carousel opens on the current period and swipes back
/// in time.
struct ZonePeriodCarousel<Point: ZoneHistoryPoint, Detail: View>: View {
    /// The full contiguous history, oldest → newest, current period last.
    let points: [Point]
    let component: Calendar.Component
    let maxHeartRate: Double
    let restingHeartRate: Double
    let visibleZones: [Zone]
    /// An optional secondary view for each card (e.g. the week's day chart); `EmptyView`
    /// for the Day carousel.
    private let detail: (Point) -> Detail
    /// The period on screen, by its start date. The carousel opens on it and writes back
    /// as the user swipes; setting it from outside pages there. `nil` (or an unbound
    /// carousel) opens on the current period.
    private let selection: Binding<Date?>?

    /// Whether cards show previous/next buttons (the iPad Overview).
    private let showsPagingButtons: Bool

    @State private var scrollPosition: ScrollPosition

    init(
        points: [Point],
        component: Calendar.Component,
        maxHeartRate: Double,
        restingHeartRate: Double,
        visibleZones: [Zone],
        selection: Binding<Date?>? = nil,
        showsPagingButtons: Bool = false,
        @ViewBuilder detail: @escaping (Point) -> Detail
    ) {
        self.showsPagingButtons = showsPagingButtons
        self.points = points
        self.component = component
        self.maxHeartRate = maxHeartRate
        self.restingHeartRate = restingHeartRate
        self.visibleZones = visibleZones
        self.selection = selection
        self.detail = detail
        // Set before the first layout, so the carousel opens on the selection without a
        // visible jump from the trailing anchor.
        if let initial = selection?.wrappedValue {
            _scrollPosition = State(initialValue: ScrollPosition(id: initial))
        } else {
            _scrollPosition = State(initialValue: ScrollPosition(idType: Date.self))
        }
    }

    /// The cards to show: from the first period with data (or the current period if
    /// there is no data anywhere) through the current period. Day cards start on the
    /// Monday of the first week with data, matching the first week card's chart.
    private var cards: ArraySlice<Point> {
        points.trimmedToFirstData(alignedTo: component == .day ? .weekOfYear : nil)
    }

    /// The previous/next actions for the card at `index`, or `nil` when the carousel
    /// shows no buttons.
    private func paging(at index: Int, in cards: ArraySlice<Point>) -> CardPaging? {
        guard showsPagingButtons else { return nil }
        let previous = index > cards.startIndex ? cards[index - 1].date : nil
        let next = index < cards.endIndex - 1 ? cards[index + 1].date : nil
        return CardPaging(
            previous: previous.map { date in { withAnimation { scrollPosition.scrollTo(id: date) } } },
            next: next.map { date in { withAnimation { scrollPosition.scrollTo(id: date) } } }
        )
    }

    var body: some View {
        let currentID = points.last?.id
        let cards = cards
        let shownIndex = cards.shownIndex(
            viewID: scrollPosition.viewID(type: Date.self),
            selection: selection?.wrappedValue
        )
        VStack(alignment: .leading, spacing: 12) {
            if let shownIndex {
                ZonePeriodHeader(
                    title: PeriodTitle.string(for: cards[shownIndex].date, component: component),
                    component: component,
                    paging: paging(at: shownIndex, in: cards)
                )
                .padding([.horizontal, .top])
            }
            ScrollView(.horizontal) {
                LazyHStack(spacing: 0) {
                    ForEach(cards) { point in
                        ZonePeriodCard(
                            point: point,
                            component: component,
                            isCurrent: point.id == currentID,
                            maxHeartRate: maxHeartRate,
                            restingHeartRate: restingHeartRate,
                            visibleZones: visibleZones,
                            detail: detail
                        )
                        // Inset inside the full-width page, so the contents slide out
                        // at the card's edge rather than inside its padding.
                        .padding(.horizontal)
                        .containerRelativeFrame(.horizontal)
                        .id(point.date)
                    }
                }
                .scrollTargetLayout()
            }
            .scrollTargetBehavior(.viewAligned)
            .scrollIndicators(.hidden)
            .defaultScrollAnchor(.trailing)
            .scrollPosition($scrollPosition)
            .padding(.bottom)
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .top)
        .background(.regularMaterial, in: .rect(cornerRadius: 16))
        .clipShape(.rect(cornerRadius: 16))
        .padding(.horizontal)
        .padding(.bottom)
        .onChange(of: scrollPosition.viewID(type: Date.self)) { _, shown in
            // The user swiped to a new card.
            if let shown, shown != selection?.wrappedValue {
                selection?.wrappedValue = shown
            }
        }
        .onChange(of: selection?.wrappedValue) { _, selected in
            // Selected from outside (e.g. a tap in the week chart): page there.
            if let selected, selected != scrollPosition.viewID(type: Date.self) {
                scrollPosition.scrollTo(id: selected)
            }
        }
    }
}

extension ZonePeriodCarousel where Detail == EmptyView {
    /// A carousel whose cards have no secondary view (the summary alone) — used by the
    /// Day carousel.
    init(
        points: [Point],
        component: Calendar.Component,
        maxHeartRate: Double,
        restingHeartRate: Double,
        visibleZones: [Zone],
        selection: Binding<Date?>? = nil
    ) {
        self.init(
            points: points,
            component: component,
            maxHeartRate: maxHeartRate,
            restingHeartRate: restingHeartRate,
            visibleZones: visibleZones,
            selection: selection,
            detail: { _ in EmptyView() }
        )
    }
}

#Preview("Week carousel") {
    let calendar = Calendar.current
    let thisWeek = calendar.dateInterval(of: .weekOfYear, for: .now)?.start ?? .now
    let weeks: [WeeklyZoneData] = (0..<6).reversed().map { offset in
        let start = calendar.date(byAdding: .weekOfYear, value: -offset, to: thisWeek) ?? thisWeek
        // Leave one interior week empty to show a "Rest Week" card.
        let minutes = offset == 2
            ? ZoneMinutes()
            : ZoneMinutes(zone1: Double(60 + offset * 10), zone2: 40, zone3: 25, zone4: 12, zone5: 5)
        return WeeklyZoneData(weekStart: start, zoneMinutes: minutes)
    }
    return ZonePeriodCarousel(
        points: weeks,
        component: .weekOfYear,
        maxHeartRate: 190,
        restingHeartRate: 60,
        visibleZones: Zone.all
    )
}
