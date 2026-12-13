# SPIKE-03 — Storage verification (SQLite through `drift`)

> **Status (2026-12-13): the Windows part passed (step 3). The iPhone part is not tested yet (step 5).**
> Question (EPICS_AND_USER_STORIES §2): the database is chosen (DESIGN §9). Does it work in Windows tests, and does data survive a force-quit, a phone restart and the weekly reinstall on the iPhone?
> Checklist: DESIGN §9.2, "SPIKE-03 checks".

## Results

| # | Check (DESIGN §9.2) | Result | Date |
|---|---|---|---|
| 1a | Create, read, update and delete records in Windows tests | ✅ `test/data/database_test.dart` (`T-S3.1`) and the repository tests | 2026-12-13 |
| 1b | A transaction that fails is rolled back completely | ✅ `T-S3.1 a failed transaction is rolled back completely` | 2026-12-13 |
| 1c | Close and reopen a database **file**; the data is intact | ✅ `AC-25.1` tests, for water entries and settings | 2026-12-13 |
| 2a | On the iPhone: data survives a force-quit and a phone restart (MC-05) | Not tested yet (step 5) | |
| 2b | On the iPhone: data survives a newer build and the weekly re-sign (MC-06) | Not tested yet (step 5) | |
| 3 | A day with ~300 glucose readings and ~30 records opens in under 2 s (MC-13) | Not tested yet (step 17) | |

## What we learned (Windows part)

- **SQLite was found without any setup.** The `sqlite3` package (brought in by `drift`; version 3.5.2 is recorded in `pubspec.lock`) has a "build hook": a small script that runs during the build and adds a ready-made `sqlite3.dll` to it. The script downloads that file from the package's GitHub releases, so the first run on a new computer needs an internet connection. This settles risk TR-16 for this PC.
- **The GitHub tests workflow (Linux) has not run with the database yet.** It runs when these changes are pushed.
- **The Windows preview now needs Developer Mode in Windows.** `flutter_timezone` contains Windows code, and Flutter needs "symlink support" to build it. `flutter build windows` stops with that message on this PC. Tests and `flutter analyze` are not affected. To use the preview, turn on Settings → System → For developers → Developer Mode.
- **The iOS build has not run with these packages yet.** The next one (step 5) is the first check.
