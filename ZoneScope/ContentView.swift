//
//  ContentView.swift
//  ZoneScope
//
//  Created by Stephen Roe on 3/12/26.
//

import SwiftUI

struct ContentView: View {
    @State private var healthKit = HealthKitManager()
    @State private var selectedMode: DisplayMode = .week
    @State private var showingAbout = false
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
                    DisplayModePicker(selection: $selectedMode)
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
                                switch selectedMode {
                                case .history:
                                    TrendsView(
                                        dailyHistory: healthKit.dailyHistory,
                                        weeklyHistory: healthKit.weeklyHistory,
                                        visibleZones: visibleZones,
                                        granularity: trendGranularity
                                    )
                                case .day:
                                    ZonePeriodCarousel(
                                        points: healthKit.dailyHistory,
                                        component: .day,
                                        maxHeartRate: healthKit.maxHeartRate,
                                        restingHeartRate: healthKit.restingHeartRate,
                                        visibleZones: visibleZones
                                    ) { day in
                                        ZoneBarChart(
                                            points: day.hours,
                                            visibleZones: visibleZones,
                                            component: .hour,
                                            averages: healthKit.hourlyAveragesByWeekday[
                                                Calendar.zoneScope.mondayFirstIndex(for: day.dayStart)
                                            ],
                                            upperBound: dailyChartUpperBound
                                        )
                                    }
                                case .week:
                                    ZonePeriodCarousel(
                                        points: healthKit.weeklyHistory,
                                        component: .weekOfYear,
                                        maxHeartRate: healthKit.maxHeartRate,
                                        restingHeartRate: healthKit.restingHeartRate,
                                        visibleZones: visibleZones
                                    ) { week in
                                        ZoneBarChart(
                                            points: week.days,
                                            visibleZones: visibleZones,
                                            component: .day,
                                            averages: healthKit.weekdayAverages,
                                            upperBound: weeklyChartUpperBound
                                        )
                                    }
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
                        DisplayModePicker(selection: $selectedMode)
                            .fixedSize()
                    }
                    if isShowingTrends {
                        ToolbarItem(placement: .topBarTrailing) {
                            TrendGranularityPicker(selection: $trendGranularity)
                                .fixedSize()
                        }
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
                guard newPhase == .active, healthKit.accessPhase == .ready else { return }
                if HealthKitManager.shouldRefreshOnForeground(
                    lastFetchDate: healthKit.lastFetchDate,
                    hasWorkoutData: healthKit.hasWorkoutData,
                    now: .now
                ) {
                    Task { await healthKit.fetchAllZoneData() }
                }
            }
            .task {
                await healthKit.start()
            }
        }
    }
}

#Preview {
    ContentView()
}
