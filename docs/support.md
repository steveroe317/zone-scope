# ZoneScope Support

> **Note for maintainers:** this is the source text for the support page that must be
> hosted at a public URL and entered in App Store Connect as the Support URL (Guideline 1.5).
> It is hosted at https://www.roedesigns.com/zone-scope/support. Keep this file and the
> hosted page in sync, and keep the answers in step with the app's own text (`AboutView`,
> `NoHealthDataView`).

ZoneScope shows how much time you spend in each heart-rate training zone, using workouts and
heart-rate data from Apple Health.

## Contact

Questions, problems or suggestions: `support@roedesigns.com`

Please include your iPhone or iPad model, your iOS version, and the ZoneScope version (shown at
the bottom of the **About** screen; tap the **ⓘ** button at the top left).

## What you need

- An iPhone or iPad running iOS 26 or later.
- Workouts with heart-rate data in Apple Health, usually recorded with an Apple Watch. Any
  other device or app that saves workouts and heart rate to Health works too.

ZoneScope only reads from Health. It doesn't record workouts or measure heart rate itself.

## Common questions

### Why does ZoneScope say "No Heart-Rate Workouts"?

ZoneScope hasn't found any workouts with heart-rate data from the past year. There are two
possible reasons, and for privacy reasons iOS doesn't tell apps which one applies:

- **ZoneScope doesn't have access to Health.** Turn it on in **Settings › Privacy & Security ›
  Health › ZoneScope**, or in the Health app under **Sharing › Apps › ZoneScope**. Allow
  Workouts, Heart Rate, Resting Heart Rate and Date of Birth.
- **There are no heart-rate workouts in Health yet.** Record a workout with Apple Watch, or
  another device that saves heart rate to Health.

Then return to ZoneScope and tap **Check Again**.

### Why does one day or week show "No Workout Data"?

There were no workouts with heart-rate data in that period. ZoneScope only counts heart rate
recorded during workouts, not all-day heart-rate readings.

### How are the zones calculated?

ZoneScope uses the Heart Rate Reserve (Karvonen) method. For each heart-rate reading during a
workout it works out:

> (heart rate − resting heart rate) ÷ (maximum heart rate − resting heart rate)

and places it in a zone:

| Zone | Name | Share of heart-rate reserve |
|---|---|---|
| 1 | Recovery | below 60% |
| 2 | Aerobic Base | 60–70% |
| 3 | Tempo | 70–80% |
| 4 | Threshold | 80–90% |
| 5 | Max Effort | 90% and above |

- **Maximum heart rate** is estimated from your age (220 − age). If Health has no date of birth,
  ZoneScope uses 190 bpm.
- **Resting heart rate** is your most recent resting heart-rate reading in Health. If there is
  none, ZoneScope uses 60 bpm.

### My zones look wrong. What can I check?

- Add your date of birth in the Health app (**profile picture › Health Details**) so maximum
  heart rate isn't set to 190 bpm.
- Wear Apple Watch regularly, so Health has a recent resting heart rate.
- Make sure ZoneScope is allowed to read Date of Birth and Resting Heart Rate (see above).

The age-based maximum is an estimate, and your real maximum may differ. Heart-rate readings from
wearables can also be inaccurate.

### How do I show or hide zones?

Tap **Zones** at the top right and turn individual zones on or off. At least one zone stays
visible. **Show All Zones** turns them all back on.

### What do Day, Week and Trends show?

- **Day** and **Week**: a bar chart of time in each zone for one day or one week. Swipe to see
  earlier periods.
- **Trends**: stacked bars over time, either one bar per day for the past 90 days or one bar per
  week for the past year.

### New workouts aren't showing up.

ZoneScope checks Health for new workouts when you return to it, at most once every 15 minutes.
If a workout you just finished is missing, wait for it to finish syncing from your watch to
Health, then switch away from ZoneScope and back after a few minutes.

## Medical disclaimer

ZoneScope is not a medical device and does not provide medical advice. Zone boundaries are
estimates. Consult a healthcare professional before changing how you train, and don't rely on
ZoneScope to diagnose or treat any condition.

## Privacy

ZoneScope reads your Health data read-only and works entirely on your device. It writes nothing
back and has no network access, accounts or tracking. See the
[privacy policy](https://www.roedesigns.com/zone-scope/privacy-policy).
