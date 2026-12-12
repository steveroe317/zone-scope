//
//  ZoneLayout.swift
//  ZoneScope
//

import SwiftUI

/// Which overall layout the app uses: the iPhone-style layout, or the iPad layout
/// (mode picker in the navigation bar, Trends granularity in the toolbar).
///
/// Size classes choose the layout's *structure*; measured width still decides density
/// (bar counts, label strides) inside each view.
enum ZoneLayout: Equatable {
    case compact
    case regular

    /// Regular only when the window is regular in **both** dimensions, which in practice
    /// means an iPad window of at least about half the screen. An iPhone Pro Max in
    /// landscape (regular × compact) stays compact, since a two-card layout doesn't fit
    /// in its height; narrow iPad windows (Split View, Slide Over) are compact too.
    init(horizontal: UserInterfaceSizeClass?, vertical: UserInterfaceSizeClass?) {
        self = horizontal == .regular && vertical == .regular ? .regular : .compact
    }
}
