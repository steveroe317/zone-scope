# CLAUDE.md

ZoneScope: shows how much time you spent in each heart-rate training zone, from your Apple
Health workouts.

## Standards

This app follows dev-standards. The version is `_commit` in `.copier-answers.yml`.

@STANDARDS.md
@AGENTS.md
@SCHEMES.md

## Shipped platforms

iOS, iPadOS. Don't spend effort on other platforms unless asked (see the exceptions below).

## Common commands

```bash
# Build and run the unit tests
xcodebuild -scheme ZoneScope-Development -destination 'platform=iOS Simulator,name=iPhone 17' test

# Check that a release archive builds (unsigned; the Production scheme only archives)
xcodebuild -scheme ZoneScope-Production -destination 'generic/platform=iOS' \
  -archivePath /tmp/ZoneScope.xcarchive CODE_SIGNING_ALLOWED=NO archive

# Lint; the baseline hides the findings that predate dev-standards
swiftlint --baseline .swiftlint.baseline
```

HealthKit has no workout or heart-rate data in the Simulator. To check layouts there, launch
a Debug build with `-ZoneScopeSampleData`, which shows a made-up year of workouts
(`HealthKitManager+SampleData.swift`); add `-ZoneScopeMode Trends` and
`-trendGranularity Daily` to open a particular screen. Check anything that depends on
real data on a device.

## Architecture

See `docs/architecture.md`. Don't repeat it here; add anything new there instead.

## Exceptions to the standards

Deliberate differences from dev-standards. Agents must not "fix" these.

- **iPhone and iPad only** (2026-08-15). `SUPPORTED_PLATFORMS = iphoneos iphonesimulator` in
  `Config/Project-App.xcconfig`, not every platform the multiplatform target could support.
  This is so App Review never lands on a platform without HealthKit data (Mac, Vision). If
  platforms come back, use Platform Filters as `SCHEMES.md` describes. The target uses a
  file-system-synchronized group, so a file's filter is set in its target membership.
- **`SWIFT_DEFAULT_ACTOR_ISOLATION = MainActor` project-wide** (2026-12-10), in
  `Config/Project-App.xcconfig`, rather than on the app target only. `ZoneScopeTests` relies
  on it: app types such as `ZoneVisibility` are implicitly main-actor isolated, and the tests
  call them without `@MainActor`.
