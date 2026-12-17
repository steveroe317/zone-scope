# App Store Readiness — 2026-12-10

App version `1.0.0` (build `1`), commit `598d10f`. Platforms: iOS, iPadOS (iPhone and iPad only;
see "Exceptions to the standards" in `CLAUDE.md`).

## How this was checked

- **Read:** `CLAUDE.md`, `STANDARDS.md`, `docs/architecture.md`, `CHANGELOG.md`,
  `docs/privacy-policy.md`, and the previous assessment (2026-08-15, against `f5e1122`; it is in
  git history).
- **Built:** an unsigned archive of the `ZoneScope-Production` scheme
  (`xcodebuild -scheme ZoneScope-Production -destination 'generic/platform=iOS' CODE_SIGNING_ALLOWED=NO archive`)
  with Xcode 27.2 and the iOS 27.2 SDK. The archive succeeds, including product validation. I then
  inspected the built `Info.plist`, the bundle contents, `ZoneScope.entitlements` and
  `PrivacyInfo.xcprivacy`. Unit tests pass (7/7, `ZoneScope-Development`).
- **Code:** grepped the sources for required-reason APIs, HealthKit error handling, logging,
  accessibility modifiers, fixed sizes, string catalogs and debug-only code, and read the
  empty-state, authorization and About views.
- **Not checked:** anything in App Store Connect itself (listing, privacy label, age rating,
  trader status), the hosted privacy-policy page (confirmed live by the owner on 2026-12-10,
  not fetched for this assessment), and behavior on a real device with Health data.
  The Simulator has no HealthKit data.
- **Store rules consulted on 2026-12-10:**
  - [Upcoming requirements](https://developer.apple.com/support/upcoming-requirements/) and
    [SDK minimum requirements](https://developer.apple.com/news/upcoming-requirements/?id=04282026a):
    uploads must be built with Xcode 26 or later and an iOS 26 SDK (since 2026-04-28).
  - [Screenshot specifications](https://developer.apple.com/help/app-store-connect/reference/app-information/screenshot-specifications/)
    and the [App Store Connect release notes](https://developer.apple.com/help/app-store-connect/release-notes/):
    one 6.9" (or 6.5") iPhone screenshot and one 13" iPad screenshot at minimum.
  - [App Review Guidelines](https://developer.apple.com/app-store/review/guidelines/): 2.1 (App
    Completeness), 2.5.1 (HealthKit for health and fitness), 5.1.1 (purpose strings, privacy
    policy), 5.1.3 (health data: no iCloud storage, no third-party use).
  - Age ratings: [updated age ratings](https://developer.apple.com/news/?id=ks775ehf) and
    [new content descriptors](https://developer.apple.com/news/?id=yxkh08us). New "Shared Location"
    and "Dating and Relationships" declarations are due by 2027-01-12 and with every submission.
  - [EU Digital Services Act trader requirements](https://developer.apple.com/help/app-store-connect/manage-compliance-information/manage-european-union-digital-services-act-trader-requirements/).
  - [Age assurance Q&A](https://developer.apple.com/support/age-assurance/) and
    [next steps for apps distributed in Texas](https://developer.apple.com/news/?id=2ezb6jhj).

## Verdict

**Not ready yet; ready after the blockers below.** The build side is in good shape: identity,
icon, privacy manifest, export compliance, platform scoping and the release archive are all done.
What remains is the reviewer's experience and the App Store Connect work:
- **Empty app for reviewers:** a reviewer who denies access or has no Health data sees an empty
  app with nowhere to go.
- **App Store Connect:** only the review notes are left (drafted; the demo video isn't
  recorded yet). The listing, screenshots, support URL, category, age rating, privacy label
  and EU trader status (non-trader) were completed on 2026-12-16.

Estimate: about 1 week of code (mostly the empty and denied states) plus the store-assets work.

## Blockers

Must be fixed before submission.

- [x] **Denied access and empty Health both end at "No Workout Data".** *Fixed 2026-12-10:
      `NoHealthDataView` replaces every mode when there is no heart-rate data at all, and
      returning to the foreground refetches while there is none. Checked on a real iPhone and
      iPad with access denied, and the Settings path confirmed on iOS 26.* HealthKit hides
      read-authorization denial on purpose, so `activate()` sets `accessPhase = .ready` either way
      and every query returns nothing. The user then sees `NoWorkoutDataView`: "No workouts with
      heart rate data found for this period." That screen has no explanation and no way forward.
      Reviewers routinely deny permissions, and the review device almost certainly has no
      heart-rate workouts. Together this is the most likely Guideline 2.1 rejection.
      **Fix:** when there is no data at all, show a first-run state that explains both
      possibilities and says how to fix each:
      - grant access in the Health privacy settings (confirm the exact path on iOS 26 when
        writing the copy);
      - record a workout with an Apple Watch or another heart-rate source.

      Keep the "Rest Day" and "Rest Week" states for empty *past* periods once data exists.
- [x] **Screenshots.** *Done 2026-12-16: the sets in `appstore/` (four 6.9" iPhone at
      1320 × 2868, three 13" iPad at 2064 × 2752, no alpha) are uploaded to App Store Connect.
      They were made in the Simulator from the Debug sample data and show the real app.*
      At least one 6.9" iPhone screenshot (1320 × 2868, 1290 × 2796 or
      1260 × 2736) and one 13" iPad screenshot (2064 × 2752 or 2048 × 2732), with no alpha channel.
- [x] **Privacy policy URL.** Guidelines 5.1.1 and 5.1.3 require a privacy policy, and every app
      needs its URL in App Store Connect. The URL is
      https://www.roedesigns.com/zone-scope/privacy-policy
      which is live and recorded in App Store Connect.
- [x] **App Store Connect metadata.** *Done 2026-12-16.* These are required to submit:
      - ~~description, keywords and support URL~~ (done 2026-12-16);
      - ~~category (Health & Fitness)~~ (done 2026-12-16);
      - ~~the age-rating questionnaire, including the new content descriptors~~ (done 2026-12-16);
      - ~~the App Privacy label~~ (done 2026-12-16);
      - ~~EU trader status, if the app will be distributed in the EU~~ (done 2026-12-16:
        non-trader).

      See the checklist below.
- [x] **Version in App Store Connect.** *Fixed 2026-12-10: the App Store Connect version is
      `1.0.0`, matching the build.* The build now says `1.0.0` (it was `1.0` until the
      2026-12-10 standards adoption). If the App Store Connect version was created as `1.0`, rename
      it to `1.0.0` so the build attaches to it.

## Review survivability risks

Things App Review could reasonably reject or question.

- [ ] **Review notes and a demo video.** Even with a better empty state, the reviewer can't see
      the app's real content. In the review notes, explain:
      - that the app needs Health workouts with heart-rate samples (an Apple Watch);
      - that the Simulator and a fresh device show only the empty state;
      - that access is read-only.

      Link a short screen recording of the app on a device with real data.
- [x] **Usage description doesn't cover everything requested.** *Fixed 2026-12-10 with the
      wording below, in `Config/ZoneScope.xcconfig` and `AuthPromptView`.* `NSHealthShareUsageDescription`
      says "heart rate and workout data", but the app also reads resting heart rate and date of
      birth (`HealthKitManager.swift:91-94`). Guideline 5.1.1 expects the purpose string to explain
      what is requested and why, and an unexplained date-of-birth request is the kind of thing
      review asks about. Suggested wording: "ZoneScope reads your workouts, heart rate, resting
      heart rate and date of birth to calculate the time you spend in each heart-rate zone. Your
      age is used only to estimate your maximum heart rate." Update `AuthPromptView`'s text to
      match.
- [ ] **iPad is reviewed separately and hasn't been exercised.** The Day and Week cards show one
      full-width card per page, which may look sparse on a 13" iPad. All four iPad orientations
      are enabled, and `UIApplicationSupportsMultipleScenes` is on, so Split View, Slide Over and
      Stage Manager resizing apply. An iPad reviewer is also the least likely to have Health data:
      an Apple Watch can't pair with an iPad, so its heart-rate workouts only arrive by iCloud
      sync from an iPhone. Check the empty state and the layout on a
      real iPad before submitting.
      *Update 2026-12-12: the iPad layout is no longer the iPhone one scaled up. It has an
      Overview (the week and a selected day together), more Trends bars on wide screens,
      and a Trends inspector (`docs/plans/ipad-layout.md`). These were checked on the
      developer's iPad with real data. The empty state and the access-denied path on iPad
      are still to check.*
- [ ] **HealthKit errors are discarded.** The completion handlers at `HealthKitManager.swift:193`,
      `:347` and `:466` ignore their error (`{ _, samples, _ in }`). A failed read looks exactly
      like "no exercise", which makes the empty-state problem above worse.
- [ ] **Refreshes can be dropped.** `fetchAllZoneData` returns early while `isLoading`
      (`HealthKitManager.swift:223`). A workout saved during a fetch isn't shown until the next
      trigger, which a reviewer recording a workout to test the app could hit.
- [ ] **Age assurance (low risk; confirm).** The Texas, Utah and Louisiana laws are now in effect
      for new Apple Accounts. ZoneScope is free, with no in-app purchases, accounts or age-gated
      content. It therefore probably needs no Declared Age Range integration, but read the
      [age assurance Q&A](https://developer.apple.com/support/age-assurance/) and confirm before
      submitting.

## Build and configuration

| Item | Status | Note |
|---|---|---|
| Bundle ID / application ID | ✅ | `com.roedesigns.zonescope`; App ID registered with HealthKit (2026-11-20) |
| Version / build number | ✅ | `1.0.0`; set once in `Config/Project-App.xcconfig`. App Store Connect version matches (recorded 2026-12-10). *Build 1 was uploaded to TestFlight 2026-12-16; the build number is now 2, ready for the next upload.* |
| App icon (all platforms) | ✅ | Icon Composer `AppIcon.icon` with a dark variant; compiled into `Assets.car`. The stray copy that put loose icon files in the bundle was removed 2026-12-10 |
| Usage-description strings | ✅ | `NSHealthShareUsageDescription` names workouts, heart rate, resting heart rate and date of birth, and why (updated 2026-12-10). *Fixed 2026-12-16: the first TestFlight upload was rejected for a missing `NSHealthUpdateUsageDescription`, which App Store Connect requires for any HealthKit app, even a read-only one. It now says ZoneScope never writes to Health; iOS never shows it, since the app requests no write access.* No other permission-protected APIs are used |
| Privacy manifest | ✅ | No tracking, no collected data, `UserDefaults` reason `CA92.1` for `@AppStorage`. No other required-reason APIs found (no file timestamps, system boot time, disk space or keyboard APIs) |
| Export compliance key | ✅ | `ITSAppUsesNonExemptEncryption = false` in the built `Info.plist` |
| Entitlements | ✅ | `com.apple.developer.healthkit` only; read-only (`toShare: []`), used by the app |
| Platform coverage | ✅ | `UIDeviceFamily` 1, 2; `CFBundleSupportedPlatforms` iPhoneOS only, so no Mac, Vision or TV build exists. Minimum iOS 26.0 |
| Health data storage | ✅ | Workout cache uses complete file protection and is excluded from backup (5.1.3(ii)); nothing is sent off the device |
| Release build / production config | ✅ | Production archive succeeds with `VALIDATE_PRODUCT = YES`; no `#if DEBUG` code, `print` calls or test endpoints. Built with Xcode 27.2, above the Xcode 26 minimum |
| Logging | ✅ | *Fixed 2026-12-10: the lines with workout and sample counts (fetch summary, cache load, save and schema mismatch) now log at `.debug`, so they aren't persisted to the system log; they still show when streaming live in Console.* The cache error lines (`WorkoutCacheStore.swift:61, 96`) stay at `.notice` but log the error description `.private`, since it can include a file path. The remaining `.notice` lines carry only startup timing and phase. Originally: counts were logged at `.notice` with `privacy: .public` (`HealthKitManager.swift:302-310`, `WorkoutCacheStore.swift:46-61, 91`); not health values, but persisted |

## Store assets

| Item | Status | Note |
|---|---|---|
| Screenshots (each required size) | ✅ | 6.9" iPhone and 13" iPad. *Uploaded to App Store Connect 2026-12-16.* *Update 2026-12-12: candidate 13" iPad screenshots (Overview, weekly Trends with the inspector, daily Trends; 2064 × 2752, no alpha) were made in the iPad Pro 13" Simulator from the Debug sample data (`-ZoneScopeSampleData`, see `CLAUDE.md`), with the status bar at 9:41. They show made-up workouts, which is fine for screenshots as long as they show the real app. Retake them after any visible change. Candidate 6.9" iPhone screenshots (Week, Day, weekly Trends with a bar's callout, daily Trends; 1320 × 2868, no alpha) were made the same way in the iPhone 18 Pro Max Simulator on 2026-12-13. Both sets are in `appstore/`.* |
| Description and keywords | ✅ | *Drafted in `docs/app-store-listing.md` and entered in App Store Connect 2026-12-16, with the subtitle and promotional text.* |
| Privacy policy URL | ✅ | https://www.roedesigns.com/zone-scope/privacy-policy, live and entered in App Store Connect (recorded 2026-12-10) |
| Support URL | ✅ | https://www.roedesigns.com/zone-scope/support (also at https://sites.google.com/view/www-roedesigns-com/zone-scope/support), live and loads signed out (checked 2026-12-11). Source text in `docs/support.md`; contact `support@roedesigns.com`. Entered in App Store Connect 2026-12-16 |
| Age rating | ✅ | *Completed in App Store Connect 2026-12-16.* Likely 4+: no objectionable content, no user-generated content, no social or location features. Answer the full questionnaire, including the new descriptors (due 2027-01-12) |

## App Store Connect checklist

- [x] Developer Program membership on team `D566793B9V`, App ID registered, app record created
      (recorded 2026-11-20)
- [x] App version is `1.0.0` (recorded 2026-12-10)
- [x] App Privacy label completed: **Data Not Collected** (nothing leaves the device; the privacy
      manifest agrees) (recorded 2026-12-16)
- [x] Age-rating questionnaire, including "Shared Location" and "Dating and Relationships" (both No)
      (recorded 2026-12-16)
- [x] Category: Health & Fitness (recorded 2026-12-16)
- [x] EU Digital Services Act trader status declared (trader or non-trader), if distributing in
      the EU: **non-trader** (recorded 2026-12-16)
- [ ] Review notes: Health data is required (Apple Watch heart-rate workouts), the Simulator shows
      nothing, access is read-only, and a link to a demo video
      (drafted 2026-12-16 in `docs/app-store-listing.md`; the video link is still a placeholder)
- [ ] What's New text: not needed for 1.0; later versions take it from `CHANGELOG.md`
- [ ] TestFlight round on iPhone and iPad before submitting (build 1.0.0 (1) uploaded 2026-12-16;
      testing not yet recorded)

## Carried over from the 2026-08-15 assessment

Not rejection-causing on their own, but still open:

- **Accessibility:** there are no `accessibility*` modifiers anywhere. The charts (`ZoneBarChart`,
  `ZoneHistoryChart`) need an `accessibilityChartDescriptor` or per-mark labels. Zones 3–5 are told
  apart by color alone.
- **Dynamic Type:** fixed widths at `ZoneRowView.swift:27` (80 pt) and `:52` (75 pt); fixed size
  `.font(.system(size: 60))` at `AuthPromptView.swift:16`.
- **No settings screen:** max heart rate can't be overridden, there is no %max zone model, and a
  bad resting heart rate can't be corrected.
- **Localization:** there is no `Localizable.xcstrings`; the BPM labels are built by interpolation
  (`ZoneChartView.swift:32-33`, `"<\(b[0])BPM"`).
- **Correctness:**
  - Four force unwraps at `HealthKitManager.swift:91, 92, 94, 462`; now also in the SwiftLint
    baseline.
  - Mixed `Calendar.current` and `Calendar.zoneScope` use.
  - The history windows go stale if the app is left open past midnight.
- **Tests:** only `ZoneVisibility` is covered. The bucketing and zone math are the next targets.
- Resolved since August: the app icon, the SwiftLint configuration (now with a baseline), and the
  platform scoping.

## Documentation gaps for release

- *(Done 2026-12-10.)* `docs/privacy-policy.md`: remove the stale "replace the contact address"
  note and record the hosted URL. Update "Last updated" whenever the text changes.
- *(Done 2026-12-11.)* This document: record the privacy-policy and support URLs.
- *(Done 2026-12-11; confirmed by the owner in a fresh browser.)* Hosted privacy-policy page:
  remove the old maintainer note ("Replace the contact address below before publishing").
  Keep its "Last updated" date in step with `docs/privacy-policy.md`.
- `CHANGELOG.md`: at release, move `[Unreleased]` to a dated `## [1.0.0]` heading and tag
  `v1.0.0` (`/dev-standards:release`).
- `docs/architecture.md` "Known gaps" still summarizes the April review. Refresh it after the next
  code review.

## Prioritized actions

1. *(Done 2026-12-10; checked on devices.)* Build a real first-run / no-data state that covers denied access and empty Health, with
   instructions for each. Check it on iPhone and iPad with access denied.
2. *(Done 2026-12-10.)* Reword `NSHealthShareUsageDescription` and the `AuthPromptView` text to name resting heart rate
   and date of birth.
3. Surface HealthKit errors instead of discarding them, and re-queue a refresh that arrives during
   a fetch.
4. *(Done: privacy policy hosted and recorded 2026-12-10; support page hosted 2026-12-11.)*
   *(Done 2026-12-11.)* Refresh the hosted privacy-policy page so it drops the maintainer note.
5. *(Screenshots done: made from the sample data, uploaded 2026-12-16.)* Record a
   short demo video for the review notes.
6. In App Store Connect:
   - ~~set the version to `1.0.0`~~ (done 2026-12-10);
   - ~~fill in the description, keywords, support URL, category, privacy label ("Data Not
     Collected") and age rating~~ (done 2026-12-16);
   - ~~declare EU trader status~~ (done 2026-12-16: non-trader);
   - write the review notes.
7. TestFlight on iPhone and iPad (build 1 uploaded 2026-12-16), then submit.
8. After 1.0: accessibility, Dynamic Type, a settings screen, a string catalog and tests (see
   "Carried over").
