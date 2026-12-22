# Manual checks on the iPhone

Some things can only be checked on the real phone: Apple Health, notifications, and whether data survives a restart or reinstall. The automated tests can't do these, so **you** do them, after the build steps named below (`DESIGN.md` §18). The IDs (MC-xx) match `DESIGN.md` §17.6.

**How to use this file**
- After the step, do the check and tick the box (`[ ]` → `[x]`). Write the date and a short note.
- If something fails, write what you saw, then tell Claude. Paste the exact error text if there is one.
- **Never write real glucose values here**, only counts, times and "matches / doesn't match". This file is in the repository.

---

## After step 1: the app reaches the phone

- [x] **MC-01:**
  1. On GitHub, go to Actions → **iOS build** → **Run workflow**.
  2. Download the `ios-app` artifact and unzip it.
  3. Sideload the `.ipa`. (This first check used Sideloadly; since step 2, install with Impactor, because Sideloadly removes the HealthKit permission.)
  4. Trust the developer on the phone, and turn on Developer Mode if asked.
  - **Pass:** the app opens and shows its tabs.
  - Date / note: 2026-12-13. **Pass.** The app opens on the iPhone 16 Pro and shows the three tabs (Today, Summaries, Settings). Build from 2026-11-30. Sideloadly v0.80 found the phone over USB after "Trust This Computer"; iTunes was not needed. Trusted the developer and turned on Developer Mode (phone restarted).
  - macOS minutes the build used (shown on the Actions run page): 4 min 53 s (run #1), 4 min 14 s (run #2)

## After step 2: HealthKit test (the big one)

- [x] **MC-02:** In the app, go to Settings → HealthKit test → **Request access**. (This test screen was removed in step 16; MC-08 checks the real connect flow.)
  - **Pass:** the iOS sheet asks only to **read Blood Glucose**, with nothing to write.
  - Date / note: 2026-12-13. **Pass**, installed with Impactor (Sideloadly removed the HealthKit entitlement). Only Blood Glucose was asked for.
- [x] **MC-03:** Tap **Last 24 h**. Compare three readings (time and value) with the Apple Health app (Browse → Blood Glucose → Show All Data).
  - **Pass:** they match. Write "match" or "no match" only, no values.
  - Date / note: 2026-12-13. **Match.**
- [x] **MC-04:** Tap **Read 90 days**. Write down:
  - number of readings;
  - seconds taken;
  - source names shown;
  - how old the newest reading is (Dexcom documents up to about 3 hours).
  - Date / note: 2026-12-13. 24,537 readings in about 0.8 – 1 s. Newest reading about 1 hour old. Source name: **Dexcom G6** (shown in the "Last 24 h" list).

**Result:** works with limitations (2026-12-13), written up in [`docs/spikes/SPIKE-01.md`](spikes/SPIKE-01.md). Glucose stays in the MVP.

## After step 5: data survives

- [x] **MC-05:** Log a water entry.
  1. Force-quit the app (swipe it away) and reopen it. The entry is still there.
  2. Restart the phone and open the app. The entry is still there.
  - Date / note: 2026-12-13. **Pass.** The water entry was still there after a force-quit and after a phone restart.
- [ ] **MC-06:** Build and sideload the newer build over the old one. The entries are still there. Repeat after the next 7-day re-sign.
  - Date / note: 2026-12-13. Newer build: **pass.** The step-6 build was installed over the step-5 build and the water entries were still there. 2026-12-14: the build with steps 7–9 (the first database upgrade, version 1 → 4) was reported as "everything works". Also 2026-12-14: the build with steps 10–14 (database version 4 → 7) was reported as "it all works". Also 2026-12-14, step 14a build (no database change): meals with calories too high or too low for their protein, carbs and fat were refused and not saved, and logging 2 servings worked; the Targets screen check was also good. Meals logged before this build were not checked on the phone (none to hand; the automated tests cover them). Also 2026-12-14, step 16 build (database version 7 → 8): the earlier entries were still there. Also 2026-12-15, step 21 build (database version 8 → 9): reported as "everything works". After the weekly re-sign: *not tested yet*.
- [x] **MC-07:**
  1. Log water at 08:00 today.
  2. In Settings → General → Date & Time, switch "Set Automatically" off, pick another time zone (for example London) and open the app. The entry still shows **08:00** on the same day.
  3. Switch "Set Automatically" back on.
  - Date / note: 2026-12-13. **Pass.** The entry's time did not change after changing the time zone.

## After steps 13 and 17: speed

- [x] **MC-13:** A day with about 30 entries (and, after step 17, a full day of glucose) opens in under 2 seconds.
  - Date / note: 2026-12-15. **Pass.** The owner reported the speed check on the step 17 build as good.

## After step 16: Apple Health connection ⚠

- [x] **MC-08:**
  1. Settings → Apple Health → Connect. An explanation appears first.
  2. Tap **Continue**. The iOS sheet appears.
  3. Separately, check that **Not now** skips the sheet without any problem.
  - Date / note: 2026-12-14. **Pass.** **Continue** imported readings (number and time not noted), and iOS shows the app has access to Blood Glucose only. **Not now** works.

## After step 17: glucose on the dashboard ⚠

- [x] **MC-09:** Pick one day. The graph's shape and times match the Apple Health app for that day.
  - Date / note: 2026-12-15. **Pass.** The step 17 build (iOS build on the 4th try, after three runs GitHub could not give a Mac to) was reported as "graph works beautifully, all good".
- [x] **MC-10:** Go to the home screen, wait a minute and return to the app. The "last updated" time changes.
  - Date / note: 2026-12-15. **Pass**, reported together with MC-09 as "all good".

## After step 20: reminders

- [x] **MC-11:**
  1. Turn on water reminders, starting in the next few minutes, and set a meal reminder time.
  2. Close the app.
  - **Pass:** both notifications arrive. Their text is generic ("Time to drink some water" / "Time to log your meal") with no numbers or health data.
  - Date / note: 2026-12-15. **Pass.** Reported on the step 21 build as "notis work, all good". A reminder due while the app is open on screen is not shown (known gap, DESIGN §11.2); the owner chose to leave it for now.
- [x] **MC-12:**
  1. On a fresh install, the notification question only appears when you turn on the first reminder.
  2. Decline it.
  - **Pass:** the Reminders screen then explains how to turn notifications on in iOS Settings.
  - Date / note: 2026-12-15. **Pass**, reported together with MC-11 ("everything works"). Done on the existing install without deleting the app: the app had never asked for notifications before this build.

## After step 22: speed of logging

- [ ] **MC-14:** Time yourself. Each of these takes under 30 seconds from the dashboard: water quick-add, a saved meal, a saved supplement.
  - Date / note:

## After step 22b: daily check reminder

- [ ] **MC-11, again for the daily check:**
  1. In Settings → Reminders, turn on the daily-check reminder, a few minutes from now. Leave Creatine unticked and close the app.
  2. On another day, tick Creatine before the reminder time.
  - **Pass:** the first time, "Did you take your Creatine today?" arrives. On the day you ticked it, nothing arrives.
  - Date / note:

## Step 27: final acceptance

- [ ] **MC-15:** Turn on airplane mode. Logging, viewing, editing and summaries all work; only the glucose refresh can't get new data.
  - Date / note:
- [ ] **MC-16:**
  1. Settings → Accessibility → Display & Text Size → Larger Text: set it to the largest size. The app is still readable. Look especially at the top of the Today tab, the Glucose tab (Day, Week and Month) and the "This month" button. Then turn on Bold Text and look at the same places again.
  2. Turn on VoiceOver. It reads timeline items (type, time, amount).
  - Date / note:
- [ ] **MC-17:** Success criteria (SPEC §18):
  - [ ] SC-1 The dashboard shows a chronological daily timeline.
  - [ ] SC-2 Every record type can be created, viewed, edited and deleted.
  - [ ] SC-3 The test day from DESIGN §17.4, typed in by hand, shows the expected totals.
  - [ ] SC-4 Glucose readings for a sample day match Apple Health ⚠.
  - [ ] SC-5 Records survive a force-quit and a restart (MC-05, re-checked).
  - [ ] SC-6 Reminders arrive as configured (MC-11).
  - [ ] SC-7 The app runs on the iPhone 16 Pro.
  - Date / note:
- [ ] **MC-18:** Use the app for real on **14 consecutive days** (INITIATIVE success criterion 9).
  - Start date:
  - End date:
