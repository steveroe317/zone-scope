# ZoneScope App Store listing

> **Note for maintainers:** this is the source text for the App Store Connect listing
> (English). Keep it in step with what the app does (`README.md` "Features", `AboutView`) and
> with `docs/support.md`. Paste each section into the matching App Store Connect field.
> Entered in App Store Connect for 1.0.0 on 2026-12-16.

## Subtitle

30 characters at most. The words are indexed for search, so the keywords don't repeat them.

```
Heart-Rate Training Zones
```

## Promotional text

170 characters at most. Can be changed at any time without a new submission.

```
See how much time you really spend in each heart-rate zone, from the workouts already in Apple Health. Private, read-only and entirely on your device.
```

## Description

4,000 characters at most. Plain text only.

```
ZoneScope shows how much time you spend in each of five heart-rate training zones, using the workouts and heart-rate data already in Apple Health.

Whether you're building an aerobic base with easy Zone 2 sessions or checking how hard your intervals really were, ZoneScope turns the heart-rate readings from your workouts into a clear picture of your training.

DAY AND WEEK
Swipe through any day or week of the past year. Each day shows its time in each zone with an hourly chart; each week shows a 7-day chart. Tap a day in a week's chart to open it.

TRENDS
A stacked-bar chart of your zone minutes over the past year, with one bar per day or per week. Tap a bar to see its zone breakdown, and scroll back to see how your training has changed.

BUILT FOR IPAD
On iPad, Overview shows a week and a selected day of it on one screen, and Trends shows more of your history at once.

FOCUS ON THE ZONES YOU CARE ABOUT
Show or hide individual zones, for example to see only your easy aerobic time or only your hardest efforts.

HOW ZONES ARE CALCULATED
ZoneScope uses the Heart Rate Reserve (Karvonen) method, which takes your resting heart rate into account:
• Zone 1 · Recovery: below 60%
• Zone 2 · Aerobic Base: 60–70%
• Zone 3 · Tempo: 70–80%
• Zone 4 · Threshold: 80–90%
• Zone 5 · Max Effort: 90% and above
Maximum heart rate is estimated from your age, and resting heart rate comes from Apple Health.

PRIVATE BY DESIGN
• Read-only: ZoneScope never writes to Apple Health.
• Everything is calculated on your device.
• No account, no ads, no analytics, no tracking. Your data never leaves your device.

WHAT YOU NEED
• iPhone or iPad with iOS 26 or later.
• Workouts with heart-rate data in Apple Health, usually recorded with Apple Watch. Any device or app that saves workouts and heart rate to Health works too.
ZoneScope reads from Health; it doesn't record workouts or measure heart rate itself.

ZoneScope is not a medical device and does not provide medical advice. Zone boundaries are estimates. Consult a healthcare professional before changing how you train.
```

## Keywords

100 characters at most, comma-separated, no spaces after commas. The app name and subtitle
are indexed already, so their words aren't repeated here, except in "zone 2", a common search
on its own.

```
zone 2,cardio,HRR,Karvonen,workout,watch,running,cycling,fitness,aerobic,threshold,endurance,bpm
```

## App Review notes

4,000 characters at most. Goes in the version page under App Review Information › Notes.
Sign-in required: No. Replace `[DEMO VIDEO LINK]` with the video's URL before submitting.

```
ZoneScope needs Apple Health data to show anything. It reads workouts and the heart-rate samples recorded during them, usually from Apple Watch, and shows how much time was spent in each of five heart-rate training zones. It doesn't record workouts or measure heart rate itself.

WHAT YOU WILL SEE ON A REVIEW DEVICE
1. On first launch, the "Heart Rate Access Required" screen explains what the app reads and why. Tap "Grant Access" to open the Health permission sheet.
2. If access is denied, or Health has no workouts with heart rate (likely on a review device, and always in the Simulator, which has no HealthKit data), the app shows "No Heart-Rate Workouts". iOS doesn't tell apps whether read access was denied, so this screen explains both causes, how to fix each, and has a "Check Again" button. This is expected behavior, not a bug.
3. With heart-rate workouts in Health, the app shows Day, Week and Trends views (Overview and Trends on iPad). The demo video shows these on a device with real data:
[DEMO VIDEO LINK]

HEALTH DATA
• Read-only: the app requests read access to Workouts, Heart Rate, Resting Heart Rate and Date of Birth, and writes nothing to Health. Date of birth is used only to estimate maximum heart rate (220 − age).
• All processing happens on the device. The app has no network access, accounts, analytics, ads or third-party SDKs, and stores no health data in iCloud.
• The App Store screenshots were made from built-in sample data in a development build and show the real app's screens. The sample data is not in the release build.

The About screen (ⓘ button) explains how zones are calculated and includes a health disclaimer: the app is not a medical device and gives no medical advice.

No account or sign-in is needed.
```
