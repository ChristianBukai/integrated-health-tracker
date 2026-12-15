# SPIKE-02 — Build and install pipeline (zero cost, no Mac)

> **Status (2026-12-13): works, with limitations.** Part 1 (step 1) and the HealthKit test (step 2) passed. The install must be done with Impactor.
> Question (EPICS_AND_USER_STORIES §3, SPEC OQ-3): can a Flutter app be built on GitHub Actions' free macOS runner, signed with a free Apple ID and sideloaded from Windows onto the iPhone 16 Pro, **with the HealthKit capability still working**?
> The checks are in the table below; the pipeline itself is DESIGN §11.1.

## Results

| # | Check | Result | Date |
|---|---|---|---|
| 1 | Flutter 3.47.9 on Windows; project created; tests pass | ✅ `flutter analyze` clean, `flutter test` 8/8 (step 1) | 2026-11-30 |
| 2 | Tests workflow green; iOS build workflow produces an `.ipa` | ✅ iOS build produced `integrated-health-tracker.ipa` (artifact `ios-app`, about 6 MB). Tests workflow green (checked on the Actions page 2026-12-13) | 2026-11-30 |
| 3 | Separate free Apple ID for signing | ✅ Created. Its details are **not** stored anywhere in the repository. | 2026-12-13 |
| 4 | Sideload the `.ipa`; the app opens (MC-01) | ✅ Sideloadly v0.80 on Windows. The app opens and shows its three tabs. | 2026-12-13 |
| 5 | Add HealthKit, rebuild, sideload; the Health permission sheet appears (MC-02) | ❌ with Sideloadly v0.80: "Missing com.apple.developer.healthkit entitlement". ✅ with Impactor 2.7.3: the sheet asked only for Blood Glucose, and reading works ([SPIKE-01](SPIKE-01.md)) | 2026-12-13 |
| 6 | macOS minutes one build used | Total duration: 4 min 53 s (run #1), 4 min 14 s (run #2) | 2026-12-13 |
| 7 | Final verdict | Works, with limitations | 2026-12-13 |

## What we learned (part 1)

- **No Mac needed.** The unsigned build on GitHub's macOS runner, signed and installed by Sideloadly on Windows, works. (From step 2 the install tool is Impactor; see part 2.)
- **Windows connection:** Sideloadly showed "no devices detected" until the iPhone was unlocked and "Trust This Computer" was accepted on the phone. After that it found the phone over USB **without iTunes installed**. Sideloadly's FAQ recommends the web (not Microsoft Store) version of iTunes if the phone isn't found.
- **On the phone**, two one-time settings were needed:
  1. Settings → General → VPN & Device Management → trust the signing Apple ID.
  2. Settings → Privacy & Security → Developer Mode → on, which restarts the phone.
- **Every 7 days:** with a free Apple ID the app stops opening after 7 days. Re-install the same `.ipa`, now with Impactor (GETTING_STARTED Part F3).
- **Podfile:** `ios/Podfile` was added by hand in step 1, so Flutter didn't link it into the Xcode settings files. The two `#include?` lines were added to `ios/Flutter/Debug.xcconfig` and `Release.xcconfig` before step 2, which adds the first plug-in. They're optional includes, so they change nothing until CocoaPods runs. The iOS builds with plug-ins have worked since step 2.

## What we learned (part 2)

- **The build is not the problem.** iOS build run #2 (commit `d953f13`) passed its entitlement check, and the `.ipa` downloaded to the PC contains `com.apple.developer.healthkit`.
- **Sideloadly v0.80 lost it.** The installed app opened, but "Request access", "Last 24 h" and "Read 90 days" failed with "Missing com.apple.developer.healthkit entitlement".
- **A free account is allowed to use HealthKit** according to Apple's "Supported capabilities (iOS)" table. So the likely cause is that the tool did not ask Apple to switch HealthKit on for the app ID (assumed; Sideloadly's code was not checked).
- **Impactor 2.7.3 kept it.** The same `.ipa` installed with Impactor shows the Health permission sheet and reads glucose. It asked to reset the signing certificate, which only affects apps signed earlier with this Apple ID. iTunes was already installed on the PC.

## Verdict

**Works, with limitations.** A free Apple ID can use HealthKit, installed from Windows at no cost. Limitations:

- The install and the weekly reinstall need **Impactor**, not Sideloadly. Impactor was archived on 2026-12-04 and gets no more fixes.
- The app stops opening after 7 days until it is reinstalled. Whether data and HealthKit access survive that is not tested yet (MC-06). Data does survive installing a newer build over the old one (MC-06, newer-build part).
