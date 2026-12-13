//
//  TrendWindow.swift
//  ZoneScope
//

import Foundation

/// How many Trends bars fit on screen at once for a chart width, so a wider screen
/// shows more history instead of wider bars.
enum TrendWindow {
    /// The width of one bar's slot (bar plus gap). About what a bar gets on an iPhone,
    /// so bars look the same on every device.
    static let barSlotWidth = 32.0
    /// Never fewer bars than an iPhone shows.
    static let minimumBars = 12

    /// The most bars at once: four weeks of days, or six months of weeks. Beyond that,
    /// bars get too thin to read or tap.
    static func maximumBars(for component: Calendar.Component) -> Int {
        component == .day ? 28 : 26
    }

    /// The number of bars to show in a chart `width` points wide. Before the chart is
    /// measured (`width` 0), the minimum.
    static func visibleBars(forWidth width: Double, component: Calendar.Component) -> Int {
        let fitting = Int((width / barSlotWidth).rounded(.down))
        return min(max(fitting, minimumBars), maximumBars(for: component))
    }
}
