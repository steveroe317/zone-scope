//
//  DisplayMode.swift
//  ZoneScope
//
//  Created by Stephen Roe on 3/12/26.
//

import Foundation

/// The mode selected in the main segmented picker: the per-day and per-week card
/// carousels plus the trends time-series.
///
/// The regular (iPad) layout merges Day and Week into one Overview mode, shown as
/// `.week`. The stored mode never changes on a resize: `resolved(for:)` maps it for
/// display, so a window that goes regular and back keeps the user's Day selection.
enum DisplayMode: String, CaseIterable, Identifiable {
    case day = "Day"
    case week = "Week"
    case history = "Trends"

    var id: String { rawValue }

    /// The mode to open in: Week, or in Debug builds the `-ZoneScopeMode` launch argument
    /// (`Day`, `Week` or `Trends`), so screenshots can start in any mode.
    static var launchMode: DisplayMode {
        #if DEBUG
        UserDefaults.standard.string(forKey: "ZoneScopeMode").flatMap(DisplayMode.init(rawValue:)) ?? .week
        #else
        .week
        #endif
    }

    /// The picker's segments in a layout.
    static func cases(for layout: ZoneLayout) -> [DisplayMode] {
        switch layout {
        case .compact: allCases
        case .regular: [.week, .history]
        }
    }

    /// The picker label in a layout: `.week` reads "Overview" in the regular layout.
    func title(in layout: ZoneLayout) -> String {
        layout == .regular && self == .week ? "Overview" : rawValue
    }

    /// The mode to render in a layout: `.day` shows as Overview (`.week`) when regular.
    func resolved(for layout: ZoneLayout) -> DisplayMode {
        layout == .regular && self == .day ? .week : self
    }
}
