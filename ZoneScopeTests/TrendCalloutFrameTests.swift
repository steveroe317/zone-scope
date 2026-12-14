//
//  TrendCalloutFrameTests.swift
//  ZoneScopeTests
//

import CoreGraphics
import Testing
@testable import ZoneScope

/// Covers working out the Trends callout's frame beside the selected bar's band.
struct TrendCalloutFrameTests {
    private let band: ClosedRange<CGFloat> = 200...230

    private var callout: TrendCalloutFrame {
        let callout = TrendCalloutFrame()
        callout.size = CGSize(width: 150, height: 120)
        return callout
    }

    @Test func noMeasuredSizeMeansNoFrame() {
        #expect(TrendCalloutFrame().frame(band: band, isLeading: true, top: 0) == nil)
    }

    @Test func aLeadingCalloutEndsSpacingBeforeTheBand() {
        let frame = callout.frame(band: band, isLeading: true, top: 4)
        #expect(frame == CGRect(x: 200 - TrendCalloutFrame.spacing - 150, y: 4, width: 150, height: 120))
    }

    @Test func aTrailingCalloutStartsSpacingAfterTheBand() {
        let frame = callout.frame(band: band, isLeading: false, top: 0)
        #expect(frame == CGRect(x: 230 + TrendCalloutFrame.spacing, y: 0, width: 150, height: 120))
    }

    @Test func aTapOnTheCalloutIsInsideAndOneOnTheBarBelowIsNot() throws {
        let frame = try #require(callout.frame(band: band, isLeading: true, top: 0))
        #expect(frame.contains(CGPoint(x: 100, y: 60)))
        #expect(!frame.contains(CGPoint(x: 100, y: 125)))
        #expect(!frame.contains(CGPoint(x: 215, y: 60)))
    }
}
