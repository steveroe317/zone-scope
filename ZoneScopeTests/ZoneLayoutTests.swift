//
//  ZoneLayoutTests.swift
//  ZoneScopeTests
//

import SwiftUI
import Testing
@testable import ZoneScope

/// Covers the choice between the compact and regular layouts.
struct ZoneLayoutTests {
    @Test func regularOnlyWhenBothSizeClassesAreRegular() {
        #expect(ZoneLayout(horizontal: .regular, vertical: .regular) == .regular)
        // iPhone Pro Max in landscape.
        #expect(ZoneLayout(horizontal: .regular, vertical: .compact) == .compact)
        // iPad Split View or Slide Over.
        #expect(ZoneLayout(horizontal: .compact, vertical: .regular) == .compact)
        #expect(ZoneLayout(horizontal: .compact, vertical: .compact) == .compact)
        #expect(ZoneLayout(horizontal: nil, vertical: nil) == .compact)
    }
}
