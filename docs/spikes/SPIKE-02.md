# SPIKE-02 — Build and install pipeline (zero cost, no Mac)

> **Status: part 1 passed (step 1). Part 2, the HealthKit test, is still open (step 2).**
> Question (EPICS_AND_USER_STORIES §2, SPEC OQ-3): can a Flutter app be built on GitHub Actions' free macOS runner, signed with a free Apple ID and sideloaded from Windows onto the iPhone 16 Pro, **with the HealthKit capability still working**?
> Checklist: DESIGN §11.1.

## Results so far

| # | Check (DESIGN §11.1) | Result | Date |
|---|---|---|---|
| 1 | Flutter 3.47.9 on Windows; project created; tests pass | ✅ `flutter analyze` clean, `flutter test` 8/8 (step 1) | 2026-11-30 |
| 2 | Tests workflow green; iOS build workflow produces an `.ipa` | ✅ iOS build produced `integrated-health-tracker.ipa` (artifact `ios-app`, about 6 MB). Tests workflow result: *to confirm on the Actions page* | 2026-11-30 |
| 3 | Separate free Apple ID for signing | ✅ Created. Its details are **not** stored anywhere in the repository. | 2026-12-13 |
| 4 | Sideload the `.ipa`; the app opens (MC-01) | ✅ Sideloadly v0.80 on Windows. The app opens and shows its three tabs. | 2026-12-13 |
| 5 | Add HealthKit, rebuild, sideload; the Health permission sheet appears (MC-02) | ⏳ Step 2 | — |
| 6 | macOS minutes one build used | *not recorded yet* (Actions run page → "Total duration") | — |
| 7 | Final verdict | ⏳ after check 5 | — |

## What we learned (part 1)

- **No Mac needed so far.** The unsigned build on GitHub's macOS runner, signed and installed by Sideloadly on Windows, works.
- **Windows connection:** Sideloadly showed "no devices detected" until the iPhone was unlocked and "Trust This Computer" was accepted on the phone. After that it found the phone over USB **without iTunes installed**. Sideloadly's FAQ recommends the web (not Microsoft Store) version of iTunes if the phone isn't found.
- **On the phone**, two one-time settings were needed:
  1. Settings → General → VPN & Device Management → trust the signing Apple ID.
  2. Settings → Privacy & Security → Developer Mode → on, which restarts the phone.
- **Every 7 days:** with a free Apple ID the app stops opening after 7 days. Re-install the same `.ipa` with Sideloadly (GETTING_STARTED Part F3).
- **Podfile:** `ios/Podfile` was added by hand in step 1, so Flutter didn't link it into the Xcode settings files. The two `#include?` lines were added to `ios/Flutter/Debug.xcconfig` and `Release.xcconfig` before step 2, which adds the first plug-in. They're optional includes, so they change nothing until CocoaPods runs. **Verified only by the next iOS build (step 2).**

## Verdict

*Pending check 5 (step 2):* works / works with limitations / doesn't work.
