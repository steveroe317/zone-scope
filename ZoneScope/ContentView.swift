//
//  ContentView.swift
//  ZoneScope
//
//  Created by Stephen Roe on 3/12/26.
//

import SwiftUI

struct ContentView: View {
    @State private var healthKit = HealthKitManager()
    @State private var selectedMode: DisplayMode = .launchMode
    @State private var showingAbout = false
    /// The day shared by the Day and Week carousels, so tapping a day in a week card,
    /// swiping either carousel, or switching modes keeps the user's place. Read through
    /// `daySelection`, which clamps it to the days that have cards. `nil` means "today"
    /// and follows the date, so an app left open overnight still opens on today.
    @State private var selectedDay: Date?
    @AppStorage("zoneVisibility") private var zoneVisibility = ZoneVisibility.all
    @AppStorage("trendGranularity") private var trendGranularity = TrendGranularity.weekly
    @Environment(\.scenePhase) private var scenePhase
    @Environment(\.horizontalSizeClass) private var horizontalSizeClass
    @Environment(\.verticalSizeClass) private var verticalSizeClass

    /// The overall layout: iPhone-style, or the iPad layout when the window is regular
    /// in both dimensions.
    private var layout: ZoneLayout {
        ZoneLayout(horizontal: horizontalSizeClass, vertical: verticalSizeClass)
    }

    private var visibleZones: [Zone] {
        Zone.all.filter { zoneVisibility.isVisible($0.number) }
    }

    /// One y-axis bound for every week card's chart, so paging the carousel doesn't
    /// rescale it. Averages are folded in defensively — they sit below the data max in
    /// practice, but the averaging window and the retained history don't align exactly.
    private var weeklyChartUpperBound: Double {
        ZoneChartScale.upperBound(
            over: healthKit.weeklyHistory.flatMap(\.days).map(\.zoneMinutes) + healthKit.weekdayAverages,
            visibleZones: visibleZones
        )
    }

    /// The same shared bound for every day card's hourly chart.
    private var dailyChartUpperBound: Double {
        ZoneChartScale.upperBound(
            over: healthKit.dailyHistory.flatMap(\.hours).map(\.zoneMinutes)
                + healthKit.hourlyAveragesByWeekday.flatMap { $0 },
            visibleZones: visibleZones
        )
    }

    /// Whether there is anything to render yet. The persisted cache usually satisfies
    /// this immediately, so a launch paints charts instead of a spinner, and background
    /// refreshes update in place rather than covering the screen again.
    private var isDataReady: Bool {
        healthKit.hasData || !(healthKit.isLoading || healthKit.lastFetchDate == nil)
    }

    /// Whether the Trends charts are currently on screen — gates the bottom
    /// granularity control so it appears only alongside them.
    private var isShowingTrends: Bool {
        selectedMode == .history && healthKit.accessPhase == .ready && isDataReady
            && healthKit.hasWorkoutData
    }

    /// The shared day, clamped to the current data. `nil` until there is a daily series.
    private var daySelection: DaySelection? {
        DaySelection.bounds(for: healthKit.dailyHistory).map { DaySelection(day: selectedDay ?? .now, bounds: $0) }
    }

    private func updateDaySelection(_ change: (inout DaySelection) -> Void) {
        guard var selection = daySelection else { return }
        change(&selection)
        selectedDay = selection.day == selection.bounds.upperBound ? nil : selection.day
    }

    /// The Day carousel's position: the selected day.
    private var dayCarouselSelection: Binding<Date?> {
        Binding(
            get: { daySelection?.day },
            set: { day in
                if let day { updateDaySelection { $0.select(day) } }
            }
        )
    }

    /// The Week carousel's position: the selected day's week. Swiping to another week
    /// selects the same weekday there.
    private var weekCarouselSelection: Binding<Date?> {
        Binding(
            get: { daySelection?.weekStart },
            set: { weekStart in
                if let weekStart { updateDaySelection { $0.selectWeek(startingOn: weekStart) } }
            }
        )
    }

    /// A tap on a day in the Overview's week chart: select it in place, which pages the
    /// Overview's day card there.
    private func selectDayInPlace(_ day: Date) {
        guard daySelection?.canSelect(day) == true else { return }
        updateDaySelection { $0.select(day) }
    }

    /// A tap on a day in a week card's chart (iPhone): open that day in Day mode.
    private func showDay(_ day: Date) {
        guard daySelection?.canSelect(day) == true else { return }
        updateDaySelection { $0.select(day) }
        selectedMode = .day
    }

    /// Debug builds launched with `-ZoneScopeSampleData` show made-up data instead of
    /// reading HealthKit, so layouts can be checked in the Simulator.
    private var usesSampleData: Bool {
        #if DEBUG
        HealthKitManager.isUsingSampleData
        #else
        false
        #endif
    }

    private func visibilityBinding(for number: Int) -> Binding<Bool> {
        Binding(
            get: { zoneVisibility.isVisible(number) },
            set: { zoneVisibility.setVisible(number, $0) }
        )
    }

    var body: some View {
        NavigationStack {
            VStack(spacing: 16) {
                if layout == .compact {
                    DisplayModePicker(selection: $selectedMode, layout: layout)
                        .padding(.horizontal)
                }

                Group {
                    if !healthKit.isHealthKitAvailable {
                        ContentUnavailableView(
                            "HealthKit Unavailable",
                            systemImage: "heart.slash",
                            description: Text("HealthKit is not available on this device.")
                        )
                    } else {
                        switch healthKit.accessPhase {
                        case .determining:
                            ProgressView()
                        case .needsAuthorization:
                            AuthPromptView {
                                Task { await healthKit.requestAuthorization() }
                            }
                        case .ready:
                            if !isDataReady {
                                ProgressView("Loading zone data…")
                            } else if !healthKit.hasWorkoutData {
                                NoHealthDataView(isRefreshing: healthKit.isLoading) {
                                    Task { await healthKit.fetchAllZoneData() }
                                }
                            } else {
                                switch selectedMode.resolved(for: layout) {
                                case .history:
                                    TrendsView(
                                        dailyHistory: healthKit.dailyHistory,
                                        weeklyHistory: healthKit.weeklyHistory,
                                        visibleZones: visibleZones,
                                        granularity: trendGranularity,
                                        layout: layout,
                                        maxHeartRate: healthKit.maxHeartRate,
                                        restingHeartRate: healthKit.restingHeartRate
                                    )
                                case .day:
                                    DayCarousel(
                                        days: healthKit.dailyHistory,
                                        maxHeartRate: healthKit.maxHeartRate,
                                        restingHeartRate: healthKit.restingHeartRate,
                                        visibleZones: visibleZones,
                                        hourlyAveragesByWeekday: healthKit.hourlyAveragesByWeekday,
                                        upperBound: dailyChartUpperBound,
                                        selection: dayCarouselSelection
                                    )
                                case .week where layout == .regular:
                                    OverviewView {
                                        WeekCarousel(
                                            weeks: healthKit.weeklyHistory,
                                            maxHeartRate: healthKit.maxHeartRate,
                                            restingHeartRate: healthKit.restingHeartRate,
                                            visibleZones: visibleZones,
                                            weekdayAverages: healthKit.weekdayAverages,
                                            upperBound: weeklyChartUpperBound,
                                            selection: weekCarouselSelection,
                                            highlightedDay: daySelection?.day,
                                            showsPagingButtons: true,
                                            onSelectDay: selectDayInPlace
                                        )
                                    } day: {
                                        DayCarousel(
                                            days: healthKit.dailyHistory,
                                            maxHeartRate: healthKit.maxHeartRate,
                                            restingHeartRate: healthKit.restingHeartRate,
                                            visibleZones: visibleZones,
                                            hourlyAveragesByWeekday: healthKit.hourlyAveragesByWeekday,
                                            upperBound: dailyChartUpperBound,
                                            selection: dayCarouselSelection,
                                            showsPagingButtons: true
                                        )
                                    }
                                case .week:
                                    WeekCarousel(
                                        weeks: healthKit.weeklyHistory,
                                        maxHeartRate: healthKit.maxHeartRate,
                                        restingHeartRate: healthKit.restingHeartRate,
                                        visibleZones: visibleZones,
                                        weekdayAverages: healthKit.weekdayAverages,
                                        upperBound: weeklyChartUpperBound,
                                        selection: weekCarouselSelection,
                                        onSelectDay: showDay
                                    )
                                }
                            }
                        }
                    }
                }
                .frame(maxWidth: .infinity, maxHeight: .infinity)
            }
            .safeAreaInset(edge: .bottom) {
                if isShowingTrends && layout == .compact {
                    TrendGranularityPicker(selection: $trendGranularity)
                        .padding(.horizontal)
                    .padding(.top, 8)
                }
            }
            .navigationTitle("ZoneScope")
            .navigationBarTitleDisplayMode(.inline)
            .sheet(isPresented: $showingAbout) {
                AboutView()
            }
            .toolbar {
                ToolbarItem(placement: .topBarLeading) {
                    Button("About", systemImage: "info.circle") {
                        showingAbout = true
                    }
                }
                if layout == .regular {
                    ToolbarItem(placement: .principal) {
                        DisplayModePicker(selection: $selectedMode, layout: layout)
                            .fixedSize()
                    }
                    if isShowingTrends {
                        // The segmented picker draws its own capsule, so it opts out of
                        // the toolbar's shared glass background (two capsules otherwise),
                        // and a spacer keeps the zones menu in a group of its own.
                        ToolbarItem(placement: .topBarTrailing) {
                            TrendGranularityPicker(selection: $trendGranularity)
                                .fixedSize()
                        }
                        .sharedBackgroundVisibility(.hidden)
                        ToolbarSpacer(.fixed, placement: .topBarTrailing)
                    }
                }
                if healthKit.accessPhase == .ready {
                    ToolbarItem(placement: .topBarTrailing) {
                        Menu {
                            ForEach(Zone.all) { zone in
                                Toggle(isOn: visibilityBinding(for: zone.number)) {
                                    Text("Zone \(zone.number) · \(zone.name)")
                                }
                                .disabled(zoneVisibility.isLocked(zone.number))
                            }
                            Divider()
                            Button("Show All Zones", systemImage: "arrow.counterclockwise") {
                                zoneVisibility = .all
                            }
                            .disabled(zoneVisibility.isAllVisible)
                        } label: {
                            Label("Zones", systemImage: "slider.horizontal.3")
                        }
                        .menuActionDismissBehavior(.disabled)
                    }
                }
            }
            .onChange(of: scenePhase) { _, newPhase in
                guard newPhase == .active, healthKit.accessPhase == .ready, !usesSampleData else { return }
                if HealthKitManager.shouldRefreshOnForeground(
                    lastFetchDate: healthKit.lastFetchDate,
                    hasWorkoutData: healthKit.hasWorkoutData,
                    now: .now
                ) {
                    Task { await healthKit.fetchAllZoneData() }
                }
            }
            .task {
                if usesSampleData {
                    #if DEBUG
                    healthKit.loadSampleData()
                    #endif
                } else {
                    await healthKit.start()
                }
            }
        }
    }
}

#Preview {
    ContentView()
}
