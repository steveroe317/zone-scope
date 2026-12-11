# Adopting dev-standards

ZoneScope compared with dev-standards v1.0.0 on 2026-12-10, on branch `adopt-standards`.
Each layer is one commit, so any layer can be reverted on its own.

Baseline build settings (all targets and configurations) were recorded before any change,
so every build-setting difference below can be checked with a diff.

## Already in line with the standard

- `AGENTS.md` is identical to the template's.
- Two shared schemes, `ZoneScope-Development` (app + tests, test plan, parallel build,
  implicit dependencies) and `ZoneScope-Production` (archive only).
- `Config/` holds the xcconfig files outside the synchronized `ZoneScope/` folder, with
  project base configurations `Project-Debug` / `Project-Release` and one xcconfig per target.
- `docs/architecture.md`, `docs/code-reviews/2026-04-09.md`, `docs/app-store-readiness.md`
  and `docs/privacy-policy.md` are where the standard puts them.
- `LICENSE` (MIT) exists.

## Gaps

| # | Gap | Layer | Effort | Risk |
|---|---|---|---|---|
| 1 | No `STANDARDS.md`, `.copier-answers.yml`, `.swiftlint.yml`, `docs/plans/`, `docs/code-reviews/README.md` | 2 Template | S | Low |
| 2 | `.gitignore` is the old generated file. It ignores `Packages` (would silently drop a local Swift package) and doesn't ignore `.claude/settings.local.json` | 2 Template | S | Low |
| 3 | `.claude/settings.local.json` is tracked (personal settings, stale path from `~/playground`) | 2 Template | S | Low |
| 4 | `design/` is in `.gitignore` but its three SVGs are tracked anyway | 2 Template | S | Low |
| 5 | `Project-Shared.xcconfig` holds app-specific settings (platforms, deployment target). The managed version moves them to a new `Project-App.xcconfig` | 2 Template | S | Medium: settings can drop silently; caught by the diff |
| 6 | `SWIFT_DEFAULT_ACTOR_ISOLATION = MainActor` is project-wide, so it covers the tests too. The managed `Project-Shared` drops it; it has to go into `Project-App.xcconfig` to keep behavior | 2 Template | S | Medium: tests might not compile without it |
| 7 | `SWIFT_VERSION = 6.3`. The standard uses `6.0` because the setting is the language mode; `EFFECTIVE_SWIFT_VERSION` is `6` either way | 2 Template | S | Low |
| 8 | The managed files add `VALIDATE_PRODUCT = YES` (Release; now `NO`) and `DEAD_CODE_STRIPPING = YES` (already the effective value) | 2 Template | S | Low, intended |
| 9 | `SCHEMES.md` contains app-specific "ZoneScope notes". The managed version replaces it, so the notes move to `CLAUDE.md` | 2 + 3 | S | Low |
| 10 | `MARKETING_VERSION` / `CURRENT_PROJECT_VERSION` repeated in both target xcconfigs; `1.0` isn't `MAJOR.MINOR.PATCH` | 2 / 4 | S | Low: not yet submitted |
| 11 | `CLAUDE.md` only imports `AGENTS.md` and `SCHEMES.md`: no `STANDARDS.md`, shipped platforms, commands or exceptions | 3 Docs | S | Low |
| 12 | No `CHANGELOG.md` and no tags (nothing shipped yet, so there's nothing to tag) | 3 Docs | S | Low |
| 13 | `docs/architecture.md` "Build configuration" says every `buildSettings` block is empty and that `Project-Shared` holds platform settings. The first is already false (see 14); the second stops being true after layer 2 | 3 Docs | S | Low |
| 14 | `project.pbxproj` `buildSettings` aren't empty: `DEVELOPMENT_TEAM` at project level (duplicates the xcconfig) and `ASSETCATALOG_COMPILER_INCLUDE_ALL_APPICON_ASSETS = YES` on the app target (probably added by Xcode during the icon update) | 4 Build settings | S | Low; needs an Xcode check |
| 15 | SwiftLint isn't installed, so no baseline can be written | 5 Lint | S | None |
| 16 | `docs/app-store-readiness.md` predates the standard format | Later | M | None: refresh with `/dev-standards:store-readiness` before release |

## Proposed exceptions

To be recorded in `CLAUDE.md` → "Exceptions to the standards":

- **iPhone and iPad only** (decided 2026-08-15). `SUPPORTED_PLATFORMS = iphoneos iphonesimulator`
  so App Review never lands on a platform without HealthKit data (Mac, Vision). This matches
  the template's default, but the reason is recorded so no one adds platforms back casually.
- **`SWIFT_DEFAULT_ACTOR_ISOLATION = MainActor` project-wide**, in `Project-App.xcconfig`,
  not only on the app target. The tests rely on it: app types such as `ZoneVisibility` are
  implicitly main-actor isolated, and `ZoneVisibilityTests` calls them without `@MainActor`.

Not proposed as exceptions: `SWIFT_VERSION` (adopt `6.0`), the version-number format
(adopt `1.0.0`), the `design/` folder (app-specific content; just decide tracked or ignored).

**Agreed 2026-12-10:** record both exceptions above; keep `design/` tracked (drop its ignore
line); adopt `MARKETING_VERSION = 1.0.0` and `SWIFT_VERSION = 6.0`.

## Progress

- [x] Layer 2: template files. Copier v1.0.0 applied; `Project-App.xcconfig` holds platforms,
  `SWIFT_DEFAULT_ACTOR_ISOLATION` and version numbers (removed from both target xcconfigs);
  `.claude/settings.local.json` untracked. Build-settings diff, all four target/configuration
  pairs: only `SWIFT_VERSION` 6.3 → 6.0, `MARKETING_VERSION` 1.0 → 1.0.0 and (Release)
  `VALIDATE_PRODUCT` NO → YES. Tests pass (7/7); Production archive succeeds.
- [x] Layer 3: CLAUDE.md and docs. `CLAUDE.md` in the template's shape with both exceptions;
  `docs/architecture.md` file structure and build-configuration sections brought up to date
  (it claimed every `buildSettings` block was empty); `CHANGELOG.md` started with the 1.0.0
  feature set under `[Unreleased]`; README gains build, documentation and license sections.
- [x] Layer 4: build settings out of `project.pbxproj`. Removed the duplicate project-level
  `DEVELOPMENT_TEAM`; moved `ASSETCATALOG_COMPILER_INCLUDE_ALL_APPICON_ASSETS = YES` to
  `ZoneScope.xcconfig`. All `buildSettings` blocks empty; build-settings diff shows no change
  for any target/configuration. Tests pass; Production archive succeeds.
- [x] Layer 5: lint configuration and baseline. SwiftLint 0.65.1. `.swiftlint.baseline` records
  the 9 findings that predate adoption, so `swiftlint --baseline .swiftlint.baseline` reports
  only new ones.

## What remains

- **App Store Connect version.** `MARKETING_VERSION` is now `1.0.0`. If the App Store Connect
  record was created as version `1.0`, change it to `1.0.0` (or the upload will be filed
  under a different version).
- **Lint findings in the baseline**, to fix when the code is next touched:
  - `HealthKitManager.swift`: four force unwraps (lines 91, 92, 94, 462), which `AGENTS.md`
    also discourages, and a class body of 360 lines (limit 350).
  - `AboutView.swift`: three long lines (59, 64, 69).
  - `ZoneHistoryChart.swift:56`: a three-member tuple; a small struct would read better.
  Fixed findings drop out of the baseline when it is rewritten.
- **`.copier-answers.yml` points at the local clone** (`_src_path: ~/apps/dev-standards`), so
  `copier update` only works on this Mac. Once dev-standards is on GitHub, an update from
  `gh:steveroe317/dev-standards` will record that instead.
- **Release:** tag `v1.0.0` on the commit that ships, and move the `[Unreleased]` changelog
  entries under a dated `## [1.0.0]` heading (`/dev-standards:release`).
- **Readiness doc:** refresh `docs/app-store-readiness.md` with `/dev-standards:store-readiness`
  before submitting (gap 16).
- **dev-standards repo:** tick the zone-scope items in `handbook/adoption.md`.

## Found along the way (not part of the adoption)

- `ZoneScope/AppIcon/` is a tracked, byte-identical copy of `ZoneScope/AppIcon.icon/`. Because
  `ZoneScope/` is a synchronized folder, it is probably copied into the app bundle as loose
  files. Confirmed: an unsigned archive contains `icon.json`, `bar chart.svg` and
  `magnifying glass.svg` loose at the bundle root.
  **Resolved 2026-12-10** (`56e2bbe`): folder removed. The archive no longer contains the loose
  files, the compiled app icon is still present, and tests pass.
