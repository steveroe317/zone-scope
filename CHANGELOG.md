# Changelog

All notable changes to ZoneScope are listed here.
The format follows [Keep a Changelog](https://keepachangelog.com/en/1.1.0/), and versions
follow [Semantic Versioning](https://semver.org).

## [Unreleased]

Nothing has been released yet. This section collects what 1.0.0 will ship, summarized from
the git history (March to December 2026).

### Added
- Time in each of five heart-rate zones, computed from Apple Health workouts and heart-rate
  samples with the Heart Rate Reserve (Karvonen) method. Max HR is estimated from age
  (190 bpm if Health has no birth date); resting HR comes from Health (60 bpm if none).
- Day and Week modes: swipeable carousels of dated cards, with a 24-hour chart on day cards
  and a 7-day chart on week cards. Weeks start on Monday. Cards share one chart scale and
  show an average "high water mark" background.
- Trends mode: a stacked-bar chart over the past year, with one bar per day or one bar per
  week.
- Per-zone filter to show or hide zones; at least one zone always stays visible.
- About sheet with a health disclaimer that states the max and resting heart-rate fallbacks.
- Workout cache kept between launches, so a cold launch skips the full HealthKit backfill.
- Privacy manifest, export-compliance declaration and a privacy policy.
- iPhone and iPad support, iOS 26.0 or later.
- Trends shows more bars on wider screens instead of wider bars: up to four weeks of days
  or six months of weeks on a full-screen iPad. iPhones still show 12.
- Tap a Trends bar to see that day's or week's zone breakdown: in a callout on the chart
  on iPhone, and in an inspector beside the chart on iPad. Tap the bar again, or the callout,
  to clear it.
  On iPad, you can also swipe the inspector right or press Esc to close it.
- Tap a day in a week card's chart (or use the VoiceOver action) to open that day in Day
  mode. Day and Week mode share one selected day: switching modes or swiping keeps your
  place, and swiping weeks keeps the weekday.
- Day and Week cards keep their title and previous/next buttons still while you swipe;
  only the card's contents slide. Fast flicks no longer make the title and buttons
  strobe.
- Day mode and daily Trends go back a year, as Week mode does (previously 90 days). The Day
  carousel starts on the Monday of your first week with workouts.
- iPad Overview: the week and a selected day of that week side by side (landscape) or
  stacked (portrait). Tap a day in the week chart to show it; swiping either card, or
  using its previous/next buttons, keeps the two in step. On iPad the picker in the
  navigation bar reads Overview · Trends, and the Trends Daily · Weekly control sits in
  the toolbar. Narrow iPad windows keep the iPhone layout.
- A first-run screen for when there are no heart-rate workouts at all. Health access can't be
  checked directly, so it explains both possible causes (access not allowed, or no workouts
  recorded), shows how to fix each, and has a Check Again button. Returning to the app also
  checks again.
- The Health permission text names everything ZoneScope reads (workouts, heart rate, resting
  heart rate, date of birth) and why it needs your age.

### Changed

### Fixed
