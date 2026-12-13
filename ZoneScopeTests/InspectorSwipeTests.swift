//
//  InspectorSwipeTests.swift
//  ZoneScopeTests
//

import SwiftUI
import Testing
@testable import ZoneScope

/// Covers the swipe that closes the iPad Trends inspector: axis locking, how far the
/// contents follow the finger, when letting go closes it, and the fade.
struct InspectorSwipeTests {
    /// A typical inspector width.
    private let width: CGFloat = 300

    @Test func aMostlyVerticalDragLocksVerticalAndMovesNothing() {
        let swipe = InspectorSwipe(translation: CGSize(width: 6, height: 20))
        #expect(swipe.axis == .vertical)
        // Drifting sideways later doesn't move the panel: the axis stays locked.
        let moved = swipe.moved(to: CGSize(width: 200, height: 40))
        #expect(moved.offset == 0)
        #expect(!moved.dismisses(predictedEndTranslation: CGSize(width: 400, height: 40), width: width))
    }

    @Test func aRightDragFollowsTheFinger() {
        let swipe = InspectorSwipe(translation: CGSize(width: 12, height: 3)).moved(to: CGSize(width: 80, height: 10))
        #expect(swipe.axis == .horizontal)
        #expect(swipe.offset == 80)
    }

    @Test func aRightDragPastAThirdCloses() {
        let swipe = InspectorSwipe(translation: CGSize(width: 110, height: 5))
        #expect(swipe.dismisses(predictedEndTranslation: CGSize(width: 110, height: 5), width: width))
    }

    @Test func aShortSlowRightDragSpringsBack() {
        let swipe = InspectorSwipe(translation: CGSize(width: 90, height: 5))
        #expect(!swipe.dismisses(predictedEndTranslation: CGSize(width: 95, height: 5), width: width))
    }

    @Test func aShortFlickCloses() {
        let swipe = InspectorSwipe(translation: CGSize(width: 40, height: 2))
        #expect(swipe.dismisses(predictedEndTranslation: CGSize(width: 180, height: 4), width: width))
    }

    @Test func aLeftDragNeitherMovesNorCloses() {
        let swipe = InspectorSwipe(translation: CGSize(width: -150, height: 4))
        #expect(swipe.offset == 0)
        #expect(!swipe.dismisses(predictedEndTranslation: CGSize(width: -300, height: 4), width: width))
    }

    @Test func aDragBackTowardTheChartDoesNotCloseEvenAfterAFlickRight() {
        // Dragged right, then back left of where it started, then let go.
        let swipe = InspectorSwipe(translation: CGSize(width: 30, height: 0)).moved(to: CGSize(width: -10, height: 0))
        #expect(!swipe.dismisses(predictedEndTranslation: CGSize(width: 200, height: 0), width: width))
    }

    @Test func noWidthMeansNoClose() {
        let swipe = InspectorSwipe(translation: CGSize(width: 200, height: 0))
        #expect(!swipe.dismisses(predictedEndTranslation: CGSize(width: 400, height: 0), width: 0))
    }

    @Test func opacityFadesToHalfAcrossTheWidth() {
        #expect(InspectorSwipe.opacity(forOffset: 0, width: width) == 1)
        #expect(InspectorSwipe.opacity(forOffset: 150, width: width) == 0.75)
        #expect(InspectorSwipe.opacity(forOffset: 300, width: width) == 0.5)
        #expect(InspectorSwipe.opacity(forOffset: 600, width: width) == 0.5)
        #expect(InspectorSwipe.opacity(forOffset: 50, width: 0) == 1)
    }
}
