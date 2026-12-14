# SPIKE-01 — HealthKit glucose feasibility

> **Verdict (2026-12-13): works, with limitations. Glucose stays in the MVP.**
> Question (EPICS_AND_USER_STORIES §2): can the sideloaded app ask for and read Dexcom G6 blood-glucose samples from Apple Health? Checklist: DESIGN §10.5.
> This file holds counts and timings only, never glucose values.

## How it was tested

- iPhone 16 Pro with Dexcom G6 data in Apple Health.
- iOS build run #2 (commit `d953f13`), installed with **Impactor 2.7.3** using the separate free Apple ID.
- The temporary screen Settings → HealthKit test.
- Reported by the owner from the phone. Claude did not see the phone or any readings.

## Results

| Question | Result |
|---|---|
| Does the permission sheet ask only to read Blood Glucose? (MC-02) | ✅ Yes. Only Blood Glucose was there. |
| Do readings match the Apple Health app? (MC-03) | ✅ Match. |
| Readings in the last 24 hours | 252 |
| Readings in the last 90 days (MC-04) | 24,537 |
| Time to read 90 days | About 0.8 – 1 second |
| How old is the newest reading? | About **1 hour** |
| Source names | **Dexcom G6** |

## What this means

- **Reading works.** The history of at least 90 days is available (older data was not tried).
- **Speed is not a problem** for the 90-day first import (DESIGN §10.2).
- **Delay:** about 1 hour was seen, while SPEC and DESIGN expect about 3 hours. This is one observation. Decided 2026-12-14 (owner): the Glucose tab's note says the data may be delayed by up to 3 hours.
- **Source filter (DESIGN §10.2):** the Dexcom source name is `Dexcom G6`. Step 15 keeps samples from this source. No other source was reported.
- Not tested: what happens when permission is refused, and reading while the phone is locked.

## Limitations

1. **The install tool matters.** Sideloadly v0.80 removed the HealthKit entitlement; Impactor 2.7.3 kept it (SPIKE-02).
2. **Impactor's repository was archived on 2026-12-04**, so it gets no more fixes. If Apple changes its sign-in or signing service, it could stop working.
3. The free Apple ID's 7-day limit applies. Whether HealthKit access and app data survive the weekly reinstall is **not tested yet** (MC-06).

## Decision

The glucose steps (DESIGN §18: steps 15, 16, 17, 19 and 23) go ahead.
