# SPIKE-03 — Storage verification (SQLite through `drift`)

> **Status (2026-12-15): works.** The Windows part passed (step 3). On the iPhone, data survives a force-quit, a phone restart and installing newer builds, including database upgrades from version 1 to 9, and a full day opens in under 2 seconds. **Still open: the weekly re-sign (MC-06).**
> Question (EPICS_AND_USER_STORIES §3): the database is chosen (DESIGN §9). Does it work in Windows tests, and does data survive a force-quit, a phone restart and the weekly reinstall on the iPhone?
> Checklist: DESIGN §9.2, "Storage checks".

## Results

| # | Check (DESIGN §9.2) | Result | Date |
|---|---|---|---|
| 1a | Create, read, update and delete records in Windows tests | ✅ `test/data/database_test.dart` (`T-S3.1`) and the repository tests | 2026-12-13 |
| 1b | A transaction that fails is rolled back completely | ✅ `T-S3.1 a failed transaction is rolled back completely` | 2026-12-13 |
| 1c | Close and reopen a database **file**; the data is intact | ✅ `AC-25.1` tests, for water entries and settings | 2026-12-13 |
| 2a | On the iPhone: data survives a force-quit and a phone restart (MC-05) | ✅ The water entry was still there after both | 2026-12-13 |
| 2b | On the iPhone: data survives a newer build and the weekly re-sign (MC-06) | ◐ Newer builds passed, from step 6 to step 21 (database versions 1 → 9). Weekly re-sign not tested yet | 2026-12-13 – 2026-12-15 |
| 3 | A day with ~300 glucose readings and ~30 records opens in under 2 s (MC-13) | ✅ Reported as good on the step 17 build | 2026-12-15 |

## What we learned (Windows part)

- **SQLite was found without any setup.** The `sqlite3` package (brought in by `drift`; version 3.5.2 is recorded in `pubspec.lock`) has a "build hook": a small script that runs during the build and adds a ready-made `sqlite3.dll` to it. The script downloads that file from the package's GitHub releases, so the first run on a new computer needs an internet connection. This settles risk TR-16 for this PC.
- **The GitHub tests workflow (Linux) passes with the database** (runs for steps 3 and 4).
- **The Windows preview now needs Developer Mode in Windows.** `flutter_timezone` contains Windows code, and Flutter needs "symlink support" to build it. `flutter build windows` stops with that message on this PC. Tests and `flutter analyze` are not affected. To use the preview, turn on Settings → System → For developers → Developer Mode.
- **The iOS build works with these packages.** The step-5 app was installed on the iPhone and saves water entries (2026-12-13).

## What we learned (iPhone part)

- A water entry is still there after a force-quit and after a phone restart.
- Entries survive installing a newer build over the old one, without deleting the app. This includes every database upgrade so far (versions 1 → 9, MC-06 notes).
- An entry keeps its time when the phone's time zone changes (MC-07).
