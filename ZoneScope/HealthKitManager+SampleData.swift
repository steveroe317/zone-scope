//
//  HealthKitManager+SampleData.swift
//  ZoneScope
//

#if DEBUG
import Foundation

/// A year of made-up workouts for checking layouts in the Simulator, which has no
/// HealthKit data. Debug builds only; enabled by launching with `-ZoneScopeSampleData`
/// (Scheme > Run > Arguments, or `simctl launch … -ZoneScopeSampleData`). It goes
/// through the same series building as real data, and never touches HealthKit.
extension HealthKitManager {
    static let sampleDataArgument = "-ZoneScopeSampleData"

    static var isUsingSampleData: Bool {
        ProcessInfo.processInfo.arguments.contains(sampleDataArgument)
    }

    func loadSampleData(now: Date = Date()) {
        publishSeries(from: Self.sampleWorkouts(now: now, calendar: .zoneScope), now: now)
        accessPhase = .ready
    }

    /// Deterministic workouts: most days have a morning or evening session (some both),
    /// roughly two rest days a week, and volume that builds over the year. Today gets a
    /// morning session so the current day and week always have data.
    static func sampleWorkouts(now: Date, calendar: Calendar) -> [ResolvedWorkout] {
        var generator = SampleRandom(seed: 42)
        let today = calendar.startOfDay(for: now)
        let start = historyStartDate(now: now, calendar: calendar)
        let dayCount = calendar.dateComponents([.day], from: start, to: today).day ?? 0

        var workouts: [ResolvedWorkout] = []
        for offset in 0...dayCount {
            guard let day = calendar.date(byAdding: .day, value: offset, to: start) else { continue }
            let isToday = day == today
            // Volume ramps from 60% to 100% across the year.
            let build = 0.6 + 0.4 * Double(offset) / Double(max(dayCount, 1))
            let roll = generator.next()
            if isToday || roll < 0.55 {
                workouts.append(sampleWorkout(on: day, hour: 7, build: build, calendar: calendar, generator: &generator))
            }
            if !isToday && roll > 0.4 && roll < 0.75 {
                workouts.append(sampleWorkout(on: day, hour: 18, build: build, calendar: calendar, generator: &generator))
            }
        }
        // Everything is on or before today; today's 7 AM session is kept even before 7 AM
        // so the current day and week always have data.
        return workouts
    }

    private static func sampleWorkout(
        on day: Date,
        hour: Int,
        build: Double,
        calendar: Calendar,
        generator: inout SampleRandom
    ) -> ResolvedWorkout {
        let startDate = calendar.date(byAdding: .hour, value: hour, to: day) ?? day
        let intensity = generator.next()
        let duration = (25 + 50 * generator.next()) * build
        // Easy sessions sit in zones 1–2; hard ones push into 3–5.
        let shares: [Double] = intensity < 0.6
            ? [0.35, 0.5, 0.12, 0.03, 0]
            : [0.15, 0.3, 0.3, 0.17, 0.08]
        let total = ZoneMinutes(
            zone1: duration * shares[0],
            zone2: duration * shares[1],
            zone3: duration * shares[2],
            zone4: duration * shares[3],
            zone5: duration * shares[4]
        )
        // Split across two clock hours, as a session that runs past the hour would be.
        let nextHour = calendar.date(byAdding: .hour, value: 1, to: startDate) ?? startDate
        return ResolvedWorkout(
            startDate: startDate,
            zoneMinutes: total,
            hourlyZoneMinutes: [startDate: total.scaled(by: 0.6), nextHour: total.scaled(by: 0.4)]
        )
    }
}

/// A tiny seeded generator (SplitMix64), so the sample data is the same on every launch.
private struct SampleRandom {
    private var state: UInt64

    init(seed: UInt64) {
        state = seed
    }

    /// A value in `0..<1`.
    mutating func next() -> Double {
        state &+= 0x9E37_79B9_7F4A_7C15
        var value = state
        value = (value ^ (value >> 30)) &* 0xBF58_476D_1CE4_E5B9
        value = (value ^ (value >> 27)) &* 0x94D0_49BB_1331_11EB
        value ^= value >> 31
        return Double(value >> 11) / Double(1 << 53)
    }
}
#endif
