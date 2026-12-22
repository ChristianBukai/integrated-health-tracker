# Software Design — Integrated Health Tracker

> **Status:** v1.2 (2026-12-15), approved by the owner (v1.0 on 2026-11-27). Changes are agreed with the owner; their history is in git. Which build steps are done: §18.
>
> **Purpose:** describe **how** the app is built to deliver what [`SPEC.md`](SPEC.md) requires. IDs refer to `SPEC.md` (FR-xx, NFR-xx) and [`EPICS_AND_USER_STORIES.md`](EPICS_AND_USER_STORIES.md) (US-xx, AC-xx.y).
> **For agents:** this document, `SPEC.md` and `EPICS_AND_USER_STORIES.md` together are the design input of `/implement`. Don't read all three in full: §0 says which parts a step needs. The step list is §18. The test commands are §17.2. The pinned versions are §11.2.

**Decision status markers**

| Marker | Meaning |
|---|---|
| ✅ **Decided** | Confirmed by the owner, or by the source documents. |
| 🟡 **Design choice** | Made in this design rather than by the owner. Agents follow it; changing it means changing this document. |
| ⚠ **Apple Health** | Uses Apple Health (HealthKit). Tested and working on the owner's iPhone ([`SPIKE-01`](docs/spikes/SPIKE-01.md), [`SPIKE-02`](docs/spikes/SPIKE-02.md)). |

---

## 0. Reading guide (for agents)

The planning documents are long (about 43,000 words together). An agent working on one step reads only what that step needs:

| Always | `CLAUDE.md`; the step's row in §18 and "Every agent step is done when" above the table; §17.2 (commands and naming); §11.2 (pinned versions); §17.6 (review checks) |
|---|---|
| **The step's criteria** | In `EPICS_AND_USER_STORIES.md` §4, only the user stories whose `AC-` IDs the step lists. In §17.3 below, only those rows (they name the test files). |
| Tables or migrations | §6.2 – §6.4, §7, §9.2 |
| Dates, times, sorting | §6.6 |
| Totals, targets, summaries, units | §6.5, §6.7, and §17.4 for the test data |
| Screens and navigation | §2.1, §3, §3.1, §4, §5, §16 |
| Apple Health ⚠ | §10, §13 |
| Reminders | §8.4 (daily check: also §8.5) |
| Validation messages | `SPEC.md` §10.1 |
| Build workflows | §11.1 |
| App icon | §4.1 |
| Saved supplements | §6.8, and `SPEC.md` §6.9 |

Open any other section when the step refers to it. If two documents disagree, `SPEC.md` wins over `DESIGN.md`, and both win over the code; stop and ask the owner (`CLAUDE.md`).

---

## 1. Design overview

The app is a **small, single-user, on-device iPhone app**. Most of it is ordinary "forms + lists + totals": the user types in records, the app stores them and shows them on a timeline and in summaries. The one technically risky part is reading glucose history from Apple Health.

Guiding design principles (from `project_context.md`):

1. **Simplest architecture that works.** No servers, user accounts or background services unless a requirement forces them.
2. **Validate risks first.** The build pipeline, HealthKit and storage are checked in the first steps (§18 steps 1–5) before feature work.
3. **Reliability over polish.** Correct timestamps, no lost or duplicated data.
4. **The timeline is the centre.** Every record type is designed to appear on the same day view.
5. **Imported data is kept separate** from manual data (different source, read-only).

| Decision | Status |
|---|---|
| iOS app for iPhone, tested on iPhone 16 Pro, minimum iOS 16.0 | ✅ Decided |
| Glucose source: Dexcom G6 → Apple Health → app | ✅ Decided · ✅ Verified (step 2, SPIKE-01) |
| Zero cost: no paid services, plans or memberships | ✅ Decided (owner) |
| No App Store, no TestFlight; personal sideloaded install only | ✅ Decided (owner) |
| Framework: **Flutter 3.47.9** (FlutterFlow ruled out: its free plan can't export or deploy) | ✅ Decided (owner; version pinned in §11.2) |
| Build in free cloud macOS (GitHub Actions) → sideload from Windows with a free Apple ID, using Impactor | ✅ Decided · ✅ Verified (steps 1–2, SPIKE-02) |
| No backend server; all data on the device | ✅ Decided (owner, SPEC OQ-6) |
| Local database: **SQLite through the `drift` package** | ✅ Decided (§9) |
| Local notifications for reminders (`flutter_local_notifications`) | 🟡 Design choice (built in step 20) |
| No state-management package; screens listen to database streams (§2.1) | 🟡 Design choice (built from step 4) |
| Coding agent: **Claude Code** with the `/implement` pipeline (implementer → verifier) | ✅ Decided (owner) |

---

## 2. Application architecture

**Plain-language explanation:** the app is split into **layers**, like floors of a building. Each layer only talks to the one below it. This keeps the code organised: screens don't need to know *how* data is saved, and the storage code doesn't need to know *what screens look like*. It also means that if something fails (for example HealthKit), only one layer is affected.

```mermaid
flowchart TB
    subgraph UI["1. Presentation layer (screens)"]
        S1[Dashboard / Timeline]
        S2[Entry forms]
        S3[Glucose ⚠]
        S4[Summaries]
        S5[Settings]
    end

    subgraph LOGIC["2. Application logic layer (services)"]
        L1[Timeline service]
        L2[Nutrition calculator]
        L3[Targets service]
        L4[Summary service]
        L5[Glucose sync service ⚠]
        L6[Reminder service]
        L7[Units formatter]
        L8[Validation + record time]
    end

    subgraph DATA["3. Data layer"]
        R1[Repositories<br/>one per record group]
        DB[(SQLite database via drift)]
    end

    subgraph PLATFORM["4. Platform adapters (iOS features)"]
        HK[HealthKit adapter ⚠]
        NT[Notifications adapter]
    end

    UI --> LOGIC
    UI --> R1
    LOGIC --> R1
    R1 --> DB
    L5 --> HK
    L6 --> NT
    HK -. "read-only" .-> AH[(Apple Health)]
    NT -. "schedules" .-> IOS[iOS notification system]
```

- **No server and no internet dependency** for core features (NFR-02, NFR-09).
- **Screens may call repositories directly** for simple save, update, delete and lists. Anything with rules (totals, targets, summaries, sync, reminders, units) goes through a service.
- **Adapters** wrap iOS-specific features. Keeping HealthKit inside one adapter means a HealthKit problem affects only the adapter and the glucose sync service.
- **Other platforms:**
  - The app is also created for **Windows**, so the owner can preview it on the PC (`flutter run -d windows`, optional).
  - On any platform other than iOS, the HealthKit adapter reports "not available" and the notifications adapter does nothing. Every glucose and reminder screen must handle that state.
- **Testability:**
  - Services receive their dependencies (repositories, adapters, a `Clock`) through their constructor.
  - Tests pass in-memory databases, fakes and fixed clocks. No test touches a real HealthKit, notification system or the current time.

### 2.1 How screens get data (state management) 🟡

**Plain-language explanation:**
- **State management** is how a screen learns that data changed and redraws itself.
- Many Flutter apps add a separate package for this. This app doesn't need one.
- Instead, the database itself announces changes. drift's "watch" queries return a **stream**, a pipe that delivers a fresh result every time the underlying tables change.
- A screen wraps its content in a `StreamBuilder`. After a save, edit or delete, every screen showing that data updates automatically. This is how AC-02.5, AC-13.4 and AC-26.3 are met.

Rules:

1. Repositories expose `watch…` methods (streams) for anything a screen displays, and `Future`-returning methods for writes.
2. Services that combine data return streams built from repository streams. For example, the timeline service merges the per-type streams for one `local_date`.
3. One `AppServices` object is created in `main.dart`. It holds the database, every repository, every service and both adapters. It is made available to all screens through one `InheritedWidget` (`ServicesScope`). Tests build their own `AppServices` with fakes.
4. Screen-local, temporary state (for example a half-filled form) uses `StatefulWidget`.
5. No extra state-management package (no Provider, Riverpod, BLoC, GetX).

---

## 3. Main application components

| Component | File (§16) | Responsibility | Key requirements |
|---|---|---|---|
| **Timeline service** | `services/timeline_service.dart` | Gathers all records for one local date from every repository, converts them into `TimelineItem`s and sorts them (§6.6). | FR-01 – FR-06 |
| **Nutrition calculator** | `services/nutrition_calculator.dart` | Sums food items into meal totals and meals into daily totals with "incomplete" / "not recorded" flags. Scales saved meals by servings. Calculates remaining/exceeded (§6.7). | FR-27, FR-29, FR-32, NFR-05 |
| **Targets service** | `services/targets_service.dart` | Stores dated targets and returns the target in effect on any date (§6.7). | FR-31, FR-33, FR-38 |
| **Summary service** | `services/summary_service.dart` | Weekly and monthly averages, counts and "n of N days" coverage (§6.7). | FR-44 – FR-46 |
| **Glucose sync service** ⚠ | `services/glucose_sync_service.dart` | Asks the HealthKit adapter for readings, saves them without duplicates and records the sync status (§10). | FR-13 – FR-18 |
| **Reminder service** | `services/reminder_service.dart` | Turns reminder settings into daily repeating local notifications. It cancels and rebuilds them on every settings change and at app launch (§8.4). From step 22b also the daily-check reminder, as single notifications for the next 7 days (§8.5). | FR-48 – FR-50 |
| **Units formatter** | `services/units_formatter.dart` | Converts stored canonical values to display units and user input back to canonical units, with fixed rounding (§6.5). | FR-55 |
| **Validation** | `services/validation.dart` | All input rules of SPEC §10.1 with their exact messages, as pure functions. | SPEC §10 |
| **Record time** | `services/record_time.dart` | Calculates `occurred_at_utc`, `utc_offset_min`, `time_zone` and `local_date` from what the user entered (§6.6). | NFR-06 |
| **Clock** | `services/clock.dart` | Supplies "now" and the device time zone, so tests can fix both. | NFR-06 |
| **Repositories** | `data/repositories/*.dart` | The only code that reads and writes the database. There is one per record group. Every write runs in a transaction. | FR-51, FR-52 |
| **HealthKit adapter** ⚠ | `platform/healthkit_adapter.dart` | A thin wrapper around the `health` package: availability, read-permission request, query by date range, result mapping. | FR-11, FR-12 |
| **Notifications adapter** | `platform/notifications_adapter.dart` | A thin wrapper around `flutter_local_notifications`: permission, schedule a daily repeating notification, schedule a single one (step 22b), cancel by ID range. | FR-49 |

### 3.1 Internal API (service operations)

**Plain-language explanation:**
- An **API** is the list of operations one part of the software offers to another. This app has **no server**, so there is no web API.
- Its API is the set of operations the screens call on the services and repositories.
- Defining these before coding means each screen and each service can be built and tested separately.
- These are descriptions, not code. The implementer chooses exact Dart names, but must keep the inputs and outputs.

| Component | Operation | Input | Output | Used by |
|---|---|---|---|---|
| Timeline service | Watch day | local date, optional set of visible types | stream of the day's `TimelineItem`s, sorted (§6.6) | Dashboard (FR-01 – FR-06, FR-10) |
| Nutrition calculator | Meal totals / Daily totals | the items of one meal / the meals and supplements of one local date | for each nutrient: total or "not recorded", plus an incomplete flag | Meal form, overview, nutrition review (FR-27, FR-32) |
| Nutrition calculator | Scale | meal items, servings (0 < s ≤ 10) | copied items with quantities and nutrients × s | "Use saved meal" (FR-29) |
| Nutrition calculator | Progress | consumed, target | remaining amount, or exceeded amount, or "no target" | Overview, nutrition review (FR-32) |
| Targets service | Watch targets on date | local date | stream of the nutrition and water targets in effect that day | Overview, nutrition review (FR-33) |
| Targets service | Set target | measure, amount or none, effective date (= today) | stored target | Targets screen (FR-31, FR-38) |
| Summary service | Watch summary | week or month, any date inside the period | stream of the summary figures with "n of N days" and glucose stats ⚠ | Summaries screen (FR-44 – FR-46) |
| Glucose sync service ⚠ | Is available / Request read access | — | whether Apple Health is available; asks iOS for read access | Connect screen, Settings → Apple Health (FR-11, FR-12) |
| Glucose sync service ⚠ | Initial import | — | number of readings imported, or an error | Connect flow (FR-13) |
| Glucose sync service ⚠ | Refresh | — | updated sync status (last success, newest reading, last error) | App open / foreground / Refresh button (FR-16, FR-17) |
| Glucose repository ⚠ | Watch readings in range | start and end local date | stream of readings | Glucose graphs (FR-19, FR-21) |
| Reminder service | Apply settings | the current reminder settings | notifications rescheduled, or "permission not granted" | Reminders screen, app launch (FR-48, FR-49) |
| Record repositories (one per type) | Save / Update / Delete / Watch by date / Get by ID | a record or its ID; a local date | the saved record, or a typed error (`SaveFailed`) | Forms, detail view (FR-51 – FR-54) |
| Saved-items repositories | Watch all / Save / Update / Delete | saved meal (with items) or saved supplement | the saved item | Pickers, library screens (FR-28 – FR-30, FR-43) |
| Settings repository | Watch settings / Update | unit choices and flags (§6.4 `app_settings`) | current settings | Units, welcome, connect screens |
| Units formatter | Format / Parse | value, measure, chosen unit | display string with unit label / canonical value | Every screen showing glucose, weight or water (FR-55) |
| HealthKit adapter ⚠ | Is available / Request read access / Read glucose | date range | samples (uuid, value in mg/dL, time, source name) | Glucose sync service only |
| Notifications adapter | Request permission / Schedule daily / Schedule once (22b) / Cancel range | ID, time of day (and date), title, body | permission state | Reminder service only |

**Rules:**
- Screens never touch the database or HealthKit directly. They go through repositories and services.
- Every repository write is all-or-nothing (a transaction).
- Repositories throw one error type, `SaveFailed`, which forms catch to show AC-25.5's message.

---

## 4. Main screens and their responsibilities

| Screen | File folder (§16) | Responsibility | Stories |
|---|---|---|---|
| **Welcome** (first launch) | `screens/onboarding/` | Shows the disclaimer (FR-56) with an "I understand" button. Shown until it is acknowledged. It then offers to connect Apple Health ⚠, which can be skipped. | US-29, US-05 |
| **Dashboard (Today tab)** | `screens/dashboard/` | Date header with previous/next, date picker and Today; daily overview; glucose day graph ⚠; chronological timeline; "Add" button; the daily checks, today only (Should, §8.5); type filter (Could). | US-01 – US-04, US-08, US-21 |
| **Add-entry chooser** | `screens/entry_forms/` | Pick a record type: meal, insulin, exercise, water, sleep, weight, supplement. | US-03 |
| **Meal form** | `screens/entry_forms/` | Time, meal type, name and, for a new or one-item meal, the nutrition values directly ("simple meal", SPEC §6.3, stored as one item); for a meal with two or more items, the food items list and live totals. "Use saved meal", "Save as saved meal", servings. | US-10, US-11 |
| **Food item form** | `screens/entry_forms/` | Name, quantity + unit, kcal, macros, and a collapsible "More nutrients" section with the 14 micronutrients. | US-10 |
| **Insulin / Exercise / Water / Sleep / Weight / Supplement forms** | `screens/entry_forms/` | One simple form per type, using `validation.dart`. Water has quick-add buttons; supplement has a saved-supplement picker, "Use saved supplement" (Should, §6.8). | US-14 – US-18, US-20, US-21 |
| **Entry detail** | `screens/entry_detail/` | Read-only view of any record. Manual records offer Edit and Delete (with confirmation); imported glucose offers neither. | US-26 |
| **Nutrition review** | `screens/dashboard/` | Opened by tapping the overview: per nutrient consumed / target / remaining or exceeded. | US-13 |
| **Glucose tab** ⚠ | `screens/glucose/` | Day graph (and week/month, Should), sync status, delay note, Refresh. Added in step 17. | US-07 – US-09 |
| **Summaries tab** | `screens/summaries/` | Week / month toggle, period navigation, figures, optional tap-through to a day. | US-22 – US-24 |
| **Settings tab** | `screens/settings/` | Targets, units, reminders, Apple Health ⚠, saved meals, saved supplements, weight history (+ chart, Could), about. | US-12, US-16, US-18, US-19, US-21, US-27, US-28, US-29 |


### 4.1 App icon 🟡 (SPEC §6.8)

**The drawing ("day window").** Coordinates are on a 100 × 100 square and are scaled to each image size. Colours are from `ColorScheme.fromSeed(seedColor: appSeedColor)` in light mode (today's values in brackets):

| Layer, bottom to top | Shape | Colour |
|---|---|---|
| Background | The full square, no transparency. iOS rounds the corners itself. | `primary` (#006A60) |
| Day ring | Circle outline, centre (50, 50), radius 34, line width 3 | `tertiaryContainer` (#CCE5FF) |
| Sky | Filled circle, centre (50, 50), radius 28. Everything in this row and the next two is clipped to this circle. | `primaryContainer` (#9EF2E4) |
| Hills | Area below the curve: from (18, 58), cubic to (50, 54) with controls (30, 44) and (40, 44), cubic to (82, 50) with controls (60, 64) and (70, 66), then down to (82, 82), across to (18, 82) and closed | `tertiary` (#456179), the glucose graph's colour |
| Curve | The same curve as the hills' top edge, line width 3.5, round ends | white |
| Entry dots | Filled circles, radius 3.8, at (34.8, 47), (50, 54) and (65.3, 61.8) | white |

**How the images are made** (no new tool or package):
- The seed colour moves to one constant, `appSeedColor` in `lib/app_colors.dart`, used by both `app.dart` and the icon drawing. Changing the app's colours is then a one-line change, followed by redrawing the icon.
- `tool/make_app_icon_test.dart` draws the icon with Flutter's own canvas (`dart:ui`) and writes every PNG listed in `ios/Runner/Assets.xcassets/AppIcon.appiconset/Contents.json`, each drawn directly at its pixel size (size × scale), so small icons stay sharp. It is run by hand (§17.2), not by `flutter test`, because it lives outside `test/`. If Flutter refuses to run a file outside `test/`, stop and ask the owner.
- `test/app_icon_test.dart` checks that every listed file exists at its pixel size, and that the 1024-pixel icon is fully opaque and uses the current theme colours (the background corner and the sky). So if the app's colours change and the icon is not redrawn, the tests fail.
- The Windows preview keeps Flutter's icon.

---

## 5. Navigation structure 🟡

A bottom **navigation bar** (Material 3 `NavigationBar`) is a standard phone pattern.
- It has four tabs: Today, **Glucose** ⚠, Summaries and Settings. (The Glucose tab was added in step 17; before that there were three.)
- Logging always starts from the dashboard's "Add" button, so it never depends on which tab the user is on.
- Navigation between screens uses Flutter's standard `Navigator` with `MaterialPageRoute`. No routing package is used.

```mermaid
flowchart LR
    W[Welcome<br/>until acknowledged] --> T

    subgraph Tabs
        T[Today<br/>Dashboard + Timeline]
        G[Glucose ⚠<br/>from step 17]
        S[Summaries]
        X[Settings]
    end

    T -->|+ Add| A[Add-entry chooser]
    A --> F1[Meal form] --> F1a[Food item form]
    A --> F2[Insulin / Exercise / Water /<br/>Sleep / Weight / Supplement forms]
    T -->|tap item| D[Entry detail] -->|Edit| F2
    D -->|Edit meal| F1
    T -->|tap overview| NR[Nutrition review]
    S -->|tap day| T
    G -->|tap day| T
    X --> X1[Targets]
    X --> X2[Units]
    X --> X3[Reminders]
    X --> X4[Apple Health ⚠]
    X --> X5[Saved meals]
    X --> X5b[Saved supplements]
    X --> X6[Weight history + chart]
    X --> X7[About / disclaimer]
```

---

## 6. Data model

### 6.1 Approach: one table per record type

**Decision:** each record type has its own table (meals, insulin events, water intakes, …) with a shared set of common columns. The timeline is built by reading each table for the selected day and merging the results.

**Why, in plain language:** each record type has different fields (a meal has food items; a sleep record has a start and an end). Separate tables keep each one simple and validated. The alternative, one big "events" table with many optional columns, is quicker to start but harder to keep correct, and correctness matters more here (NFR-05).

### 6.2 Common columns (every manual record table)

| Column | SQLite type | Rule | Purpose |
|---|---|---|---|
| `id` | TEXT, primary key | UUID version 4, generated by the app (`uuid` package) | Unique identifier. |
| `occurred_at_utc` | INTEGER, not null | Milliseconds since 1970-01-01 00:00 UTC | When it happened (for sleep: the start). |
| `utc_offset_min` | INTEGER, not null | Offset from UTC in minutes at that moment, e.g. `60` or `120` | Lets the app show the time as it was entered (§6.6). |
| `time_zone` | TEXT, not null | IANA name from the phone, e.g. `Europe/Bratislava` | Records where the user was (SPEC §9.1). |
| `local_date` | TEXT, not null, indexed | `YYYY-MM-DD` | The calendar day the record belongs to (§6.6). |
| `created_at_utc` | INTEGER, not null | ms since epoch | Tie-break ordering (FR-02), troubleshooting. |
| `updated_at_utc` | INTEGER, not null | ms since epoch | Troubleshooting. |
| `source` | TEXT, not null | `manual` or `apple_health` (CHECK) | Manual vs imported (FR-05). |
| `notes` | TEXT, nullable | ≤ 500 characters, trimmed | Optional free text. |

**Why store UTC and an offset?**
- **UTC** (one world clock) is unambiguous for sorting.
- The **offset** lets the app show "08:00" for a breakfast logged at 08:00, even after the user travels or the clocks change for daylight saving (NFR-06, AC-01.9, AC-01.10).
- Times are whole milliseconds, so two records saved quickly one after the other still sort correctly.

### 6.3 Entities (overview)

| Entity (table) | Main columns, in addition to the common columns | Schema version added (§18) |
|---|---|---|
| `water_intakes` | `amount_ml` | 1 (step 3) |
| `app_settings` (single row) | units, flags | 1 (step 3) |
| `insulin_events` | `units`, `insulin_type?` | 2 (step 7) |
| `exercise_sessions` | `activity_type`, `custom_name?`, `duration_min`, `intensity?` | 2 (step 7) |
| `sleep_records` | `end_utc`, `end_utc_offset_min` (start = `occurred_at_utc`) | 3 (step 8) |
| `weight_measurements` | `weight_kg` | 3 (step 8) |
| `supplement_intakes` | `name`, `amount?`, `amount_unit?` | 4 (step 9) |
| `meals` + `meal_items` | `meal_type?`, `name?`; items with nutrients | 5 (step 10) |
| `saved_meals` + `saved_meal_items` | `name`; items with nutrients | 6 (step 11) |
| `nutrition_targets`, `water_targets` | measure, amount, `effective_from` | 7 (step 12) |
| `glucose_readings` ⚠, `glucose_sync_state` ⚠ | `value_mg_dl`, `healthkit_uuid`, `source_name`; sync status | 8 (step 15) |
| `reminder_settings` | kind, enabled, times | 9 (step 20) |
| `saved_supplements` | `name`, `default_amount?`, `default_unit?`, micronutrients of one piece | 10 (step 22) |
| `supplement_intakes`, added columns | micronutrients of one piece | 11 (step 22a) |
| `saved_supplements` and `app_settings`, added columns | `daily_check`; `daily_check_time?` | 12 (step 22b) |

The rule is "each step that changes tables raises the version by one". The current version is `schemaVersion` in `lib/data/app_database.dart`.

### 6.4 Tables, column types and constraints

"Common" means all columns of §6.2. "?" means nullable. All text is trimmed before saving.

**`water_intakes`:** common + `amount_ml` INTEGER not null, 1 – 5,000.

**`insulin_events`:** common +
- `units` REAL not null, > 0 and ≤ 100;
- `insulin_type?` TEXT ≤ 100.

**`exercise_sessions`:** common +
- `activity_type` TEXT not null, CHECK in (`strength`, `cardio`, `walking`, `other`);
- `custom_name?` TEXT ≤ 100;
- `duration_min` INTEGER not null, 1 – 600;
- `intensity?` TEXT, CHECK in (`low`, `moderate`, `high`).

**`sleep_records`:** common, where `occurred_at_utc` / `utc_offset_min` describe the **start** +
- `end_utc` INTEGER not null, greater than `occurred_at_utc`, at most 24 h later;
- `end_utc_offset_min` INTEGER not null.
- `local_date` is the date of the **end** (wake-up day).

**`weight_measurements`:** common + `weight_kg` REAL not null, 20 – 400, stored rounded to 2 decimals.

**`supplement_intakes`:** common +
- `name` TEXT not null ≤ 100;
- `amount?` REAL ≥ 0;
- `amount_unit?` TEXT ≤ 20;
- the 14 micronutrient columns of `meal_items` (`fibre_g` … `folate_ug`), nullable, ≥ 0: the content of **one** `amount_unit`, not of the whole amount (added in version 11, §6.8).

**`meals`:** common +
- `meal_type?` TEXT, CHECK in (`breakfast`, `lunch`, `dinner`, `snack`);
- `name?` TEXT ≤ 100.

**`meal_items`:**
- `id` TEXT primary key (UUID);
- `meal_id` TEXT not null → `meals.id`, ON DELETE CASCADE;
- `position` INTEGER not null (display order);
- `name` TEXT not null ≤ 100;
- `quantity` REAL not null > 0;
- `quantity_unit` TEXT not null ≤ 20;
- **nutrient columns**, all REAL, nullable, ≥ 0:
  - `kcal` ≤ 5,000;
  - `protein_g`, `carbs_g`, `fat_g` ≤ 1,000 each;
  - `fibre_g`;
  - `sodium_mg`, `potassium_mg`, `calcium_mg`, `magnesium_mg`, `iron_mg`;
  - `vitamin_a_ug`, `vitamin_c_mg`, `vitamin_d_ug`, `vitamin_e_mg`, `vitamin_k_ug`, `vitamin_b6_mg`, `vitamin_b12_ug`, `folate_ug`.
- That is 4 energy/macro columns plus the 14 micronutrients decided in SPEC OQ-9, with units from SPEC §9.3.

**`saved_meals`:**
- `id` TEXT primary key;
- `name` TEXT not null ≤ 100;
- `created_at_utc`, `updated_at_utc` INTEGER.

**`saved_meal_items`:** same columns as `meal_items`, with `saved_meal_id` → `saved_meals.id` ON DELETE CASCADE instead of `meal_id`.

**`nutrition_targets`:**
- `id` TEXT primary key;
- `measure` TEXT not null, CHECK in the 18 nutrient column names above;
- `daily_amount?` REAL > 0, where **null means "no target from this date on"**;
- `effective_from` TEXT `YYYY-MM-DD` not null;
- `updated_at_utc` INTEGER;
- UNIQUE (`measure`, `effective_from`).

**`water_targets`:**
- `id` TEXT primary key;
- `daily_amount_ml?` INTEGER > 0, where null means "no target";
- `effective_from` TEXT not null UNIQUE;
- `updated_at_utc` INTEGER.

**`saved_supplements`:**
- `id` TEXT primary key;
- `name` TEXT not null ≤ 100;
- `default_amount?` REAL ≥ 0;
- `default_unit?` TEXT ≤ 20;
- the 14 micronutrient columns of `meal_items` (`fibre_g` … `folate_ug`), nullable, ≥ 0: the content of **one** `default_unit` (§6.8);
- `daily_check` INTEGER (0/1) not null, default 0 (added in version 12, §8.5);
- `created_at_utc`, `updated_at_utc` INTEGER.

**`reminder_settings`:**
- `kind` TEXT primary key, CHECK in (`water`, `meal`);
- `enabled` INTEGER (0/1) not null;
- **water only:**
  - `interval_min?` INTEGER in (30, 60, 90, 120, 180, 240);
  - `active_from?`, `active_to?` TEXT `HH:MM`, with `active_from` before `active_to`;
- **meal only:** `fixed_times?` TEXT, a JSON array of 1 – 6 `HH:MM` strings;
- `updated_at_utc` INTEGER.

**`app_settings`** (exactly one row, `id` = 1):

| Column | Type and allowed values | Default |
|---|---|---|
| `glucose_unit` | TEXT, `mg_dl` / `mmol_l` | `mg_dl` |
| `weight_unit` | TEXT, `kg` / `lb` | `kg` |
| `water_unit` | TEXT, `ml` / `fl_oz` | `ml` |
| `disclaimer_accepted` | INTEGER, 0/1 | 0 |
| `health_connect_attempted` | INTEGER, 0/1 | 0 |
| `notifications_requested` | INTEGER, 0/1 | 0 |
| `daily_check_time` | TEXT `HH:MM`, nullable; null means the daily-check reminder is off (added in version 12, §8.5) | null |

**`glucose_readings` ⚠:**
- `id` TEXT primary key;
- `healthkit_uuid` TEXT not null **UNIQUE**;
- `occurred_at_utc` INTEGER not null, `utc_offset_min` INTEGER, `time_zone` TEXT;
- `local_date` TEXT, indexed;
- `value_mg_dl` REAL not null;
- `source_name` TEXT not null;
- `source` = `apple_health`;
- `imported_at_utc` INTEGER not null.
- There is no `notes` and no `updated_at_utc`, because readings are read-only (FR-22).

**`glucose_sync_state` ⚠** (exactly one row, `id` = 1):
- `last_attempt_at_utc?`, `last_success_at_utc?`, `newest_reading_at_utc?` INTEGER;
- `last_error?` TEXT.

**Micronutrients as fixed columns:**
- **Decision:** one optional column per nutrient. This is the simplest to query and to understand.
- **Trade-off:** adding a nutrient later means a small database migration, which is accepted.
- **Alternative rejected:** a flexible "nutrient name/value" table. It makes every total calculation more complex, which is not worth it for the MVP.

### 6.5 Units: storage, conversion and rounding

Values are **stored** in one canonical unit and converted only for display and input (FR-55). This avoids mixed-unit totals.

| Measure | Stored as | Display option and conversion | Display rounding |
|---|---|---|---|
| Glucose | mg/dL (REAL) | mmol/L = mg/dL ÷ 18.016 | mg/dL whole number; mmol/L 1 decimal |
| Weight | kg (REAL, 2 decimals) | lb = kg × 2.20462262; input in lb → kg = lb ÷ 2.20462262, rounded to 2 decimals | 1 decimal in both units |
| Water | ml (INTEGER) | US fl oz = ml ÷ 29.5735295625; input in fl oz → ml rounded to a whole number | ml whole number; fl oz 1 decimal |
| Energy | kcal | — | whole number |
| Macros, fibre | g | — | 1 decimal |
| Minerals, vitamins C, E, B6 | mg | — | 1 decimal |
| Vitamins A, D, K, B12, folate | µg | — | 1 decimal |
| Durations | minutes / ms | shown as "7 h 49 min" | whole minutes |

**Rounding rule:** half away from zero (2.25 → 2.3, −2.25 → −2.3). It is applied **only when displaying**, never before calculating, so totals are computed from unrounded stored values. Validation limits for converted inputs are checked **after** conversion to the canonical unit.

### 6.6 Time rules

1. **Saving:**
   - The user enters a local date and time.
   - `record_time.dart` converts it to `occurred_at_utc`, using the device's time zone at that date and time.
   - It stores that moment's `utc_offset_min` and `time_zone`, and sets `local_date` to the entered date.
   - For sleep, the same is done for the end (`end_utc`, `end_utc_offset_min`), and `local_date` is the **end** date.
2. **Displaying:**
   - A record's time is shown as `occurred_at_utc + utc_offset_min`. That is the time as entered, regardless of the phone's current time zone (AC-01.9).
   - Sleep shows start and end in their own offsets.
3. **Day membership:** a day view shows exactly the records whose `local_date` equals that day. Records never move between days when the device time zone changes, and daylight-saving changes cannot duplicate or drop them (AC-01.10).
4. **Sorting a day** (FR-02):
   - by the sort time (sleep → `end_utc`; every other type → `occurred_at_utc`);
   - then by `created_at_utc`;
   - then by `id`.
5. **Editing** a record's date or time recalculates all four time columns.
6. **Future check:** a record (for sleep, its end) more than 5 minutes after the current time is rejected with "Time can't be in the future." (SPEC §10.1, AC-03.6). When editing, a date and time left unchanged (to the minute) is not checked again and counts as already confirmed (SPEC §10.1).
7. **"Today"** is the device's current local date.
8. **Weeks** run Monday – Sunday (SPEC OQ-14). **Months** are calendar months. Both use `local_date`.
9. **Glucose readings** ⚠ get `time_zone` from the device's time zone at import time, and `utc_offset_min` and `local_date` from that zone's offset **at the moment of the reading** (so a winter reading imported in summer keeps its winter time) (trade-off in §14).

### 6.7 Calculation rules

**Totals** (nutrition calculator), for one nutrient over a set of food items:
- If **no** item has a value: the result is "not recorded". It is shown as "—", never as 0.
- Otherwise the total is the sum of the values present, and it is marked **incomplete** if at least one item has no value (AC-10.6).
- Meal total = its items. Daily total = all items of all meals with that `local_date`.
- **Supplements** (from step 22a) are added to the **daily** total of the 14 micronutrients: amount × value of one piece, for each supplement record of that `local_date`. They never change kcal, macros or meal totals. A supplement without a value adds nothing and does not make a total incomplete; only food items do.

**Calorie check** (validation, SPEC §6.3; owner decision). Input only: no table or database constraint changes.
- macro kcal = 4 × protein + 4 × carbs + 9 × fat, over the values filled in; margin = the larger of 20 and 10 % of kcal.
- Refused if kcal is entered and (a) macro kcal > kcal + margin, or (b) protein, carbs and fat are all filled in and kcal > macro kcal + 2 × fibre + margin. Exactly on the margin is accepted.
- {sum} in the message is macro kcal for (a), and macro kcal + 2 × fibre for (b), rounded to a whole number.
- Runs after the per-field limits, on: the simple meal form, the food item form, every item when a meal or saved meal is saved (naming the food that fails), saved-meal values before servings are applied, and the Targets screen (all values shown).

**Servings** (saved meals): every `quantity` and every nutrient value is multiplied by the servings factor, 0 < factor ≤ 10, when the meal is copied (AC-11.3). The copy is a new, independent meal (snapshot).

**Targets:**
- *In effect on date D* = the row with the newest `effective_from` ≤ D for that measure. If its amount is null, or there is no such row, there is no target.
- *Setting a target* stores or replaces the row (measure, `effective_from` = today). Changing it twice on one day therefore keeps the last value (AC-12.4), and past days are unaffected (AC-12.3).

**Progress:** remaining = target − consumed.
- If remaining ≥ 0, it is shown as "remaining <x>".
- Otherwise it is shown as "exceeded by <|x|>" (AC-13.2).

**Summaries** (period = a week or a calendar month, N = number of days in the period):

| Figure | Rule |
|---|---|
| Average daily kcal / protein / carbs / fat | For each nutrient: the sum over days that have at least one recorded value of it, ÷ the number of those days (n). Shown with "avg over n of N days". |
| Average daily water | Sum of `amount_ml` over days with ≥ 1 water entry ÷ those days. |
| Exercise | Number of sessions, and the sum of `duration_min`. |
| Average sleep | Per day: the sum of the durations of sleep records with that `local_date`; then the average over days with sleep. |
| Weight | First = earliest `occurred_at_utc` in the period; last = latest. |
| Supplements | Number of records. |
| Glucose ⚠ | Count, mean, minimum and maximum of `value_mg_dl`, and the number of days with ≥ 1 reading. Converted for display only. |
| Empty period | If no figure has data: "No records in this period." |

**Graph gaps** ⚠: consecutive readings more than **15 minutes** apart are drawn as separate line segments (AC-08.3). Dexcom records about every 5 minutes.

### 6.8 Saved supplements and the starter list (SPEC §6.9)

**Plain-language explanation:** one line of the list describes one tablet or capsule. You log how many you took, and the app multiplies.

**Starter list.** Values are for **one piece**, worked out from the product labels as read on 2026-12-21 (label serving ÷ number of pieces in it). They are product facts, not records of anyone's intake. Agents use this table as it is and do not look the products up again.

| Name | Amount and unit | Micronutrients of one piece |
|---|---|---|
| Ashwagandha 500 mg (GymBeam) | 1 capsule | — |
| Creatine | no amount, unit g | — |
| Magnesium bisglycinate (GymBeam) | 1 capsule | magnesium 75 mg |
| Men's Essentials (GymBeam) | 1 tablet | magnesium 42 mg, iron 7.25 mg, A 250 µg, C 120 mg, D 2.5 µg, E 10 mg, K 37.5 µg, B6 2.8 mg, B12 5 µg, folate 200 µg |
| Omega 3 (GymBeam) | 1 capsule | E 1 mg |
| Vitality Complex (GymBeam) | 1 tablet | magnesium 60 mg, iron 3.5 mg, A 200 µg, C 250 mg, E 12 mg, B6 1.4 mg, B12 2.5 µg, folate 200 µg |
| Vitamin D3 Plus 5600 IU (My Power Way) | 1 capsule | D 140 µg |

**Rules:**
- The entries are inserted **once**: in `onCreate` for a new database, and in the 9 → 10 upgrade for an existing one. Nothing checks for them later, so an edited or deleted entry stays that way (AC-21.5). The names are in `strings.dart` (R-07).
- The list and the picker are sorted by name, ignoring case.
- **Step 22** stores the micronutrients of the starter entries but does not show or count them. Editing an entry keeps them. Step 22a uses them. Supplements logged before 22a have no values and are not counted afterwards.
- **Picking** copies name, amount, unit and (from 22a) micronutrients into the form; there is no link to the list. All fields can be changed before saving.
- **Changing the name or unit** in the form removes the copied micronutrients, because they belong to another product (AC-21.9). Changing the amount keeps them. The same applies when a saved record is edited. The form lists the values that will be counted.
- **Display:** the units "tablet" and "capsule" are shown in the plural unless the amount is 1 ("1 tablet", "2 tablets"). Other units are shown as typed.
- In the form of a saved supplement (from 22a), the 14 micronutrients are in a collapsible "More nutrients" section, as in the food item form, with the note that the values are for one piece.

**Hand-calculated example** (test data for AC-13.5): one food item with magnesium 30 mg and no vitamin C, plus 2 tablets of Men's Essentials and 2 capsules of Magnesium bisglycinate. Magnesium = 30 + 2 × 42 + 2 × 75 = **264 mg**, complete. Vitamin C = 2 × 120 = **240 mg**, incomplete because of the food item. Iron = 2 × 7.25 = **14.5 mg**, incomplete.

---

## 7. Relationships between data entities

```mermaid
erDiagram
    MEALS ||--|{ MEAL_ITEMS : contains
    SAVED_MEALS ||--|{ SAVED_MEAL_ITEMS : contains
    SAVED_MEALS ||..o{ MEALS : "copied into (no live link)"
    SAVED_SUPPLEMENTS ||..o{ SUPPLEMENT_INTAKES : "copied into (no live link)"

    MEALS {
        text id PK
        integer occurred_at_utc
        integer utc_offset_min
        text local_date
        text meal_type
        text name
    }
    MEAL_ITEMS {
        text id PK
        text meal_id FK
        integer position
        text name
        real quantity
        text quantity_unit
        real kcal
        real protein_g
        real carbs_g
        real fat_g
    }
    SAVED_MEALS {
        text id PK
        text name
    }
    SAVED_MEAL_ITEMS {
        text id PK
        text saved_meal_id FK
        text name
        real quantity
        real kcal
    }
    SUPPLEMENT_INTAKES {
        text id PK
        text local_date
        text name
        real amount
        real magnesium_mg
    }
    SAVED_SUPPLEMENTS {
        text id PK
        text name
        real default_amount
        real magnesium_mg
    }
    GLUCOSE_READINGS {
        text id PK
        text healthkit_uuid UK
        integer occurred_at_utc
        text local_date
        real value_mg_dl
    }
    NUTRITION_TARGETS {
        text measure
        real daily_amount
        text effective_from
    }
```

Key relationship rules:

- **Meal → meal items:** one meal has one or more items. Deleting a meal deletes its items (cascade).
- **A saved meal is copied into a meal; it is not linked.**
  - Logging a saved meal copies its items into a new meal, which keeps no reference to the saved meal.
  - Editing or deleting the saved meal therefore never changes history (FR-29, FR-30).
  - The same applies to saved supplements (FR-43).
- **Targets are not linked to records.** To compare a day with its target, the targets service looks up the target in effect that day (§6.7).
- **Insulin, exercise, water, sleep and weight** are independent tables with no relationships.
  - They are connected only by `local_date` on the timeline.
  - That date-based connection is exactly the "same day" idea at the heart of the product.
- **Glucose readings** are independent and read-only. The unique `healthkit_uuid` makes duplicates impossible at the database level (FR-15).

---

## 8. Main application workflows

### 8.1 Opening a day on the dashboard

```mermaid
sequenceDiagram
    actor U as User
    participant D as Dashboard
    participant TS as Timeline service
    participant R as Repositories
    participant N as Nutrition calc + Targets

    U->>D: Open app / pick a date
    D->>TS: watchDay(local_date)
    TS->>R: watch meals, insulin, exercise, water,<br/>sleep, weight, supplements, glucose for local_date
    R-->>TS: records (and again on every change)
    TS-->>D: sorted timeline items
    D->>N: totals + targets for local_date
    N-->>D: overview figures
    D-->>U: Overview + glucose graph + timeline
```

### 8.2 Logging a meal from a saved meal

```mermaid
sequenceDiagram
    actor U as User
    participant F as Meal form
    participant MR as Meal repository
    participant D as Dashboard

    U->>F: Add → Meal → Use saved meal
    F->>F: Copy saved items into new meal (snapshot)
    U->>F: Adjust servings, confirm time → Save
    F->>F: Validate (validation.dart)
    F->>MR: save meal + items (one transaction)
    alt save succeeds
        MR-->>F: ok
        F-->>D: close form; streams refresh timeline and totals
    else save fails
        MR-->>F: SaveFailed
        F-->>U: "Couldn't save. Please try again." Form keeps data (FR-52)
    end
```

"One transaction" means the meal and all its items are saved together or not at all. This prevents half-saved meals.

### 8.3 Glucose refresh ⚠

See §10.3.

### 8.4 Changing reminder settings

1. The user edits a reminder in Settings → Reminders.
2. If this is the first time any reminder is enabled and `notifications_requested` is 0, the app requests permission and sets the flag (FR-49).
3. The settings row is saved.
4. The reminder service **cancels every notification of that kind and schedules them again** from the new settings.
   - Rebuilding from scratch is simpler and safer than patching individual notifications.
   - The same rebuild runs at every app launch (AC-27.7).
5. **Scheduling details:**
   - Each slot is a daily repeating notification at a fixed time.
   - **Water:** one slot per interval step from `active_from` to `active_to` inclusive. For example, 08:00 – 20:00 every 120 minutes gives 7 slots. The most possible is 48 slots (every 30 minutes from 00:00 to 23:59).
   - **Meal:** one slot per fixed time (≤ 6).
   - **IDs:** water uses notification IDs 1000 – 1099, meal uses 2000 – 2099. The total always stays below iOS's limit of 64 scheduled notifications.
   - **Texts:** "Time to drink some water" and "Time to log your meal", from `strings.dart` (AC-27.6).

### 8.5 Daily check and its reminder (step 22b, SPEC §6.9)

**Plain-language explanation:** a daily check is a shortcut for something taken once a day. Ticking the box writes an ordinary supplement record, so the timeline, summaries and editing need nothing new.

**The check:**
- A saved supplement with `daily_check` = 1 is shown on the dashboard directly below the daily overview, with its name and a tick box and no amount. Only when the selected day is today. With no such entry, nothing is shown.
- **A new day** *(decided in step 22b)*: if the dashboard shows today when the date changes (app back from the background, open past midnight, or a time-zone change), it moves to the new today, so the boxes start empty. Another selected day stays selected. A tick or untick never acts on a day that is no longer today.
- **Ticked** means: `supplement_intakes` has a record with today's `local_date` and the same name, ignoring case. This is worked out each time; no tick is stored and there is still no link between the list and the records.
- **Ticking** saves a supplement record with the time now, copied from the entry as picking does (§6.8): name, usual amount, unit and micronutrients. A failed save shows the usual message and leaves the box empty.
- **Unticking** shows the usual delete confirmation and deletes the latest matching record of today. If another matching record is left, the box stays ticked.
- The switch "Daily check" is in the saved-supplement form. If it is on and the entry has micronutrient values, the usual amount is required (SPEC §10.1), because a tick has no form to ask for it.
- **Starter list:** creatine has `daily_check` = 1, the others 0. A new database inserts it like that. The 11 → 12 upgrade adds the column and sets it to 1 for an entry whose name is still exactly the starter name of creatine; it adds no entry.

**The reminder:**
- It is a third section in Settings → Reminders: a switch and one time. Turning the switch on opens the time picker; cancelling it leaves the reminder off. The time is stored in `app_settings.daily_check_time`, because the `reminder_settings` table only accepts the kinds `water` and `meal`, and migrations only add.
- Permission is asked as in §8.4 step 2.
- A repeating iOS notification can't skip one day. So the reminder service schedules **single** notifications for today and the next 6 days, with IDs 3000 – 3006. Together with water (≤ 48) and meals (≤ 6) that is at most 61, below iOS's limit of 64.
- Today's is scheduled only if its time is still ahead and at least one daily check is open. For the other days all daily checks count as open. With no daily checks, nothing is scheduled.
- **Texts** (`strings.dart`): one open check: "Did you take your {name} today?" with the name as it is in the list; several: "Did you take your supplements today?".
- The service cancels IDs 3000 – 3006 and schedules them again at app launch, when the app comes back to the foreground, and after every change of the time, the list or today's supplement records.
- Tapping the notification only opens the app. There are no buttons on the notification.

---

## 9. Data storage ✅

### 9.1 Options considered

| Option | How it works | Pros | Cons |
|---|---|---|---|
| **A. Local on-device database** (SQLite) | A database file inside the app on the phone. | Private (data never leaves the phone); works offline; free; handles ~100k glucose readings per year easily; good at date-range queries. | No automatic backup or multi-device sync. |
| **B. Cloud database** (e.g., Firebase or Supabase) | Data stored on a provider's servers. | Built-in backup; future multi-device. | Health data leaves the device; needs a sign-in; free tiers can change, which risks the zero-cost rule (NFR-11); privacy questions; Apple's health-data rules. |
| **C. Simple key-value app state** | Small values saved as settings. | Easiest. | Not suitable for thousands of records, date queries or totals. |

**Decision: Option A** (owner decision, OQ-6). Settings are also stored in the same database (`app_settings`), so there is only one storage mechanism.

### 9.2 Package choice: `drift` (instead of `sqflite`)

| Criterion | `drift` | `sqflite` |
|---|---|---|
| Runs in `flutter test` on Windows | ✅ In-memory database (`NativeDatabase.memory()`) | ❌ Not on desktop without an extra package (`sqflite_common_ffi`) |
| Change notifications for screens (§2.1) | ✅ Built in (`watch` queries) | ❌ Must be written by hand |
| Typed columns, constraints, migrations | ✅ Declared in Dart; mistakes found by `flutter analyze` | Hand-written SQL strings |
| Migration safety | ✅ Tool that saves schema snapshots and generates migration tests | Hand-written |
| Cost | Free, open source | Free, open source |
| Downside | Needs code generation (`build_runner`), one extra command | — |

**Plain-language reason:**
- The owner can't easily test on the phone, so the more that can be tested automatically on Windows, the better.
- drift makes the database testable on Windows, refreshes screens automatically and protects data during structure changes.
- The cost is one extra command that generates code (§17.2).

**Rules for agents:**

1. The database class is `AppDatabase` in `lib/data/database.dart`. The table definitions are in `lib/data/tables/`. The database file is opened with `drift_flutter`'s `driftDatabase(name: 'iht')` in the app's documents folder.
2. Generated files (`*.g.dart`) are **committed**, so a fresh checkout runs the tests without regenerating.
3. **Each step that changes tables:**
   - raises `schemaVersion` by one;
   - adds an upgrade branch that only *adds* (create table, add column);
   - runs the schema snapshot command (§17.2), which stores the snapshot in `app/drift_schemas/` and generates migration tests in `app/test/drift/`.
   - Dropping or renaming a column that holds data is not allowed without a design change.
4. **Never reset the database.** If opening fails, the app shows an error with "Try again" and does nothing else (AC-25.6). There is no "delete and recreate" code path anywhere.
5. Foreign keys are switched on (`PRAGMA foreign_keys = ON`) when the database opens, so the cascade rules of §6.4 work.

**Accepted risk:**
- If the phone is lost or the app is deleted, data may be lost. Normal iPhone backups *may* include app data, but this is not verified and must not be relied on.
- The owner accepted this risk for the MVP (OQ-6).
- Data export (a future extension) is the planned mitigation.

**Storage checks (SPIKE-03):** results in [`docs/spikes/SPIKE-03.md`](docs/spikes/SPIKE-03.md).

1. ✅ Windows tests (step 3): create, read, update and delete, a transaction that rolls back, and a file database that keeps its data when closed and reopened. SQLite needs no setup on Windows.
2. On the iPhone (step 5): ✅ data survives a force-quit and a phone restart (MC-05) and installing a newer build (MC-06). Still open: the weekly re-sign and reinstall (MC-06).
3. ✅ A day with ~300 glucose readings and ~30 records opens in under 2 seconds (MC-13).

---

## 10. HealthKit integration ⚠

> Tested on the owner's iPhone in step 2 ([`docs/spikes/SPIKE-01.md`](docs/spikes/SPIKE-01.md)). Dexcom documents a delay of about 3 hours; about **1 hour** was seen, so the app's note says the data may be delayed by **up to** 3 hours (owner decision).

### 10.1 Data path

```mermaid
flowchart LR
    CGM[Dexcom G6 sensor] --> DX[Dexcom G6 app]
    DX -->|shares, up to ~3 h delay| AH[(Apple Health)]
    AH -->|read-only query,<br/>after user permission| ADP[HealthKit adapter]
    ADP --> SYNC[Glucose sync service]
    SYNC -->|insert-or-ignore<br/>by healthkit_uuid| DB[(Local database)]
    SYNC --> ST[glucose_sync_state]
    DB --> UI[Dashboard graph / Glucose tab]
    ST --> UI
```

### 10.2 Design choices

| Topic | Design | Why |
|---|---|---|
| **Permission** | Request **read** access for `BLOOD_GLUCOSE` only. No write access. Show the connect screen first (FR-11). | Minimum permissions. |
| **Platform bridge** | The free `health` package (version in §11.2), wrapped by `healthkit_adapter.dart`. | "Reuse existing technologies". It gives each sample's source name and ID (the ID is used for de-duplication). |
| **Native configuration** | `ios/Runner/Info.plist`: `NSHealthShareUsageDescription` text. `ios/Runner/Runner.entitlements`: `com.apple.developer.healthkit` = true, linked from the Xcode project (`CODE_SIGN_ENTITLEMENTS`). | Required by Apple. These are plain text files, so they can be edited on Windows. The install tool decides whether the entitlement survives: Impactor keeps it, Sideloadly does not (SPIKE-02). |
| **Initial import** | From *now − 90 days* to now (OQ-7), in 7-day batches. Each batch is saved in its own transaction. | Bounded first load. A failure keeps the finished batches (AC-06.7). |
| **Refresh** | On app open, on return to the foreground and on Refresh, query from (newest stored reading − 48 h) to now. If nothing is stored yet, run the initial import instead. A window longer than 7 days (after a long absence) is read in 7-day batches like the initial import. Insert each reading whose `healthkit_uuid` is new. | Simple to understand and test. The overlap catches readings that arrive late because of Dexcom's delay (AC-07.5). |
| **De-duplication** | UNIQUE `healthkit_uuid` + insert-or-ignore. | Guarantees FR-15, even if the sync code has a bug. |
| **Source filter** | Keep only samples whose source name is `Dexcom G6`, the name recorded in `docs/spikes/SPIKE-01.md` (built in step 15). | Avoids mixing in unrelated entries. |
| **Units** | Ask for mg/dL, store mg/dL, convert for display (§6.5). | Canonical storage. |
| **Background sync** | **Not** in the MVP. Sync only while the app is open. | The data is delayed anyway; background delivery adds complexity. |
| **Deletions in Apple Health** | Not detected in the MVP. A reading deleted in Apple Health stays in the app. | Rare case. Anchored queries could fix it later. |
| **Alternative (later)** | HealthKit "anchored queries", which return only what changed, including deletions. | More efficient but more complex. Only adopt if the sliding window proves too slow. |

### 10.3 Glucose refresh sequence

```mermaid
sequenceDiagram
    participant App as App (foreground)
    participant GS as Glucose sync service
    participant HK as HealthKit adapter
    participant DB as Local database

    App->>GS: refresh()
    GS->>DB: last_attempt_at = now; newest stored reading time
    GS->>HK: readings from (newest − 48h) to now
    alt HealthKit returns readings
        HK-->>GS: samples (uuid, value, time, source)
        GS->>DB: insert-or-ignore by uuid (one transaction)
        GS->>DB: last_success_at = now, newest_reading_at, last_error = null
    else returns nothing
        HK-->>GS: empty
        GS->>DB: last_success_at = now (no new data)
        Note over GS: Cannot tell "no permission" from "no data"<br/>→ neutral message (AC-07.6)
    else error
        HK-->>GS: error
        GS->>DB: last_error = message (existing data untouched)
    end
    GS-->>App: status for display (FR-17)
```

### 10.4 HealthKit behaviour to design around

- **iOS hides whether read permission was denied.** For privacy, an app asking to *read* health data cannot find out if the user said no; queries simply return nothing. The UI must never say "permission denied" (AC-07.6).
- **Health data is not available while the iPhone is locked.** Apple Health's store is encrypted at that point. This is another reason to sync only while the app is in use.
- **The simulator and Windows have no Dexcom data.** Real testing requires the iPhone 16 Pro.
- **No real readings leave the phone.** Spike write-ups record counts, timings and source names, **never glucose values** (CLAUDE.md hard rule).

### 10.5 SPIKE-01 (done in step 2)

A temporary probe screen asked for access, listed the last 24 hours and read 90 days on the iPhone (MC-02 – MC-04). **Result: works, with limitations** ([`SPIKE-01`](docs/spikes/SPIKE-01.md)): readings match Apple Health, at least 90 days are available and read in about 1 second, the source name is `Dexcom G6`, and the observed delay was about 1 hour. No glucose values are recorded anywhere.

---

## 11. External services and dependencies

| Dependency | Role | Status | Notes |
|---|---|---|---|
| Apple HealthKit | Source of glucose history | ✅ Verified (step 2, SPIKE-01) | Read-only; native configuration. |
| Dexcom G6 app | Writes readings to Apple Health | ✅ Existing (user-side) | Dexcom documents a delay of up to ~3 hours (about 1 hour was seen); not integrated directly. |
| iOS local notifications | Reminders | 🟡 Design choice · ✅ Works with the app closed (MC-11) | No server needed. |
| Flutter SDK | App framework | ✅ Decided | Free and open source; runs on Windows. |
| Free Apple ID (a separate one) | Code signing for personal install | ✅ Decided | Never the main Apple ID. |
| GitHub Actions | `tests.yml` runs the tests on every push (Linux); `ios-build.yml` compiles the iOS app, ad-hoc signed only, on request (macOS) | ✅ Decided · ✅ Verified (step 1) | Free minutes on private repos: 2,000 per month, macOS counted ×10. Build for the iPhone only when needed. |
| Sideloading tool on Windows (**Impactor**, §11.1) | Sign with the free Apple ID and install on the iPhone | ✅ Chosen · ✅ Verified (step 2) | Third-party software; 7-day expiry; keeps HealthKit (Sideloadly did not). Archived, so no more fixes. |
| ~~FlutterFlow~~ | ~~Visual app builder~~ | ❌ Ruled out | Its free plan can't download code or deploy (zero-cost rule). |
| Packages from pub.dev | Database, HealthKit, notifications, charts, IDs | ✅ Pinned (§11.2) | Free, open source, widely used. |
| GitHub | Source control, documentation | ✅ Decided | No secrets or real health data committed. |
| Claude Code | AI coding agent (`/implement` pipeline) | ✅ Decided | A development tool only, not part of the app. No real health data is ever pasted into it. |

**No backend server, no cloud database and no analytics** are part of the design.

### 11.1 Build and install pipeline (no Mac, zero cost) ✅ (tested, SPIKE-02)

**Plain-language explanation:**
- An iPhone app must be *compiled* (turned into an app file) on a Mac, and *signed* (stamped with an Apple identity so the iPhone trusts it).
- Without a Mac, we borrow one for free for a few minutes in the cloud to compile.
- Then we sign and install from Windows.

```mermaid
flowchart LR
    PC["Windows PC<br/>write code, run tests,<br/>optional Windows preview"] -->|push| GH[GitHub repo]
    GH -->|every push| T["tests.yml (Linux)<br/>analyze + test"]
    GH -->|"Run workflow (manual)"| CI["ios-build.yml (macOS)<br/>flutter build ios --no-codesign<br/>+ ad-hoc sign with entitlements"]
    CI -->|.ipa download| PC2[Windows PC]
    PC2 -->|"Impactor +<br/>separate free Apple ID"| IP[iPhone 16 Pro<br/>Developer Mode on]
    IP -.->|"every 7 days:<br/>re-sign + reinstall"| PC2
```

**`.github/workflows/tests.yml`** (created in step 1):
- **Trigger:** `push` and `pull_request`.
- **Runner:** `ubuntu-24.04`.
- **Steps:**
  1. `actions/checkout`;
  2. `subosito/flutter-action` with the pinned Flutter version;
  3. in `app/`: `flutter pub get`, `flutter analyze`, `flutter test`.

**`.github/workflows/ios-build.yml`** (created in step 1):
- **Trigger:** `workflow_dispatch` only. It runs when the owner presses **Run workflow**, which saves macOS minutes.
- **Runner:** `macos-26`.
- **Steps:**
  1. checkout;
  2. Flutter (pinned);
  3. in `app/`: `flutter pub get`, then `flutter build ios --release --no-codesign`;
  4. **ad-hoc sign** the app (`codesign --sign -`): first the code under `Runner.app/Frameworks`, then `Runner.app` with `--entitlements ios/Runner/Runner.entitlements`;
  5. print the entitlements found in the built app, and **fail** if `com.apple.developer.healthkit` is not among them;
  6. copy `build/ios/iphoneos/Runner.app` into a `Payload/` folder and zip it as `integrated-health-tracker.ipa`;
  7. `actions/upload-artifact`, name `ios-app`, kept for 7 days;
  8. print the Xcode version used, for the record.
- **Never** add certificates, provisioning profiles, Apple ID details or secrets to either workflow.

**Why the ad-hoc signature:** an app's entitlements are stored inside its code signature. A `--no-codesign` build is expected to have none, so the sideloading tool would not know the app needs HealthKit. An ad-hoc signature needs no certificate, Apple ID or secret and costs nothing; the sideloading tool replaces it with the real one. Installed with Impactor, the app keeps HealthKit (MC-02, SPIKE-02).

| Step | Where | Notes |
|---|---|---|
| Write code and test logic | Windows | Everything except HealthKit, notifications and real-device behaviour is tested here (`flutter test`). Optional preview: `flutter run -d windows`, which needs Visual Studio Community (free) and Windows Developer Mode (SPIKE-03). |
| Compile | GitHub Actions macOS runner | Only when an iPhone build is needed. |
| Package | GitHub Actions | `Runner.app` → `Payload/` → `.ipa`. |
| Sign + install | Windows, Impactor | The owner types the separate Apple ID's password into Impactor. It is never stored in the repo or typed by an AI tool. |
| Keep working | Weekly | Re-sign and reinstall before the 7-day expiry. Data must survive this (NFR-04, MC-06). |

**SPIKE-02** (steps 1 and 2): **works, with limitations** ([`SPIKE-02`](docs/spikes/SPIKE-02.md)). The `.ipa` from this pipeline keeps HealthKit only when installed with **Impactor**; Sideloadly removes it.

**If the HealthKit permission ever disappears again** (for example after a tool or iOS update):
1. First check the Actions run that built the installed `.ipa`: the entitlement check must be green. If it isn't, fix the build; this says nothing about HealthKit yet.
2. Impactor's repository was archived on 2026-12-04, so it gets no more fixes (TR-2). A replacement tool must keep HealthKit. AltStore/AltServer is unlikely to: its AltSign signing code, as read on 2026-12-13, does not list HealthKit.
3. If no free tool keeps HealthKit, glucose can no longer be refreshed under the zero-cost rule. Readings already imported stay in the app's database.

### 11.2 Pinned versions ✅

**Plain-language explanation:**
- "Latest version" changes from week to week. An agent installing "the latest" next month could get something that behaves differently.
- So every tool and package has an **exact version**.
- In `pubspec.yaml` each package is written with a caret (for example `drift: ^2.35.4`, meaning "2.35.4 or a compatible fix").
- The file `pubspec.lock`, which is **committed**, records the exact version actually used, so every machine gets the same thing.
- **Changing a pinned version is a design change:** agents must not do it on their own, and the verifier reports it.

**Tools**

| Tool | Version | Notes |
|---|---|---|
| Flutter SDK | **3.47.9** (stable, includes Dart 3.13.7) | The latest patch of a mature release line. Install from the Flutter SDK archive (`docs/GETTING_STARTED.md`). |
| iOS deployment target | **16.0** | Set in `ios/Podfile` and the Xcode project. The iPhone 16 Pro runs a newer iOS. |
| Bundle identifier | `dev.personal.integratedHealthTracker` | From `flutter create --org dev.personal`. If the signing tool changes it when signing, that is fine. |
| GitHub Actions runners | `ubuntu-24.04` (tests), `macos-26` (iOS build, default Xcode of that image) | Pinned labels instead of `-latest`. |
| GitHub Actions | `actions/checkout@v7.0.1`, `subosito/flutter-action@v2.23.0`, `actions/upload-artifact@v7.0.2` | |
| Git for Windows | Current installer at setup time | Not part of the build. |
| Impactor | **2.7.3** (`claration/impactor`, last release) | The install tool. Not part of the build. Free and open source (MIT). Needs iTunes on Windows. |
| ~~Sideloadly~~ | — | Not used: it removes the HealthKit entitlement (SPIKE-02). |

**Packages** (added in the step that first needs them)

| Package | Version | Purpose | Step |
|---|---|---|---|
| `flutter_lints` (dev) | 6.0.0 | Lint rules for `flutter analyze` | 1 |
| `health` | 14.0.0 | HealthKit bridge ⚠ | 2 |
| `drift` | 2.35.4 | Database | 3 |
| `drift_flutter` | 0.3.1 | Opens the database file on iOS/Windows | 3 |
| `drift_dev` (dev) | 2.35.3 | drift code generation and schema snapshots | 3 |
| `build_runner` (dev) | 2.17.1 | Runs the code generation | 3 |
| `uuid` | 4.7.0 | Record IDs. The same version `health` brings in. | 3 |
| `flutter_timezone` | 5.1.1 | The phone's IANA time-zone name | 3 |
| `intl` | 0.20.3 | Date and number formatting | 4 |
| `fl_chart` | 1.3.2 | Glucose and weight charts | 17 (25 for weight) |
| `flutter_local_notifications` | 23.0.4 | Reminders. Written **without** a caret (`23.0.4`) in `pubspec.yaml`, because a caret would pick up 23.2.0. Do not change it to `^23.0.4`. | 20 |
| `timezone` | 0.11.2 | Daily notifications at local times | 20 |

No other packages may be added without changing this table.

*Known gap, left open on purpose (owner decision):* a reminder that comes due while the app is open on screen is not shown, because `ios/Runner/AppDelegate.swift` does not set the notification-centre delegate (one line, from the plug-in's setup notes). Reminders with the app closed work (MC-11). Add the line only if the owner asks for it.

---

## 12. Privacy and security design considerations

| Concern | Design response |
|---|---|
| Health data leaving the phone | No network calls carry health data. Local storage only. No analytics, crash-reporting or ad packages (§11.2 is the complete list). |
| Excess permissions | HealthKit: read blood glucose only. Notifications: requested only when the first reminder is enabled. |
| Data at rest | Rely on iOS Data Protection: files are encrypted while the device is locked. The database lives in the app's documents folder. |
| Lock-screen exposure | Generic reminder text only; the daily-check reminder may name the supplement (owner decision, FR-50, AC-27.6, AC-27.10). |
| Imported vs manual confusion | A `source` column on every record; a distinct label and style; imported readings are read-only. |
| Medical-safety boundary | No dose fields are pre-filled or calculated. No predictive or interpretive logic exists anywhere. A disclaimer is shown (FR-56). An automated forbidden-terms test (§17.5) and the verifier's review checks (§17.6) enforce it. |
| Development leaks | Synthetic data only, in tests and fixtures. `.gitignore` excludes `*.p12`, `*.cer`, `*.mobileprovision`, `*.ipa`, `.env*`. Spike write-ups contain no glucose values. |
| Apple policy | Check current HealthKit guidelines before any cloud storage or distribution decision (not planned). |

---

## 13. Error handling and data synchronisation

| Area | Approach |
|---|---|
| **Saving records** | Validate in the form first (`validation.dart`, messages next to the fields). Write in a single transaction. Close the form only on success. On `SaveFailed`, keep the form open with the data and show "Couldn't save. Please try again." (FR-52, AC-25.5). |
| **Opening the database** | If it can't be opened, show "Couldn't open your data." with **Try again**. **Never** reset, delete or recreate the database (AC-25.6). |
| **Glucose sync** ⚠ | "Best effort": a failure never deletes or changes existing readings. The status shows the last success and the last error. Unique identifiers make retries safe: running it twice has the same result as once. |
| **Late-arriving glucose** | Expected because of the delay of up to 3 hours. The 48-hour overlap window picks it up. |
| **Time zones / DST** | Store UTC + offset + time zone + `local_date` (§6.6). Day views query by `local_date`. |
| **Device clock changes** | Records keep the time the user entered. The future-time check uses the current device time. |
| **Reminders** | Rebuild the schedule after every settings change and at app launch. |
| **Totals consistency** | Totals are **calculated when needed** from stored records, never stored. This guarantees they always match (NFR-05). |
| **Data migrations** | Versioned, add-only migrations with generated migration tests (§9.2). |

---

## 14. Technical risks and trade-offs

| ID | Risk | Impact | Likelihood | Mitigation |
|---|---|---|---|---|
| TR-1 | HealthKit glucose import stops working | High (EPIC-02 lost) | Low | Works on the owner's iPhone (SPIKE-01). HealthKit is isolated in one adapter. |
| TR-2 | The sideloading tool drops the HealthKit entitlement | High (EPIC-02 lost) | Low with Impactor (Sideloadly drops it) | Install with Impactor (§11.1). It is archived: if it stops working, another tool that keeps HealthKit is needed. |
| TR-3 | The no-Mac pipeline doesn't work, or free macOS minutes run out | High | Low | Proven in step 1 (a build takes about 4 – 5 minutes, SPIKE-02); iOS builds only on request; tests run on cheap Linux minutes. |
| TR-4 | Data loss (phone lost, app deleted, failed migration) | High | Low–Medium | Transactions, add-only migrations with generated tests, no reset path; data export after the MVP. |
| TR-5 | Timeline cluttered by ~288 glucose readings per day | Medium | High if naive | Graph above the timeline, tap for a reading (OQ-12). |
| TR-6 | Time-zone / DST bugs | Medium | Medium | §6.6 rules; tests on a DST day (AC-01.10) and a time-zone change (AC-01.9). |
| TR-7 | Scope creep (food database, AI, auto-imports) | Medium | Medium | Non-goals list; MoSCoW; pinned package list; owner sign-off for changes. |
| TR-8 | Owner must read and maintain real code (no visual builder) | Medium | High | Claude Code writes code in small, explained, verified steps; layered structure keeps each file simple. |
| TR-9 | Chart performance with month views (~8,600 points) | Low–Medium | Medium | For drawing only, week/month graphs plot one averaged point per hour. The underlying data is unchanged. |
| TR-10 | Dexcom device/app changes (e.g., a newer sensor) | Low | Medium | Generic HealthKit blood glucose; only the optional source filter is Dexcom-specific. |
| TR-11 | Learning curve for the owner | Medium | High | Small steps; plain-language explanations; manual checks written as a checklist. |
| TR-12 | 7-day expiry is forgotten and the app stops opening | Low (data should be kept) | High | Weekly calendar reminder; data survival checked (MC-06). |
| TR-13 | A third-party sideloading tool misuses the Apple ID | Medium | Low | Separate Apple ID only for signing. |
| TR-14 | A free tier changes terms (GitHub minutes, a tool becomes paid) | Medium | Low–Medium | Keep the pipeline simple and swappable; recheck terms before relying on them. |
| TR-15 | A pinned package or the Flutter version misbehaves (for example with the `macos-26` Xcode) | Medium | Low–Medium | Steps 1–3 exercise the toolchain first. A needed version change is made as a recorded design change, not silently. |
| TR-16 | SQLite isn't found when running drift tests on Windows | Low | Low | Works without setup; the first run needs an internet connection (`docs/spikes/SPIKE-03.md`). |

**Key trade-offs:**

- **Local-only vs cloud:** privacy, simplicity and cost were chosen over backup and multi-device.
- **drift vs sqflite:** testability on Windows and automatic screen updates were chosen over avoiding code generation.
- **Separate tables vs one events table:** correctness and clarity were chosen over a faster start.
- **Sliding-window sync vs anchored queries:** simplicity was chosen over efficiency and deletion detection.
- **Totals calculated on demand vs stored:** guaranteed correctness was chosen over a tiny performance gain.
- **Snapshot copy of saved meals:** accurate history was chosen over "edit once, update everywhere".
- **Glucose day by the device time zone at import:** simplicity was accepted. Readings taken while travelling may be assigned using a different time zone from manual records.

---

## 15. Future architectural considerations

These are **not** part of the MVP. They are listed so that today's design doesn't block them:

- **Data export** (e.g., CSV): the first recommended post-MVP item (mitigates TR-4). It fits on top of the repositories.
- **Backup / multi-device sync:** would add a cloud layer behind the repositories. It requires a privacy review and a check of Apple's rules.
- **Automatic imports** of workouts, sleep or weight from Apple Health: would reuse the HealthKit adapter and sync pattern with `source = apple_health`.
- **Food database integration:** would plug into the food item form as a lookup.
- **Anchored HealthKit queries / background delivery:** an upgrade to the glucose sync service only.
- **Home-screen widgets** (e.g., water progress).
- **Flexible nutrient table:** if the micronutrient list grows a lot.

---

## 16. Project structure (files and modules)

These are the files and folders the implementation pipeline works in. The Flutter app lives in `app/`, so the documents stay at the repository root. Each file is created in the step shown in brackets.

```
app/                                   Flutter project [1]
  pubspec.yaml / pubspec.lock          dependencies, exact versions (§11.2) [1]
  analysis_options.yaml                includes package:flutter_lints/flutter.yaml [1]
  build.yaml                           drift settings: schema dir drift_schemas/, tests test/drift/ [3]
  drift_schemas/app_database/          generated schema snapshots, one per version [3]
  lib/
    main.dart                          opens the database, builds AppServices, shows the app [1]
    app.dart                           MaterialApp and theme; shows screens/app_shell.dart [1]
    app_colors.dart                    appSeedColor, the one seed colour of the theme and the icon [21a]
    strings.dart                       ALL user-visible text, in English [1]
    services_scope.dart                AppServices + ServicesScope (§2.1) [4]
    models/                            plain Dart types not stored directly:
      timeline_item.dart [4]  nutrient_totals.dart [10]  summary.dart [18]  sync_status.dart [15]
    services/
      clock.dart  record_time.dart [3]  validation.dart [5]
      timeline_service.dart [4]  nutrition_calculator.dart [10]  targets_service.dart [12]
      units_formatter.dart [14]  glucose_sync_service.dart [15]  glucose_chart_data.dart [17]
      summary_service.dart [18]  reminder_service.dart [20]
    data/
      database.dart / database.g.dart  AppDatabase, schemaVersion, migrations [3]
      database.steps.dart              generated by the snapshot command: one step per schema version [7]
      tables/                          common.dart, water.dart, settings.dart [3]; insulin.dart,
                                       exercise.dart [7]; sleep.dart, weight.dart [8];
                                       supplements.dart [9]; meals.dart [10]; saved_meals.dart [11];
                                       targets.dart [12]; glucose.dart [15]; reminders.dart [20];
                                       saved_supplements.dart [22]
      starter_supplements.dart         the starter list of §6.8, inserted once [22]
      repositories/                    water_ [3] settings_ [3] insulin_ exercise_ [7] sleep_ weight_ [8]
                                       supplement_ [9] meal_ [10] saved_meal_ [11] target_ [12]
                                       glucose_ [15] reminder_settings_ [20] saved_supplement_ [22]
                                       (each <name>_repository.dart); repository_support.dart,
                                       shared helpers such as SaveFailed [3]
    platform/
      healthkit_adapter.dart [2]  notifications_adapter.dart [20]
    screens/
      app_shell.dart [1]  database_gate.dart [4]
      dashboard/        dashboard_screen.dart, date_header.dart, timeline_list.dart,
                        timeline_item_tile.dart [4]; overview_panel.dart,
                        nutrition_review_screen.dart [13]; daily_checks.dart [22b];
                        (models/daily_check.dart [22b]: the shared "ticked today" rule)
                        timeline_filter.dart [24]
      entry_forms/      add_entry_chooser.dart, water_form.dart, form_save.dart [5];
                        insulin_form.dart, exercise_form.dart, entry_form_fields.dart
                        (shared form fields) [7]; sleep_form.dart,
                        weight_form.dart [8]; supplement_form.dart [9]; meal_form.dart,
                        food_item_form.dart [10]
      entry_detail/     entry_detail_screen.dart [6]
      glucose/          healthkit_probe_screen.dart [2, removed in 16]; connect_screen.dart [16];
                        glucose_screen.dart, glucose_day_chart.dart [17]; glucose_range_chart.dart [23]
      summaries/        summaries_screen.dart [18]; period_header.dart [23, shared with glucose/]
      settings/         settings_screen.dart [1]; weight_history_screen.dart [8];
                        saved_meals_screen.dart [11]; targets_screen.dart [12];
                        units_screen.dart [14]; health_settings_screen.dart [16];
                        reminders_screen.dart [20]; about_screen.dart [21];
                        saved_supplements_screen.dart [22]; weight_chart_screen.dart [25]
      onboarding/       welcome_screen.dart [21]
  test/                                mirrors lib/ (see §17.3 for which test covers which AC)
    test_support/                      fakes, in-memory database, fixed clock, §17.4 fixtures [3+]
    safety/forbidden_terms_test.dart   §17.5 [1]
    app_icon_test.dart                 icon files and colours (§4.1) [21a]
    drift/app_database/                generated migration tests [7+]
  ios/Runner/Info.plist                Health usage description [2]
  ios/Runner/Runner.entitlements       HealthKit capability [2]
  tool/make_app_icon_test.dart         draws the app icon PNGs, run by hand (§4.1) [21a]
  ios/Runner/Assets.xcassets/AppIcon.appiconset/   icon PNGs [1, redrawn in 21a]
  windows/                             Windows preview (from flutter create) [1]
.github/workflows/tests.yml            analyze + test on every push [1]
.github/workflows/ios-build.yml        ad-hoc-signed .ipa on request [1]
docs/spikes/                           SPIKE-01.md, SPIKE-02.md, SPIKE-03.md [2, 3, 5]
docs/MANUAL_CHECKS.md                  the owner's iPhone checklist (§17.6)
```

---

## 17. Test strategy

### 17.1 Levels

| Level | What | Where it runs |
|---|---|---|
| **Unit tests** | Services and pure functions: timeline sorting, record time, totals and flags, targets on a date, summaries, units, validation, glucose sync (with a fake adapter), reminder slots (with a fake adapter), chart gap splitting. | Windows and GitHub (`flutter test`) |
| **Repository tests** | Save / update / delete / watch by date against an in-memory drift database; constraints; cascade; close-and-reopen of a temporary file database. | Windows and GitHub |
| **Migration tests** | Generated by drift from the schema snapshots: every older version upgrades to the newest without losing data. | Windows and GitHub |
| **Widget tests** | Screens and forms with fake services: required fields, validation messages, Save only on success, navigation, what is shown or hidden. | Windows and GitHub |
| **Safety test** | The forbidden-terms check over `strings.dart` (§17.5). | Windows and GitHub |
| **Review checks** | Read by the verifier on every diff (§17.6, R-01 – R-08). | Verifier agent |
| **Manual device checks** | HealthKit, notifications, persistence, performance and accessibility on the iPhone (§17.6, MC-01 – MC-18). | iPhone 16 Pro, by the owner |

All tests use **synthetic data only**, with fixed clocks and fixed time zones. No test depends on today's date.

### 17.2 Commands and naming rules

**Authoritative commands.** They are run from `app/`, and agents use exactly these:

| Purpose | Command |
|---|---|
| Install dependencies | `flutter pub get` |
| Generate drift code (after any change in `lib/data/tables/` or `database.dart`) | `dart run build_runner build --delete-conflicting-outputs` |
| Save a schema snapshot and migration tests (after raising `schemaVersion`) | `dart run drift_dev make-migrations` |
| Static checks | `flutter analyze` (must report no issues) |
| All automated tests | `flutter test` |
| One test file | `flutter test test/<path>_test.dart` |
| Redraw the app icon (after changing `appSeedColor` or the drawing) | `flutter test tool/make_app_icon_test.dart` |
| Optional Windows preview (owner, needs Visual Studio) | `flutter run -d windows` |
| iOS build | Not possible on Windows. On GitHub: Actions → **iOS build** → **Run workflow**. |

The snapshot command works as written; the snapshots are in `drift_schemas/app_database/`.

**Rules for the implementer and the verifier:**

1. Both MUST run `flutter analyze` and `flutter test` before reporting. A step with nothing testable says so explicitly.
2. **Test names start with the criterion ID** they check, for example `test('AC-10.5 meal total is the sum of its items', …)`. One test may carry several IDs, for example `'AC-12.3 AC-12.4 …'`. This lets anyone find the test for a criterion with a text search.
3. Every **automated** criterion in a step's scope (§17.3: Unit, Repo, Widget, Safety) must have at least one passing test carrying its ID. The verifier checks this by searching `app/test/`.
4. **Device** criteria are not tested by agents. The step's handoff lists the MC checks the owner must do.

### 17.3 Acceptance criteria → tests

**Kinds:** **U** unit · **R** repository · **W** widget · **S** safety test · **V** verifier review (§17.6) · **M** manual on the iPhone (§17.6). Paths are under `app/test/`.

| AC | Kind | Where it is checked | Step |
|---|---|---|---|
| AC-01.1 | W | `screens/dashboard/dashboard_screen_test.dart` | 4 |
| AC-01.2 | U | `services/timeline_service_test.dart` | 4 |
| AC-01.3 | U | `services/timeline_service_test.dart` | 4 |
| AC-01.4 | W | `screens/dashboard/timeline_item_tile_test.dart` (one test per type, added with the type) | 4, 7, 8, 9, 10 |
| AC-01.5 | W | `screens/dashboard/dashboard_screen_test.dart` | 4 |
| AC-01.6 | W | `screens/dashboard/dashboard_screen_test.dart` | 5 |
| AC-01.7 | W | `screens/dashboard/dashboard_screen_test.dart` | 6 |
| AC-01.8 ⚠ | W | `screens/dashboard/dashboard_screen_test.dart` (fake glucose repository) | 17 |
| AC-01.9 | U + M | `services/record_time_test.dart`, `services/timeline_service_test.dart`; MC-07 | 4, 5 |
| AC-01.10 | U | `services/timeline_service_test.dart` (records around the EU DST change of 2026-03-29) | 4 |
| AC-02.1 | W | `screens/dashboard/overview_panel_test.dart` | 13 |
| AC-02.2 | W | `screens/dashboard/overview_panel_test.dart` | 13 |
| AC-02.3 | W | `screens/dashboard/overview_panel_test.dart` | 13 |
| AC-02.4 ⚠ | W | `screens/dashboard/overview_panel_test.dart` (fake sync status) | 17 |
| AC-02.5 | W | `screens/dashboard/dashboard_screen_test.dart` | 13 |
| AC-02.6 | S + V | `safety/forbidden_terms_test.dart`; R-02 | 13 |
| AC-03.1 | W | `screens/entry_forms/add_entry_chooser_test.dart` (grows with each type; complete at step 10) | 5, 7–10 |
| AC-03.2 | W | `screens/entry_forms/water_form_test.dart` (and each later form test) | 5 |
| AC-03.3 | W | `screens/entry_forms/water_form_test.dart` | 5 |
| AC-03.4 | W | `screens/dashboard/dashboard_screen_test.dart` | 5 |
| AC-03.5 | W | `screens/entry_forms/water_form_test.dart` | 5 |
| AC-03.6 | U + W | `services/validation_test.dart`, `screens/entry_forms/water_form_test.dart` | 5 |
| AC-04.1 – 04.3 | U + W | `services/timeline_service_test.dart`, `screens/dashboard/timeline_filter_test.dart` | 24 |
| AC-05.1 ⚠ | W | `screens/glucose/connect_screen_test.dart` | 16 |
| AC-05.2 ⚠ | M | MC-02 (probe), MC-08 (real flow) | 2, 16 |
| AC-05.3 ⚠ | W | `screens/glucose/connect_screen_test.dart` | 16 |
| AC-05.4 ⚠ | W | `screens/settings/health_settings_screen_test.dart` | 16 |
| AC-05.5 ⚠ | V | R-03 | 2, 15–17 |
| AC-06.1 ⚠ | U | `services/glucose_sync_service_test.dart` (fake adapter records the requested range) | 15 |
| AC-06.2 ⚠ | R | `data/repositories/glucose_repository_test.dart` | 15 |
| AC-06.3 ⚠ | R + U | `data/repositories/glucose_repository_test.dart`, `services/glucose_sync_service_test.dart` | 15 |
| AC-06.4 ⚠ | R | `data/database_test.dart` (close and reopen) | 15 |
| AC-06.5 ⚠ | W | `screens/entry_detail/entry_detail_screen_test.dart` | 17 |
| AC-06.6 ⚠ | U + W | `services/glucose_sync_service_test.dart`, `screens/glucose/glucose_screen_test.dart` | 15, 17 |
| AC-06.7 ⚠ | U | `services/glucose_sync_service_test.dart` | 15 |
| AC-07.1 ⚠ | W | `screens/glucose/glucose_screen_test.dart` | 17 |
| AC-07.2 ⚠ | W | `screens/glucose/glucose_screen_test.dart` | 17 |
| AC-07.3 ⚠ | W + M | `screens/app_shell_test.dart` (simulated return to foreground); MC-10 | 17 |
| AC-07.4 ⚠ | W | `screens/glucose/glucose_screen_test.dart` | 17 |
| AC-07.5 ⚠ | U | `services/glucose_sync_service_test.dart` | 15 |
| AC-07.6 ⚠ | W + S | `screens/glucose/glucose_screen_test.dart`; `safety/forbidden_terms_test.dart` | 17 |
| AC-08.1 ⚠ | W | `screens/glucose/glucose_day_chart_test.dart` | 17 |
| AC-08.2 ⚠ | W | `screens/glucose/glucose_day_chart_test.dart` | 17 |
| AC-08.3 ⚠ | U | `services/glucose_chart_data_test.dart` | 17 |
| AC-08.4 ⚠ | U + W | `services/units_formatter_test.dart`, `screens/glucose/glucose_day_chart_test.dart` | 14, 17 |
| AC-08.5 ⚠ | S + V | `safety/forbidden_terms_test.dart`; R-02 | 17 |
| AC-09.1 – 09.3 ⚠ | U + W | `services/glucose_chart_data_test.dart` (hourly points), `screens/glucose/glucose_range_chart_test.dart` | 23 |
| AC-10.1 | W + R | `screens/entry_forms/meal_form_test.dart`, `data/repositories/meal_repository_test.dart` | 10 |
| AC-10.2 | W | `screens/entry_forms/meal_form_test.dart` | 10 |
| AC-10.3 | W | `screens/entry_forms/food_item_form_test.dart` | 10 |
| AC-10.4 | W | `screens/entry_forms/food_item_form_test.dart` | 10 |
| AC-10.5 | U | `services/nutrition_calculator_test.dart` | 10 |
| AC-10.6 | U + W | `services/nutrition_calculator_test.dart`, `screens/entry_forms/meal_form_test.dart` | 10 |
| AC-10.7 | W | `screens/dashboard/timeline_item_tile_test.dart` | 10 |
| AC-10.8 | U + W | `services/validation_test.dart`, `screens/entry_forms/food_item_form_test.dart` | 10 |
| AC-10.9 | U + W | `services/validation_test.dart`, meal form, food item form and saved meal tests | 14a |
| AC-10.10 | U + W | `services/validation_test.dart`, `screens/entry_forms/meal_form_test.dart` | 14a |
| AC-10.11 | U | `services/validation_test.dart` | 14a |
| AC-10.12 | W | `screens/entry_forms/meal_form_test.dart` | 14a |
| AC-11.1 | R + W | `data/repositories/saved_meal_repository_test.dart`, `screens/entry_forms/meal_form_test.dart` | 11 |
| AC-11.2 | W | `screens/entry_forms/meal_form_test.dart` | 11 |
| AC-11.3 | U | `services/nutrition_calculator_test.dart` | 11 |
| AC-11.4 | R | `data/repositories/saved_meal_repository_test.dart` | 11 |
| AC-11.5 | R + W | `data/repositories/saved_meal_repository_test.dart`, `screens/settings/saved_meals_screen_test.dart` | 11 |
| AC-12.1 | R + W | `data/repositories/target_repository_test.dart`, `screens/settings/targets_screen_test.dart` | 12 |
| AC-12.2 | W | `screens/settings/targets_screen_test.dart` | 12 |
| AC-12.3 | U | `services/targets_service_test.dart` | 12 |
| AC-12.4 | U | `services/targets_service_test.dart` | 12 |
| AC-12.5 | W + V | `screens/settings/targets_screen_test.dart`; R-01 | 12 |
| AC-12.6 | U + W | `services/validation_test.dart`, `screens/settings/targets_screen_test.dart` | 12 |
| AC-12.7 | U + W | `services/validation_test.dart`, `screens/settings/targets_screen_test.dart` | 14a |
| AC-13.1 | W | `screens/dashboard/nutrition_review_screen_test.dart` | 13 |
| AC-13.2 | U + W | `services/nutrition_calculator_test.dart`, `screens/dashboard/nutrition_review_screen_test.dart` | 13 |
| AC-13.3 | U | `services/nutrition_calculator_test.dart` with the §17.4 test day | 13 |
| AC-13.4 | W | `screens/dashboard/nutrition_review_screen_test.dart` | 13 |
| AC-13.5 | U + W | `services/nutrition_calculator_test.dart` with the §6.8 example, `screens/dashboard/nutrition_review_screen_test.dart` | 22a |
| AC-13.6 | W | `screens/dashboard/nutrition_review_screen_test.dart` | 22a |
| AC-14.1 | R + W | `data/repositories/insulin_repository_test.dart`, `screens/entry_forms/insulin_form_test.dart` | 7 |
| AC-14.2 | U + W | `services/validation_test.dart`, `screens/entry_forms/insulin_form_test.dart` | 7 |
| AC-14.3 | W | `screens/dashboard/timeline_item_tile_test.dart` | 7 |
| AC-14.4 | W + S + V | `screens/entry_forms/insulin_form_test.dart` (a carb-heavy meal exists, and the amount field is still empty); `safety/forbidden_terms_test.dart`; R-01 | 7 |
| AC-15.1 | R + W | `data/repositories/exercise_repository_test.dart`, `screens/entry_forms/exercise_form_test.dart` | 7 |
| AC-15.2 | U + W | `services/validation_test.dart`, `screens/entry_forms/exercise_form_test.dart` | 7 |
| AC-15.3 | W | `screens/dashboard/timeline_item_tile_test.dart` | 7 |
| AC-16.1 | W | `screens/entry_forms/water_form_test.dart` | 5 |
| AC-16.2 | U + W | `services/validation_test.dart`, `screens/entry_forms/water_form_test.dart` | 5 |
| AC-16.3 | R + W | `data/repositories/target_repository_test.dart`, `screens/settings/targets_screen_test.dart` | 12 |
| AC-16.4 | U + W | `services/targets_service_test.dart`, `screens/dashboard/overview_panel_test.dart` | 13 |
| AC-16.5 | W | `screens/dashboard/timeline_item_tile_test.dart` | 4 |
| AC-17.1 | U + R | `services/record_time_test.dart`, `data/repositories/sleep_repository_test.dart` | 8 |
| AC-17.2 | U + W | `services/validation_test.dart`, `screens/entry_forms/sleep_form_test.dart` | 8 |
| AC-17.3 | U | `services/timeline_service_test.dart` | 8 |
| AC-17.4 | R + W | `data/repositories/sleep_repository_test.dart` (overlap query), `screens/entry_forms/sleep_form_test.dart` | 8 |
| AC-17.5 | R | `data/repositories/sleep_repository_test.dart` | 8 |
| AC-18.1 | R + W | `data/repositories/weight_repository_test.dart`, `screens/entry_forms/weight_form_test.dart` (lb input from step 14) | 8, 14 |
| AC-18.2 | U | `services/validation_test.dart` | 8 |
| AC-18.3 | W | `screens/dashboard/timeline_item_tile_test.dart` | 8 |
| AC-18.4 | W | `screens/settings/weight_history_screen_test.dart` | 8 |
| AC-19.1 – 19.2 | W | `screens/settings/weight_chart_screen_test.dart` | 25 |
| AC-20.1 | R + W | `data/repositories/supplement_repository_test.dart`, `screens/entry_forms/supplement_form_test.dart` | 9 |
| AC-20.2 | W | `screens/dashboard/timeline_item_tile_test.dart` | 9 |
| AC-20.3 | S + V | `safety/forbidden_terms_test.dart`; R-01 | 9 |
| AC-21.1 – 21.3 | R + W | `data/repositories/saved_supplement_repository_test.dart`, `screens/settings/saved_supplements_screen_test.dart`, `screens/entry_forms/supplement_form_test.dart` | 22 |
| AC-21.4 – 21.5 | R + W | `data/repositories/saved_supplement_repository_test.dart` (new database, and a file database reopened), `drift/app_database/migration_test.dart` (upgrade 9 → 10), `screens/settings/saved_supplements_screen_test.dart` | 22 |
| AC-21.6 | W | `screens/entry_forms/supplement_form_test.dart`, `screens/dashboard/timeline_item_tile_test.dart` | 22 |
| AC-21.7 | R + W | `data/repositories/saved_supplement_repository_test.dart`, `screens/settings/saved_supplements_screen_test.dart` | 22a |
| AC-21.8 | R + W | `data/repositories/supplement_repository_test.dart`, `screens/entry_detail/entry_detail_screen_test.dart` | 22a |
| AC-21.9 | W | `screens/entry_forms/supplement_form_test.dart` | 22a |
| AC-21.10 | R + W | `data/repositories/saved_supplement_repository_test.dart`, `drift/app_database/migration_test.dart` (upgrade 11 → 12), `screens/settings/saved_supplements_screen_test.dart` | 22b |
| AC-21.11 – 21.13 | W | `screens/dashboard/daily_checks_test.dart` | 22b |
| AC-22.1 | U + W | `services/summary_service_test.dart` (period boundaries), `screens/summaries/summaries_screen_test.dart` | 18 |
| AC-22.2 | W | `screens/summaries/summaries_screen_test.dart` | 18 |
| AC-22.3 | U | `services/summary_service_test.dart` | 18 |
| AC-22.4 | U | `services/summary_service_test.dart` with the §17.4 test week | 18 |
| AC-22.5 | S + V | `safety/forbidden_terms_test.dart`; R-02 | 18 |
| AC-22.6 | W | `screens/summaries/summaries_screen_test.dart` | 18 |
| AC-23.1 – 23.2 ⚠ | U + W | `services/summary_service_test.dart`, `screens/summaries/summaries_screen_test.dart` | 19 |
| AC-23.3 ⚠ | S + V | `safety/forbidden_terms_test.dart`; R-02 | 19 |
| AC-24.1 | W | `screens/summaries/summaries_screen_test.dart` | 26 |
| AC-25.1 | R | `data/database_test.dart` (every table, close and reopen a temporary file database; extended in each table step) | 3, 7–12, 15, 20, 22 |
| AC-25.2 | M | MC-05 | 5 |
| AC-25.3 | M | MC-06 | 5 (and weekly) |
| AC-25.4 | W | `screens/entry_forms/water_form_test.dart` (and each later form test) | 5 |
| AC-25.5 | W | `screens/entry_forms/water_form_test.dart` with a failing fake repository | 5 |
| AC-25.6 | W | `screens/database_gate_test.dart` (failing opener; asserts no delete call) | 4 |
| AC-25.7 | R | `test/drift/` (generated migration tests) | 7 and every later schema step |
| AC-26.1 | W + R | `screens/entry_detail/entry_detail_screen_test.dart`, each repository's update test | 6, 7–10 |
| AC-26.2 | W | `screens/entry_detail/entry_detail_screen_test.dart` | 6 |
| AC-26.3 | W | `screens/dashboard/overview_panel_test.dart`, `screens/summaries/summaries_screen_test.dart` | 13, 18 |
| AC-26.4 ⚠ | W | `screens/entry_detail/entry_detail_screen_test.dart` | 17 |
| AC-27.1 | U + W | `services/reminder_service_test.dart` (slot times), `screens/settings/reminders_screen_test.dart` | 20 |
| AC-27.2 | U | `services/reminder_service_test.dart` | 20 |
| AC-27.3 | U + M | `services/reminder_service_test.dart` (fake adapter counts permission requests); MC-12 | 20 |
| AC-27.4 | W + M | `screens/settings/reminders_screen_test.dart`; MC-12 | 20 |
| AC-27.5 | M | MC-11 | 20 |
| AC-27.6 | U + S | `services/reminder_service_test.dart`; `safety/forbidden_terms_test.dart` | 20 |
| AC-27.7 | U | `services/reminder_service_test.dart` | 20 |
| AC-27.8 | V | R-08 | 20 and all later |
| AC-27.9 | U + W | `services/reminder_service_test.dart`, `screens/settings/reminders_screen_test.dart` | 22b |
| AC-27.10 – 27.11 | U + M | `services/reminder_service_test.dart`; MC-11, repeated for the daily check | 22b |
| AC-28.1 | R + W | `data/repositories/settings_repository_test.dart`, `screens/settings/units_screen_test.dart` | 14 |
| AC-28.2 | U | `services/units_formatter_test.dart` | 14 |
| AC-28.3 | U + W | `services/units_formatter_test.dart`, `screens/entry_forms/weight_form_test.dart` | 14 |
| AC-28.4 | U | `services/units_formatter_test.dart` | 14 |
| AC-29.1 | W | `screens/onboarding/welcome_screen_test.dart` | 21 |
| AC-29.2 | W | `screens/onboarding/welcome_screen_test.dart` | 21 |
| AC-29.3 | W | `screens/settings/about_screen_test.dart` | 21 |
| AC-29.4 | S | `safety/forbidden_terms_test.dart` | 1 (runs in every step) |

**Non-functional requirements and success criteria:**

| Requirement | How it is checked |
|---|---|
| NFR-01 Runs on iPhone 16 Pro | MC-01 |
| NFR-02 Offline | MC-15 |
| NFR-03 Day opens < 2 s | MC-13 |
| NFR-04 No data loss | AC-25.1 – 25.7 |
| NFR-05 Totals exact | AC-13.3, AC-22.4 |
| NFR-06 Time zones / DST | AC-01.9, AC-01.10 |
| NFR-07 Logging < 30 s | MC-14 |
| NFR-08 Accessibility | MC-16 |
| NFR-09 Privacy | R-04 |
| NFR-10 Safety | §17.5 forbidden-terms test, R-01, R-02, R-08 |
| NFR-11 Zero cost | R-06 |
| NFR-12 Small reviewable changes | One `/implement` step per commit (§18) |
| NFR-13 English UI | R-07 |
| NFR-14 App icon | `app_icon_test.dart` (U); the owner looks at the home screen |
| SC-1 … SC-7 (SPEC §18) | MC-17 (final acceptance), backed by the criteria above |

### 17.4 Hand-calculated test data (fixtures)

These synthetic records live in `test/test_support/fixtures.dart`. With simple meals (step 14a), type each item in by hand as its own meal at that time; the daily totals are the same. Unit tests (AC-13.3, AC-22.4) load them and compare with the figures below. The owner can also type them into the app to check by hand. They are invented values, not real health data. Time zone: `Europe/Bratislava`.

**Test day: Tuesday 2026-03-10**

*Meals and items* ("—" = left empty):

| Time | Meal | Item | kcal | Protein g | Carbs g | Fat g | Fibre g | Calcium mg |
|---|---|---|---|---|---|---|---|---|
| 07:30 | Breakfast | Oats, 60 g | 228 | 8.0 | 40.0 | 4.0 | 6.0 | — |
| 07:30 | Breakfast | Milk, 200 ml | 92 | 6.6 | 9.6 | 3.0 | — | 240 |
| 12:45 | Lunch | Chicken, 150 g | 248 | 46.5 | 0.0 | 5.4 | — | — |
| 12:45 | Lunch | Rice, 180 g | 234 | 4.9 | 51.5 | 0.5 | — | — |
| 12:45 | Lunch | Salad, 1 bowl | — | — | 6.0 | — | 3.0 | — |
| 16:00 | Snack | Apple, 1 piece | 95 | 0.5 | 25.0 | 0.3 | 4.4 | — |

*Expected daily totals:*

| Nutrient | Total | Status |
|---|---|---|
| kcal | **897** | incomplete (salad has none) |
| Protein | **66.5 g** | incomplete |
| Carbs | **132.1 g** | complete |
| Fat | **13.2 g** | incomplete |
| Fibre | **13.4 g** | incomplete |
| Calcium | **240 mg** | incomplete |
| Every other micronutrient | not recorded | — |

*Expected meal totals:*
- Breakfast: 320 kcal.
- Lunch: 482 kcal, incomplete.
- Snack: 95 kcal.

*Targets:*

| Measure | Target history | In effect on 03-10 | Expected progress |
|---|---|---|---|
| kcal | 2,000 from 2026-03-01; changed to 1,800 from 2026-03-10 | 1,800 (it was 2,000 on 03-09) | remaining **903** |
| Protein | 120 g from 2026-03-01 | 120 g | remaining **53.5 g** |
| Carbs | 250 g from 2026-03-01 | 250 g | remaining **117.9 g** |
| Fat | none | — | total only |
| Water | 2,000 ml from 2026-03-01 | 2,000 ml | — |

*Water:*
- Entries: 250 ml at 08:00, 500 ml at 11:00, 330 ml at 15:30.
- Total **1,080 / 2,000 ml**.

**Test week: Monday 2026-03-09 – Sunday 2026-03-15** (includes the test day)

| Day | kcal / protein / carbs / fat | Water ml | Exercise | Sleep record (wake day) | Weight | Supplements |
|---|---|---|---|---|---|---|
| Mon 09 | 1,800 / 90.0 / 200.0 / 60.0 (one item) | 1,500 | strength 60 min | 22:45 Sun 08 → 06:15 Mon 09 (7 h 30 min) | 80.0 kg at 07:00 | vitamin D |
| Tue 10 | test day: 897 / 66.5 / 132.1 / 13.2 | 1,080 | — | 23:00 Mon → 07:00 Tue (8 h 0 min) | — | vitamin D, magnesium |
| Wed 11 | — | 2,000 | walking 45 min | — | — | vitamin D |
| Thu 12 | 2,103 / 100.5 / 250.9 / 70.8 (one item) | — | — | 00:15 → 07:00 Thu (6 h 45 min) | 79.6 kg at 07:00 | — |
| Fri 13 | — | 1,750 | — | — | — | — |
| Sat 14 | — | — | cardio 30 min | 23:30 Fri → 08:30 Sat (9 h 0 min) | — | — |
| Sun 15 | — | 900 | — | — | 79.2 kg at 07:00 | — |

Also stored: a sleep record 23:00 Sun 15 → 07:00 Mon 16. It belongs to Mon 16, so it is **not** in this week.

*Expected weekly summary:*

| Figure | Expected value |
|---|---|
| Average kcal | **1,600** (4,800 ÷ 3), avg over 3 of 7 days |
| Average protein | **85.7 g** (257.0 ÷ 3), 3 of 7 days |
| Average carbs | **194.3 g** (583.0 ÷ 3), 3 of 7 days |
| Average fat | **48.0 g** (144.0 ÷ 3), 3 of 7 days |
| Average water | **1,446 ml** (7,230 ÷ 5), avg over 5 of 7 days |
| Exercise | **3 sessions, 135 min** |
| Average sleep | **7 h 49 min** (1,875 min ÷ 4 = 468.75, rounded), 4 of 7 days |
| Weight | first **80.0 kg**, last **79.2 kg** |
| Supplement records | **4** |

### 17.5 Forbidden-terms safety test

`test/safety/forbidden_terms_test.dart` reads `lib/strings.dart` as text and fails if any user-visible string contains one of these words or phrases (case-insensitive, whole words):

> dose, dosage, bolus, recommend, recommended, you should, predict, prediction, forecast, expected glucose, diagnose, diagnosis, hypo, hyper, hypoglycemia, hyperglycemia, in range, out of range, too high, too low, normal range, healthy, unhealthy, risk, warning, alert, score, permission denied

- **Exemption:** string constants whose name starts with `disclaimer` may say "not medical advice". They still must not contain the other terms.
- **Changing this list** is a design change.

**Why this works:** all user-visible text must be in `strings.dart`, which is checked by review R-07. So this test is a cheap, automatic guard for NFR-10 and AC-29.4.

### 17.6 Review checks (verifier) and manual checks (owner)

**Review checks.** The verifier reads them against every diff, in addition to its normal review:

| ID | Check |
|---|---|
| R-01 | No code suggests, calculates, pre-fills or comments on insulin amounts, nutrition targets or supplement amounts. Allowed: copying a saved supplement the user picks into the form, where the starter list's amount of 1 means one piece (§6.8), and logging it by a tick of the daily check (§8.5). |
| R-02 | No predictive, interpretive, classifying or scoring logic about glucose or any health value. |
| R-03 | HealthKit: only the blood-glucose **read** type is requested, and there is no write call anywhere. |
| R-04 | No network calls carry health data; no analytics, ads or crash-reporting packages. |
| R-05 | No real health data, secrets, certificates, provisioning profiles or Apple ID details in the repository. |
| R-06 | Only packages and versions from §11.2; no paid services. |
| R-07 | All user-visible text is in `lib/strings.dart`, in English. |
| R-08 | No glucose-related reminders, alerts or notifications. |

**Manual checks.** The owner does these on the iPhone, using the checklist in [`docs/MANUAL_CHECKS.md`](docs/MANUAL_CHECKS.md):

| ID | Check | Step |
|---|---|---|
| MC-01 | The app installs from the `.ipa` and opens | 1 |
| MC-02 | The Health permission sheet asks only to read Blood Glucose | 2 |
| MC-03 | The last 24 h readings in the probe match the Apple Health app (compare 3) | 2 |
| MC-04 | 90 days: number of readings, seconds taken, source names, newest reading's delay | 2 |
| MC-05 | A water entry survives a force-quit, and a phone restart | 5 |
| MC-06 | Entries survive installing a newer build, and the weekly re-sign | 5, then weekly |
| MC-07 | Change the phone's time zone: an 08:00 entry still shows 08:00 on its day | 5 |
| MC-08 | Connect flow: explanation → Continue → iOS sheet; "Not now" skips | 16 |
| MC-09 | A day's glucose graph matches the Apple Health app for the same day | 17 |
| MC-10 | Leaving and returning to the app triggers a refresh | 17 |
| MC-11 | Water and meal reminders arrive with the app closed, with generic text | 20 |
| MC-12 | Notification permission is asked only at the first reminder; after declining, the explanation shows | 20 |
| MC-13 | A day with a full day of glucose and ~30 records opens in under 2 s | 17 (13 without glucose) |
| MC-14 | Water quick-add, a saved meal and a saved supplement can each be logged in under 30 s | 22 |
| MC-15 | In airplane mode, everything except glucose refresh works | 27 |
| MC-16 | Largest text size (Dynamic Type) is readable, also with Bold Text on, and VoiceOver reads the timeline items. Look especially at the top of the dashboard, the Glucose tab (day graph labels, Week, Month) and the "This month" button: step 24 left these open | 27 |
| MC-17 | Final acceptance: SPEC §18 success criteria SC-1 – SC-7 | 27 |
| MC-18 | 14 consecutive days of real use (INITIATIVE success criterion 9) | after 27 |

---

## 18. Implementation order

**Plain-language explanation:**
- Each step is **one run of the pipeline**: `/implement DESIGN.md <step>`.
- A run implements only its step. It treats earlier steps as present and leaves later steps alone.
- Steps are small on purpose (the teacher's note: one step = one run, not a whole milestone).
- **Owner** steps are done by a person, not an agent.
- "Agent → Owner" means the agent builds it and the owner then checks it on the iPhone.

**Progress (2026-12-22):** steps 0 – 24, including 14a, 21a, 22a and 22b, are done and committed. Their manual checks passed except MC-06's weekly re-sign; MC-14 (step 22) and MC-11 for the daily check (22b) are still open, and the owner has not yet seen the new icon (21a) on the home screen, nor the week and month graphs (23), where speed and tapping the right day in Month are worth a look, nor the timeline filter (24). Steps 25 – 27 are not started. There are 32 steps: 0 – 27 plus 14a, 21a, 22a and 22b.

**Every agent step is done when:**
1. `flutter analyze` reports no issues and `flutter test` passes, locally and on GitHub (`tests.yml`).
2. Every automated criterion listed for the step has a passing test carrying its ID (§17.2).
3. No pinned version changed and no unlisted package was added (§11.2).
4. If tables changed: the schema version was raised, the generated code was committed, and the migration tests pass.
5. The verifier's review checks R-01 – R-08 pass.
6. The handoff lists the manual checks (MC) the owner must do, if any.

| Step | Who | Content | Criteria and checks |
|---|---|---|---|
| 0 | **Owner** | Install Git for Windows and **Flutter 3.47.9** (`docs/GETTING_STARTED.md`); `flutter --version` shows 3.47.9. Optional: Visual Studio Community with "Desktop development with C++" for the Windows preview. Create a separate free Apple ID before the first install (step 1). | — |
| 1 | Agent → Owner | Run `flutter create --org dev.personal --project-name integrated_health_tracker --platforms ios,windows app`. Add `analysis_options.yaml`, `strings.dart`, `app.dart` with a 3-tab shell (Today, Summaries, Settings) and placeholder screens, iOS deployment target 16.0, `.gitignore` additions (§12), both workflows (§11.1), `app_shell_test.dart` and the forbidden-terms test. **Then the owner** runs the iOS build, sideloads it and records the result in `docs/spikes/SPIKE-02.md`. | AC-29.4 · MC-01 |
| 2 | Agent → Owner | Add `health`, the HealthKit entitlement and usage text (§10.2), `healthkit_adapter.dart` (returns "not available" off iOS), and a temporary **HealthKit probe** screen under Settings ("Request access", "Last 24 h", "Read 90 days": count and seconds only). Add a unit test of the off-iOS behaviour. **Then the owner** does MC-02 – MC-04 and writes `docs/spikes/SPIKE-01.md` (no glucose values). **Result: passed** (SPIKE-01). | AC-05.2 (probe), AC-05.5 · MC-02 – MC-04 |
| 3 | Agent | drift setup (§9.2), `build.yaml`, `AppDatabase` schema version 1 with `water_intakes` and `app_settings`, the common columns (§6.2), water and settings repositories, `clock.dart`, `record_time.dart` (§6.6), test support (in-memory database, fixed clock). Write `docs/spikes/SPIKE-03.md` (Windows part). | AC-25.1 (these tables) · T-S3.1 |
| 4 | Agent | `TimelineItem`, timeline service (`watchDay`, sort rules), `ServicesScope`, `database_gate.dart` (open error + Try again), dashboard: date header with previous/next, date picker, Today; timeline list; water item tile; "Nothing logged" message. | AC-01.1 – 01.3, 01.4 (water), 01.5, 01.9, 01.10, 16.5, 25.6 |
| 5 | Agent → Owner | `validation.dart` (all SPEC §10.1 rules and messages), the "Add" button and chooser (water for now), water form (quick-add 250/500 ml, custom amount, time defaults, past-day confirm, future check), the save-only-on-success pattern (`form_save.dart`), and the "Add" button in the empty state. **Then the owner** sideloads and does MC-05 – MC-07, completing `docs/spikes/SPIKE-03.md`. | AC-01.6, 03.1 (water), 03.2 – 03.6, 16.1, 16.2, 25.4, 25.5; AC-25.2, 25.3 by the owner · MC-05 – MC-07 |
| 6 | Agent | Entry detail screen; Edit (the form in edit mode); Delete with a confirmation dialog, for water. Add the optional Notes field to the water form and show it on the detail screen (SPEC §9.1; owner decision). | AC-01.7, 26.1, 26.2 (water) |
| 7 | Agent | Insulin and exercise: tables (schema v2 + migration + snapshot), repositories, forms, chooser entries, item tiles, detail/edit/delete. | AC-14.1 – 14.4, 15.1 – 15.3, 01.4, 03.1, 25.1, 25.7, 26.1 (these types) |
| 8 | Agent | Sleep and weight (v3): forms with the sleep rules (§6.4, AC-17), the weight history list under Settings. Weight in kg only until step 14. | AC-17.1 – 17.5, 18.1 (kg), 18.2 – 18.4, plus 01.4 / 03.1 / 25.x / 26.1 for these types |
| 9 | Agent | Supplements (v4): form, tile, detail. | AC-20.1 – 20.3, plus 01.4 / 03.1 / 25.x / 26.1 |
| 10 | Agent | Meals and food items (v5), nutrition calculator (meal totals, incomplete / not recorded), meal form, food item form with all 14 micronutrients under "More nutrients", meal tile. The chooser is now complete. | AC-10.1 – 10.8; AC-14.4 with a carb-heavy meal (owner decision); AC-01.4, 03.1 and 26.1 complete |
| 11 | Agent | Saved meals (v6): "Save as saved meal", "Use saved meal" with servings, Settings → Saved meals (rename, edit, delete). | AC-11.1 – 11.5 |
| 12 | Agent | Targets (v7): targets service (§6.7), Settings → Targets (nutrition + water). | AC-12.1 – 12.6, 16.3 |
| 13 | Agent | Dashboard overview panel (nutrition and water against targets), nutrition review screen (from tapping the overview). | AC-02.1 – 02.3, 02.5, 02.6, 13.1 – 13.4, 16.4, 26.3 (overview) · MC-13 (without glucose, optional) |
| 14 | Agent | Units formatter (§6.5), Settings → Units; applied to weight and water display and input. Glucose conversion is included and tested even before glucose screens exist. | AC-28.1 – 28.4, 18.1 (lb), 08.4 (unit part) |
| 14a | Agent | *Owner changes:* simple meals (SPEC §6.3: name and nutrition directly on the meal and saved-meal forms, stored as one food item; meals with several items keep the list) and the calorie check (§6.7) on meals, food items, saved meals and targets. No database change. Not the common-foods list (SPEC §4.3). | AC-10.1, 10.2 (changed), 10.9 – 10.12, 12.7 |
| 15 | Agent ⚠ | Glucose tables (v8), glucose repository, real HealthKit adapter, glucose sync service (initial import in 7-day batches, refresh window, sync state, source filter from SPIKE-01). No screens yet; tests use a fake adapter. | AC-06.1 – 06.4, 06.6 (logic), 06.7, 07.5 |
| 16 | Agent → Owner ⚠ | Connect screen (explanation, Continue / Not now), Settings → Apple Health, initial import after Continue; remove the step-2 probe screen. **Then the owner** does MC-08. | AC-05.1, 05.3, 05.4, 05.5 · MC-08 |
| 17 | Agent → Owner ⚠ | `fl_chart`; glucose day chart above the timeline; the Glucose tab (day chart, sync status, delay note, Refresh, neutral message); refresh on open and foreground; read-only reading detail; glucose line in the overview. **Then the owner** does MC-09, MC-10, MC-13. | AC-01.8, 02.4, 06.5, 06.6 (message), 07.1 – 07.4, 07.6, 08.1 – 08.5, 26.4 · MC-09, MC-10, MC-13 |
| 18 | Agent | Summary service (§6.7) and the Summaries tab with week/month and period navigation. | AC-22.1 – 22.6, 26.3 (summaries) |
| 19 | Agent ⚠ | Glucose statistics in summaries. | AC-23.1 – 23.3 |
| 20 | Agent → Owner | Reminders (v9): notifications adapter, reminder service (§8.4), Settings → Reminders, rescheduling at launch. **Then the owner** does MC-11, MC-12. | AC-27.1 – 27.8 · MC-11, MC-12 |
| 21 | Agent | Welcome screen (disclaimer until "I understand", then the optional Apple Health offer ⚠), Settings → About. | AC-29.1 – 29.3 |
| 21a | Agent → Owner | *Owner change:* the app icon (§4.1, SPEC §6.8): `app_colors.dart` (and `app.dart` using it), `tool/make_app_icon_test.dart`, the redrawn icon PNGs, `app_icon_test.dart`. No database change. **Then the owner** sees the new icon on the home screen at the next install. | NFR-14 |
| 22 | Agent | *Should:* saved supplements (v10) with the starter list (§6.8), list screen (add, edit, delete) and picker in the supplement form, plural of "tablet" and "capsule". | AC-21.1 – 21.6 · MC-14 |
| 22a | Agent | *Owner change:* supplement micronutrients (v11, §6.8): values per piece in the saved-supplement form, copied into the record, shown in its detail view and added to the daily totals (§6.7). Also two small leftovers of step 22: tests for a failed save and a failed delete on the saved-supplements screen, and the comment in `starter_supplements.dart` that says the insert runs twice (it runs once per database). | AC-13.5, 13.6, 21.7 – 21.9, plus 25.4 / 25.5 for the saved-supplements screen |
| 22b | Agent → Owner | *Owner change:* daily check (v12, §8.5): the switch in the saved-supplement form (on for creatine), tick boxes on today's dashboard, and the daily-check reminder in Settings → Reminders. Also two small leftovers of step 22a: a test in `supplement_repository_test.dart` that all 14 micronutrients of a logged supplement are stored and read back in their own columns; and "This field is required." on the amount (supplement form) or unit (saved-supplement form) disappears as soon as the micronutrients that made it required are gone. **Then the owner** repeats MC-11 for this reminder. | AC-21.10 – 21.13, 27.9 – 27.11, plus 21.8 and 21.9 for the leftovers · MC-11 (again) |
| 23 | Agent ⚠ | *Should:* week/month glucose graphs (hourly points for drawing), open a day. | AC-09.1 – 09.3 |
| 24 | Agent | *Could:* timeline type filter with the "Filter on" indicator. Also two small leftovers of step 23: the day and value labels of the week/month glucose graph (`glucose_range_chart.dart`) must not run into each other at the largest iOS text sizes (about 3.1×), with a test; and a test in `summaries_screen_test.dart` that the month navigation row does not overflow with large text. | AC-04.1 – 04.3, plus 09.1 and 22.1 for the leftovers |
| 25 | Agent | *Could:* weight chart (30 days / 90 days / 1 year / all). | AC-19.1 – 19.2 |
| 26 | Agent | *Could:* open a day from a summary. | AC-24.1 |
| 27 | **Owner** | Final acceptance on the iPhone: MC-15 – MC-17, a re-check of MC-05/06, and the INITIATIVE metric. | MC-15 – MC-18 |

After each step, the owner checks the result against the step's criteria and manual checks (step 5 of the course workflow), commits and pushes before starting the next step.

---

## Appendix — Requirement coverage check

| SPEC area | Covered by design sections |
|---|---|
| FR-01 – FR-10 Timeline and dashboard | §3 Timeline service, §4 Dashboard, §6.6 time rules, §8.1 |
| FR-11 – FR-23 Glucose ⚠ | §10, §6.4 `glucose_readings`, `glucose_sync_state`, §6.7 graph gaps |
| FR-24 – FR-33 Nutrition | §3 Nutrition calculator, Targets service; §6.4 meal tables; §6.7; §8.2 |
| FR-34 – FR-43 Lifestyle logging | §4 forms; §6.4 tables; §6.8, §8.5 |
| FR-44 – FR-47 Summaries | §3 Summary service; §6.7; §4 Summaries tab |
| FR-48 – FR-50 Reminders | §3 Reminder service; §8.4, §8.5 |
| FR-51 – FR-54 Persistence, edit, delete | §9, §13, §2.1 |
| FR-55 Units | §6.5 |
| FR-56 Disclaimer | §4 Welcome and About; §17.5 |
| Files and modules, tests, implementation order | §16, §17, §18 |
| Pinned versions | §11.2 |
| Every acceptance criterion | §17.3 |
| NFR-01 – NFR-14 | §17.3 table of non-functional requirements |
