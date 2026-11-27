# Software Design — Integrated Health Tracker

> **Status:** **v1.0, APPROVED by the project owner on 2026-11-27.** Items marked 🟡 Proposed or ❓ Unverified still depend on the spikes. Spike results will be recorded here.
> **Purpose of this document:** describe **how** the application is expected to be structured to deliver what [`SPEC.md`](SPEC.md) requires. Requirement IDs (FR-xx, NFR-xx) and story IDs (US-xx) refer to `SPEC.md` and [`EPICS_AND_USER_STORIES.md`](EPICS_AND_USER_STORIES.md).

**Decision status markers**

| Marker | Meaning |
|---|---|
| ✅ **Confirmed** | Already decided in `project.md` / `project_context.md`. |
| 🟡 **Proposed** | Recommended by this draft; needs owner approval and/or a spike. |
| ❓ **Unverified** | Depends on something not yet tested (mostly HealthKit and the build platform). |

Nothing in this document assumes that the framework, any particular database, the build/install route or the HealthKit integration has been finalised or proven.

> **Change 2026-11-27:** the owner confirmed **zero cost**, **no App Store** and **no Mac**. FlutterFlow's free plan cannot download code or deploy, so it can't reach the iPhone; **plain Flutter** replaces it as the candidate. This conflicts with `project_context.md` §8, which still names FlutterFlow. That file has not been edited.

---

## 1. Design overview

The app is a **small, single-user, on-device iPhone app**. Most of it is ordinary "forms + lists + totals": the user types in records, the app stores them and shows them on a timeline and in summaries. The one technically risky part is reading glucose history from Apple Health.

Guiding design principles (from `project_context.md`):

1. **Simplest architecture that works.** No servers, user accounts or background services unless a requirement forces them.
2. **Validate risks first.** HealthKit, the build pipeline and storage are spikes (SPIKE-01/02/03) before feature work.
3. **Reliability over polish.** Correct timestamps, no lost or duplicated data.
4. **The timeline is the centre.** Every record type is designed to appear on the same day view.
5. **Imported data is kept separate** from manual data (different source, read-only).

| Decision | Status |
|---|---|
| iOS app for iPhone, tested on iPhone 16 Pro | ✅ Confirmed |
| Glucose source: Dexcom G6 → Apple Health → app | ✅ Confirmed as intended route · ❓ Unverified |
| Zero cost: no paid services, plans or memberships | ✅ Confirmed (owner, 2026-11-27) |
| No App Store, no TestFlight; personal sideloaded install only | ✅ Confirmed (owner, 2026-11-27) |
| Development platform: **Flutter** (FlutterFlow ruled out: its free plan can't export or deploy) | 🟡 Proposed (SPIKE-02) |
| Build in free cloud macOS (GitHub Actions) → sideload from Windows with a free Apple ID | 🟡 Proposed · ❓ Unverified (SPIKE-02) |
| No backend server; all data on the device | 🟡 Proposed |
| Local on-device database | 🟡 Proposed (SPIKE-03) |
| Local notifications for reminders | 🟡 Proposed |

---

## 2. Proposed application architecture 🟡

**Plain-language explanation:** the app is split into **layers**, like floors of a building. Each layer only talks to the one below it. This keeps the code organised: screens don't need to know *how* data is saved, and the storage code doesn't need to know *what screens look like*. It also means a decision we haven't made yet (for example, which database) only affects one layer.

```mermaid
flowchart TB
    subgraph UI["1. Presentation layer (screens)"]
        S1[Dashboard / Timeline]
        S2[Entry forms]
        S3[Glucose]
        S4[Summaries]
        S5[Settings / Library]
    end

    subgraph LOGIC["2. Application logic layer (services)"]
        L1[Timeline service]
        L2[Nutrition calculator]
        L3[Targets service]
        L4[Summary service]
        L5[Glucose sync service]
        L6[Reminder service]
        L7[Units formatter]
    end

    subgraph DATA["3. Data layer"]
        R1[Repositories<br/>one per record group]
        DB[(Local on-device database)]
    end

    subgraph PLATFORM["4. Platform adapters (iOS features)"]
        HK[HealthKit adapter]
        NT[Notifications adapter]
    end

    UI --> LOGIC
    LOGIC --> R1
    R1 --> DB
    L5 --> HK
    L6 --> NT
    HK -. "read-only" .-> AH[(Apple Health)]
    NT -. "schedules" .-> IOS[iOS notification system]
```

- **No server and no internet dependency** for core features (NFR-02, NFR-09).
- **Adapters** wrap iOS-specific features. If HealthKit turns out to be infeasible, the HealthKit adapter and glucose sync service are removed or replaced without touching the rest of the app.
- The layering is a *logical* structure. How it maps onto files and folders depends on the chosen platform. In Flutter, for example, each layer would simply be a folder of Dart files (`screens/`, `services/`, `data/`, `platform/`).

---

## 3. Main application components

| Component | Responsibility | Key requirements |
|---|---|---|
| **Timeline service** | Gathers all records for a selected local day from every repository, converts them into a common "timeline item" shape and sorts them by time. | FR-01 – FR-06 |
| **Nutrition calculator** | Sums food items into meal totals and meals into daily totals, and tracks "incomplete" totals where values are missing. | FR-27, FR-32, NFR-05 |
| **Targets service** | Stores dated targets and returns the target in effect for any given date. | FR-31, FR-33, FR-38 |
| **Summary service** | Calculates weekly and monthly averages, counts and coverage ("n of N days"). | FR-44 – FR-46 |
| **Glucose sync service** ❓ | Asks the HealthKit adapter for readings, de-duplicates them, saves them and records the sync status. | FR-13 – FR-18 |
| **Reminder service** | Turns reminder settings into scheduled local notifications, and reschedules them when settings change. | FR-48 – FR-50 |
| **Units formatter** | Converts stored canonical units to display units and back. | FR-55 |
| **Repositories** | The only code that reads and writes the database, with one repository per record group (meals, insulin, etc.). | FR-51, FR-52 |
| **HealthKit adapter** ❓ | The thin wrapper around Apple's HealthKit: permission request, query and result mapping. | FR-11, FR-12 |
| **Notifications adapter** | The thin wrapper around iOS local notifications and their permission. | FR-49 |

### 3.1 Internal API (service operations) 🟡

**Plain-language explanation:** the course asks the design to cover the **API**. An API is the list of operations one part of the software offers to another. This app has **no server**, so there is no web API. Its API is the set of operations the screens call on the services and repositories. Defining these before coding means each screen and each service can be built and tested separately. These are descriptions, not code.

| Component | Operation | Input | Output | Used by |
|---|---|---|---|---|
| Timeline service | Get day | local date, optional type filter | records of that day, sorted by time | Dashboard (FR-01 – FR-06, FR-10) |
| Nutrition calculator | Daily totals | local date | kcal, protein, carbs, fat, micronutrients, plus an "incomplete" flag for each | Dashboard overview, nutrition review (FR-27, FR-32) |
| Targets service | Targets on date | local date | nutrition and water targets in effect that day | Overview, nutrition review (FR-33) |
| Targets service | Set target | nutrient or water, amount (or none), effective-from date | saved target | Targets screen (FR-31, FR-38) |
| Summary service | Summary | week or month, period start | averages, counts, "n of N days" coverage, glucose stats ⚠ | Summaries screen (FR-44 – FR-46) |
| Glucose sync service ⚠ | Initial import | — | number of readings imported, or an error | First connection (FR-13) |
| Glucose sync service ⚠ | Refresh | — | sync status: last success, newest reading, last error | App open / foreground / manual (FR-16, FR-17) |
| Glucose sync service ⚠ | Readings in range | start and end date | readings for the graph | Glucose graphs (FR-19, FR-21) |
| Reminder service | Apply settings | reminder settings | notifications rescheduled, or "permission denied" | Reminders screen (FR-48, FR-49) |
| Repositories (one per record type) | Save / Update / Delete / List by date / Get by ID | a record or its ID; a local date | saved record or a clear error | All forms and views (FR-51 – FR-54) |
| Saved-items repositories | List / Save / Rename / Delete | saved meal or supplement | the saved item | Pickers, library screens (FR-28 – FR-30, FR-43) |
| Units formatter | To display / From input | value, measure, chosen unit | converted value and unit label | All screens showing glucose, weight or water (FR-55) |
| HealthKit adapter ⚠ | Request read access / Read glucose in range | date range | raw samples (ID, value, time, source) | Glucose sync service only |
| Notifications adapter | Request permission / Schedule / Cancel all of a kind | reminder definitions | permission state | Reminder service only |

**Rules:** screens never touch the database or HealthKit directly. Every write goes through a repository, and every repository write is all-or-nothing.

---

## 4. Main screens and their responsibilities

| Screen | Responsibility | Stories |
|---|---|---|
| **Welcome / first launch** | Disclaimer (FR-56); optional Apple Health connection explanation; optional quick setup of targets and units. Shown once. | US-05, US-12, US-28 |
| **Dashboard (Today)** | Date navigation, daily overview, glucose day graph ❓, chronological timeline, "add" button, optional type filter. | US-01 – US-04, US-08 |
| **Add-entry chooser** | Pick a record type: meal, insulin, exercise, water, sleep, weight, supplement. | US-03 |
| **Meal form** | Time, meal type, name, food items list, totals, "use saved meal", "save as saved meal". | US-10, US-11 |
| **Food item form** | Name, quantity + unit, kcal, macros, micronutrients. | US-10 |
| **Insulin / Exercise / Water / Sleep / Weight / Supplement forms** | One simple form per type, using the shared validation rules (SPEC §10). The water form has quick-add buttons, and the supplement form has a saved-supplement picker. | US-14 – US-18, US-20, US-21 |
| **Entry detail** | Read-only view of any record. Manual records offer Edit and Delete; imported glucose offers neither. | US-26 |
| **Glucose** ❓ | Day / week / month graph, sync status (last import, newest reading, 3-hour delay note), manual refresh. | US-07 – US-09 |
| **Summaries** | Week / month toggle, period navigation, metrics, optional tap-through to a day. | US-22 – US-24 |
| **Weight history** | List of weights; optional chart. | US-18, US-19 |
| **Settings** | Targets, units, reminders, Apple Health connection, saved meals, saved supplements, about/disclaimer. | US-12, US-16, US-27, US-28 |

---

## 5. Navigation structure 🟡

A bottom **tab bar** with four tabs, which is a standard iPhone pattern. Logging always starts from the dashboard's "add" button so that it never depends on which tab the user is on.

```mermaid
flowchart LR
    W[Welcome<br/>first launch only] --> T

    subgraph Tabs
        T[Today<br/>Dashboard + Timeline]
        G[Glucose ❓]
        S[Summaries]
        X[Settings]
    end

    T -->|+ Add| A[Add-entry chooser]
    A --> F1[Meal form] --> F1a[Food item form]
    A --> F2[Insulin / Exercise / Water /<br/>Sleep / Weight / Supplement forms]
    T -->|tap item| D[Entry detail] -->|Edit| F2
    D -->|Edit meal| F1
    S -->|tap day| T
    G -->|tap day| T
    X --> X1[Targets]
    X --> X2[Units]
    X --> X3[Reminders]
    X --> X4[Apple Health connection ❓]
    X --> X5[Saved meals & supplements]
    X --> X6[Weight history]
    X --> X7[About / disclaimer]
```

If SPIKE-01 fails, the **Glucose** tab and the Apple Health settings entry are simply not built. The rest of the navigation is unchanged.

---

## 6. High-level data model and main entities 🟡

### 6.1 Approach: one table per record type

**Decision (proposed):** store each record type in its own table (meals, insulin events, water entries, …) with a shared set of common fields. The timeline is built by reading each table for the selected day and merging the results.

**Why, in plain language:** each record type has different fields (a meal has food items; a sleep record has a start and an end). Separate tables keep each one simple and validated. The alternative, one big "events" table with lots of optional columns or a free-form data field, is quicker to start but harder to keep correct, and correctness matters more here (NFR-05).

### 6.2 Common fields (every manual record)

| Field | Purpose |
|---|---|
| `id` | Unique identifier (generated). |
| `occurred_at_utc` | When it happened, as a universal timestamp (UTC). |
| `time_zone` | Time zone it was recorded in (e.g., `Europe/London`). |
| `local_date` | The calendar day it belongs to, calculated once at save time. This makes "give me everything for 3 March" a simple, fast lookup. |
| `created_at`, `updated_at` | Ordering and troubleshooting. |
| `source` | `manual` or `apple_health`. |
| `notes` | Optional free text. |

**Why store both UTC and the time zone?** UTC is unambiguous for ordering. The time zone lets the app show "08:00" for a breakfast logged at 08:00, even after the user travels or clocks change for daylight saving (NFR-06).

### 6.3 Entities

| Entity | Main fields (in addition to common fields) |
|---|---|
| `GlucoseReading` ❓ | `value_mg_dl`, `healthkit_uuid` (unique), `source_name` |
| `Meal` | `meal_type?`, `name?` |
| `MealItem` | `meal_id`, `name`, `quantity`, `quantity_unit`, `kcal?`, `protein_g?`, `carbs_g?`, `fat_g?`, micronutrient columns (all optional) |
| `SavedMeal` | `name` |
| `SavedMealItem` | `saved_meal_id`, same nutrient fields as `MealItem` |
| `InsulinEvent` | `units`, `insulin_type?` |
| `ExerciseSession` | `activity_type`, `custom_name?`, `duration_min`, `intensity?` |
| `WaterIntake` | `amount_ml` |
| `SleepRecord` | `start_utc`, `end_utc` (`local_date` = wake day) |
| `WeightMeasurement` | `weight_kg` |
| `SupplementIntake` | `name`, `amount?`, `amount_unit?` |
| `SavedSupplement` | `name`, `default_amount?`, `default_unit?` |
| `NutritionTarget` | `nutrient`, `daily_amount`, `effective_from` |
| `WaterTarget` | `daily_amount_ml`, `effective_from` |
| `ReminderSetting` | `kind` (water/meal), `enabled`, `interval_min?`, `active_from?`, `active_to?`, `fixed_times?` |
| `AppSettings` (single row) | units, `onboarding_done`, `health_connected_prompted` |
| `GlucoseSyncState` (single row) ❓ | `last_success_at`, `newest_reading_at`, `last_error?` |

**Micronutrients as fixed optional columns (proposed):** the list is decided (OQ-9): fibre, sodium, potassium, calcium, magnesium, iron and vitamins A, C, D, E, K, B6, B12 and folate. That makes 14 optional columns (`fibre_g`, `sodium_mg`, `vitamin_d_ug`, …), which are simplest to query and understand. The trade-off is that adding a nutrient later means a small database change. A flexible "nutrient name/value" table avoids that but makes every total calculation more complex. That is not worth it for the MVP.

**Canonical units:** values are always **stored** in one unit (mg/dL, kg, ml, g, kcal) and converted only for display (FR-55). This avoids mixed-unit totals.

---

## 7. Relationships between data entities

```mermaid
erDiagram
    MEAL ||--|{ MEAL_ITEM : contains
    SAVED_MEAL ||--|{ SAVED_MEAL_ITEM : contains
    SAVED_MEAL ||..o{ MEAL : "copied into (no live link)"
    SAVED_SUPPLEMENT ||..o{ SUPPLEMENT_INTAKE : "copied into (no live link)"

    MEAL {
        string id
        datetime occurred_at_utc
        string time_zone
        date local_date
        string meal_type
        string name
    }
    MEAL_ITEM {
        string id
        string meal_id
        string name
        float quantity
        string quantity_unit
        float kcal
        float protein_g
        float carbs_g
        float fat_g
    }
    SAVED_MEAL {
        string id
        string name
    }
    SAVED_MEAL_ITEM {
        string id
        string saved_meal_id
        string name
        float quantity
        float kcal
    }
    SUPPLEMENT_INTAKE {
        string id
        date local_date
        string name
        float amount
    }
    SAVED_SUPPLEMENT {
        string id
        string name
        float default_amount
    }
    GLUCOSE_READING {
        string id
        string healthkit_uuid
        datetime occurred_at_utc
        date local_date
        float value_mg_dl
    }
    NUTRITION_TARGET {
        string nutrient
        float daily_amount
        date effective_from
    }
```

Key relationship rules:

- **Meal → MealItem:** one meal has one or more items. Deleting a meal deletes its items.
- **SavedMeal → Meal is a copy, not a link.** Logging a saved meal copies its items into a new `Meal`. Editing or deleting the saved meal never changes history (FR-29, FR-30). The same applies to saved supplements (FR-43).
- **Targets are not linked to records.** To compare a day with its target, the Targets service looks up the newest target whose `effective_from` is on or before that day (FR-33).
- **Insulin, exercise, water, sleep and weight** are independent tables with no relationships. They are connected only *by date* on the timeline. That date-based connection is exactly the "same day" idea at the heart of the product.
- **GlucoseReading** is independent and read-only. `healthkit_uuid` is unique, which prevents duplicates at the database level (FR-15).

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
    D->>TS: getDay(local_date)
    TS->>R: fetch meals, insulin, exercise, water,<br/>sleep, weight, supplements, glucose for local_date
    R-->>TS: records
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

    U->>F: Add → Meal → choose saved meal
    F->>F: Copy saved items into new meal (snapshot)
    U->>F: Adjust servings, confirm time → Save
    F->>F: Validate (SPEC §10)
    F->>MR: save meal + items (one transaction)
    alt save succeeds
        MR-->>F: ok
        F-->>D: return; timeline and totals refresh
    else save fails
        MR-->>F: error
        F-->>U: Error message, form keeps data (FR-52)
    end
```

"One transaction" means the meal and all its items are saved together or not at all. This prevents half-saved meals.

### 8.3 Glucose refresh ❓

See §10.

### 8.4 Changing reminder settings

1. The user edits a reminder in Settings.
2. If notification permission has never been requested, the app requests it (FR-49).
3. The Reminder service **cancels all of this app's reminders of that kind and reschedules them** from the new settings. Rebuilding from scratch is simpler and less error-prone than patching individual notifications.
4. The setting is saved.

---

## 9. Proposed data storage approach 🟡 (PROVISIONAL — decided in SPIKE-03)

### 9.1 Options

| Option | How it works | Pros | Cons |
|---|---|---|---|
| **A. Local on-device database** (e.g., SQLite) | Data stored in a database file inside the app on the phone. | Private (data never leaves the phone); works offline; free; handles ~100k glucose readings/year easily; good at date-range queries. | No automatic backup or multi-device sync. |
| **B. Cloud database** (e.g., Firebase or Supabase) | Data stored on a provider's servers. | Built-in backup; future multi-device. | Health data leaves the device; needs a sign-in (conflicts with "no accounts" simplicity); free tiers have limits and can change, which risks breaking the zero-cost rule (NFR-11); more privacy and compliance questions; Apple has rules on health data storage. |
| **C. Simple key-value app state** | Small values saved as settings. | Easiest. | Not suitable for thousands of records, date queries or totals. Fine for *settings only*. |

### 9.2 Recommendation (provisional)

**Option A, local on-device database**, with Option C used only for simple settings if the platform makes that easier.

Reasons:

- one user and one device;
- privacy of health data (NFR-09);
- offline use (NFR-02);
- no recurring cost (NFR-11);
- no account or login needed.

**Accepted risk:** if the phone is lost or the app is deleted, data may be lost. Normal iPhone device backups *may* include app data, but this has not been verified and must not be relied on. The owner has accepted this risk for the MVP (OQ-6, decided 2026-11-27). Data export (a future extension) is the planned mitigation.

**SPIKE-03 must confirm:**

1. Can the chosen platform create, read, update and delete records in a local database, including multi-row transactions?
2. Does data survive installing a newer build **and** the weekly re-sign/reinstall that free Apple ID signing requires (§11.1)?
3. Is querying a day of ~300 glucose readings fast enough (NFR-03)?

*(For Flutter, free open-source SQLite packages such as `sqflite` or `drift` are candidates to evaluate. Most of this spike can be tested on Windows before touching the iPhone.)*

---

## 10. Proposed HealthKit integration architecture ❓ (UNVERIFIED)

> Nothing in this section has been tested. It describes the intended design, which SPIKE-01 must confirm or change.

### 10.1 Data path

```mermaid
flowchart LR
    CGM[Dexcom G6 sensor] --> DX[Dexcom G6 app]
    DX -->|shares, ~3 h delay| AH[(Apple Health)]
    AH -->|read-only query,<br/>after user permission| ADP[HealthKit adapter]
    ADP --> SYNC[Glucose sync service]
    SYNC -->|insert-or-ignore<br/>by healthkit_uuid| DB[(Local database)]
    SYNC --> ST[GlucoseSyncState]
    DB --> UI[Dashboard graph / Glucose screen]
    ST --> UI
```

### 10.2 Design choices

| Topic | Proposed design | Why |
|---|---|---|
| **Permission** | Request **read** access for the blood-glucose type only. Request **no** write access. Show an explanation screen first (FR-11). | Minimum permissions; matches scope. |
| **Platform bridge** | Use an existing, maintained plugin for the chosen framework (for Flutter, the free community `health` package is a candidate to evaluate) rather than writing native Swift code. | "Reuse existing technologies". The spike must confirm the plugin reads blood glucose with sample identifiers and source names. |
| **Native configuration** | The iOS app needs the HealthKit capability (entitlement) and a Health usage description in its configuration. | Required by Apple. In a Flutter project these are text files (`ios/Runner/Info.plist` and an entitlements file) that can be edited on Windows. Apple lists HealthKit as allowed for free Apple IDs. **Whether the sideloading tool keeps the HealthKit entitlement when it re-signs the app is the key SPIKE-02 question.** |
| **Initial import** | Query readings from *now − 90 days* to now (OQ-7) and save them in batches. | Bounded first load. |
| **Refresh strategy** | On app open/foreground and manual refresh, re-query a **sliding window** from (newest stored reading − 48 h) to now, and insert any reading whose `healthkit_uuid` is not already stored. | Very simple to understand and test. The overlap safely catches readings that arrive late because of the 3-hour delay. Duplicates are impossible thanks to the unique identifier. |
| **Alternative (later)** | HealthKit "anchored queries", which return only what changed since last time, including deletions. | More efficient, but more complex and dependent on plugin support. Only adopt if the sliding window proves too slow. |
| **De-duplication** | Unique constraint on `healthkit_uuid` in the database. | Guarantees FR-15 even if sync code has a bug. |
| **Source filter** | Keep only readings whose source is the Dexcom app *(if the spike shows other sources exist)*. | Avoids mixing in unrelated glucose entries. Configurable later. |
| **Units** | Ask HealthKit for values in mg/dL and store mg/dL; convert for display. | Canonical storage (§6.3). |
| **Day assignment** | `local_date` of a reading = its timestamp converted with the phone's time zone at import. | Simple; see the trade-off in §14. |
| **Background sync** | **Not** in the MVP. Sync only while the app is open. | The data is delayed anyway; background delivery adds complexity and permission questions. |
| **Deletions in Apple Health** | MVP: readings deleted in Apple Health inside the sliding window are not detected and stay in the app. | Rare case; anchored queries can fix it later if needed. |

### 10.3 Glucose refresh sequence

```mermaid
sequenceDiagram
    participant App as App (foreground)
    participant GS as Glucose sync service
    participant HK as HealthKit adapter
    participant DB as Local database

    App->>GS: refresh()
    GS->>DB: newest stored reading time
    GS->>HK: readings from (newest − 48h) to now
    alt HealthKit returns readings
        HK-->>GS: samples (uuid, value, time, source)
        GS->>DB: insert-or-ignore by uuid (batch)
        GS->>DB: GlucoseSyncState.last_success_at = now
    else returns nothing
        HK-->>GS: empty
        GS->>DB: last_success_at = now (no new data)
        Note over GS: Cannot tell "no permission" from "no data"<br/>→ neutral message (FR-18)
    else error
        HK-->>GS: error
        GS->>DB: last_error = message (existing data untouched)
    end
    GS-->>App: status for display (FR-17)
```

### 10.4 Important HealthKit behaviour to design around

- **iOS hides whether read permission was denied.** For privacy, an app asking to *read* health data cannot find out if the user said no. Queries just return nothing. The UI must therefore never say "permission denied" with certainty (FR-18).
- **Health data is not available while the iPhone is locked.** Apple Health's store is encrypted at that point. This is another reason to sync only while the app is in use.
- **The simulator has no Dexcom data.** Real testing requires the iPhone 16 Pro.

### 10.5 SPIKE-01 checklist

1. Build a minimal Flutter app with HealthKit enabled, using the pipeline proven in SPIKE-02 (§11.1).
2. Sideload it onto the iPhone 16 Pro.
3. Request blood-glucose read permission.
4. Read and display the last 24 h of readings with timestamps, values, source and UUID.
5. Read 90 days and record how many readings come back and how long it takes.
6. Compare a few readings with the Apple Health app.
7. Note the observed delay.
8. Write up the result: works / works with limitations / doesn't work.

---

## 11. External services and dependencies

| Dependency | Role | Status | Notes |
|---|---|---|---|
| Apple HealthKit | Source of glucose history | ❓ Unverified | Read-only; requires native configuration. |
| Dexcom G6 app | Writes readings to Apple Health | ✅ Existing (user-side) | ~3-hour delay; not integrated directly. |
| iOS local notifications | Reminders | 🟡 Proposed | No server needed. |
| Flutter SDK | App framework | 🟡 Proposed | Free and open source; runs on Windows. |
| Free Apple ID | Code signing for personal install | ✅ Confirmed (no paid membership) | Prefer a separate Apple ID used only for signing. |
| GitHub Actions (free macOS runner) | Compile the unsigned iOS app | 🟡 Proposed · ❓ Unverified | Xcode only runs on macOS. Limited free macOS minutes on private repos; check current terms. |
| Sideloading tool on Windows (e.g., Sideloadly, AltStore/AltServer) | Sign with the free Apple ID and install on the iPhone | 🟡 Proposed · ❓ Unverified | Third-party software; 7-day expiry; whether it keeps HealthKit is unverified. |
| ~~FlutterFlow~~ | ~~Visual app builder~~ | ❌ Ruled out | Free plan can't download code or deploy (zero-cost rule). |
| Third-party plugins (e.g., health, database, notifications) | Access to iOS features | 🟡 To be chosen | Prefer well-maintained, widely used packages; record each choice and its reason. |
| GitHub | Source control, documentation | ✅ Confirmed | No secrets or real health data committed. |
| OpenAI Codex / ChatGPT | AI-assisted development | ✅ Confirmed (development tool only) | Not part of the running app. No real health data should be pasted into AI tools. |

**No backend server, no cloud database and no analytics** are part of the proposed MVP design.

### 11.1 Build and install pipeline (no Mac, zero cost) 🟡 ❓

**Plain-language explanation:** an iPhone app has to be *compiled* (turned into an app file) on a Mac and *signed* (stamped with an Apple identity so the iPhone trusts it). Without a Mac, we rent one for free for a few minutes in the cloud to compile, then sign and install from Windows.

```mermaid
flowchart LR
    PC["Windows PC<br/>write code, run tests,<br/>preview UI"] -->|git push| GH[GitHub repo]
    GH -->|triggers| CI["GitHub Actions<br/>free macOS runner<br/>flutter build ios --no-codesign"]
    CI -->|unsigned .ipa download| PC2[Windows PC]
    PC2 -->|"sideloading tool +<br/>free Apple ID"| IP[iPhone 16 Pro<br/>Developer Mode on]
    IP -.->|"every 7 days:<br/>re-sign + reinstall"| PC2
```

| Step | Where | Notes |
|---|---|---|
| Write code and test logic | Windows | Most of the app (forms, timeline, totals, storage) can be developed and tested on Windows (e.g., as a Windows desktop or web preview). HealthKit and notifications can only be tested on the iPhone. |
| Compile | GitHub Actions macOS runner | Only when an iPhone build is needed, to stay inside the free minutes. |
| Package | GitHub Actions | `Runner.app` is put in a `Payload` folder and zipped into an `.ipa`. |
| Sign + install | Windows sideloading tool | Uses the free Apple ID. The owner enters the password; it is never stored in the repo or typed by an AI tool. |
| Keep working | Weekly | Re-sign and reinstall before the 7-day expiry. Data must survive this (NFR-04). |

**SPIKE-02 checklist:**

1. Install the Flutter SDK on Windows and create a hello-world app.
2. Add a GitHub Actions workflow that builds an unsigned `.ipa`.
3. Create a separate free Apple ID for signing. Enable Developer Mode on the iPhone.
4. Sideload the `.ipa` and confirm it opens.
5. Add the HealthKit entitlement and Info.plist text, rebuild and sideload again. Check that the app can show the Health permission prompt. **This is the key test.**
6. Save one test value, reinstall the same app over it and confirm the value survives.
7. Record the macOS minutes one build uses.
8. Write up the result: works / works with limitations / doesn't work.

**If step 5 fails:** try a different sideloading tool. If none keeps HealthKit, glucose import is not possible under the zero-cost rule. Glucose is then dropped from the MVP (OQ-1, decided), and the rest of the app proceeds unchanged.

---

## 12. Privacy and security design considerations

| Concern | Design response |
|---|---|
| Health data leaving the phone | No network calls carry health data. Local storage only (🟡 pending SPIKE-03). No analytics or ad SDKs. |
| Excess permissions | HealthKit: read blood glucose only. Notifications: requested only when reminders are first enabled. |
| Data at rest | Rely on iOS Data Protection: files are encrypted while the device is locked. Use the platform's default protected storage location. |
| Lock-screen exposure | Generic reminder text only (FR-50). |
| Imported vs manual confusion | `source` field on every record; distinct visual style; imported readings are read-only. |
| Medical-safety boundary | No dose fields are pre-filled or calculated. No predictive or interpretive logic exists in any component. A disclaimer is shown (FR-56). A pre-release review checks NFR-10. |
| Development leaks | Test with synthetic data. `.gitignore` excludes signing certificates, provisioning profiles and keys. Don't paste real readings into AI tools. |
| Apple policy | Check current App Store / HealthKit guidelines before any cloud storage or distribution decision. |

---

## 13. Error handling and data synchronisation considerations

| Area | Approach |
|---|---|
| **Saving records** | Validate in the form first (SPEC §10). Write in a single transaction. Close the form only on success. On failure, keep the form open and show a message (FR-52). |
| **Loading data** | If the database can't be opened, show an error with a retry option. **Never** auto-reset or recreate the database over existing data. |
| **Glucose sync** ❓ | Sync is "best effort": a failure never deletes or changes existing readings. Status shows the last success and the last error. Unique identifiers make retries safe ("idempotent" — running it twice has the same result as once). |
| **Late-arriving glucose** | Expected because of the 3-hour delay. The 48-hour overlap window picks it up. |
| **Time zones / DST** | Store UTC + time zone + `local_date`. Day views query by `local_date`. Display uses the record's own time zone. |
| **Device clock changes** | Records keep the time the user entered. The future-time validation uses the current device time. |
| **Reminders** | Rebuild the schedule after settings change and on app launch, so they recover from any inconsistency. |
| **Totals consistency** | Totals are **calculated when needed** from stored records, not stored separately. This guarantees they always match the records (NFR-05) and avoids "sync" between totals and data. |
| **Data migrations** | When the database structure changes between development builds, use versioned migrations so existing data is kept (NFR-04). |

---

## 14. Technical risks and trade-offs

| ID | Risk | Impact | Likelihood | Mitigation |
|---|---|---|---|---|
| TR-1 | HealthKit glucose import is not feasible on the chosen platform | High (EPIC-02 lost) | Unknown | SPIKE-01 first; adapter isolation; if it fails, drop glucose from the MVP (OQ-1, decided). |
| TR-2 | The sideloading tool drops the HealthKit entitlement when re-signing | High (EPIC-02 lost) | Unknown | SPIKE-02 step 5; try more than one tool; otherwise drop glucose (OQ-1). |
| TR-3 | The no-Mac pipeline doesn't work, or free macOS minutes run out | High | Medium | SPIKE-02 first; build for iPhone only when needed; do most testing on Windows. |
| TR-12 | 7-day expiry is forgotten and the app stops opening | Low (data should be kept) | High | Weekly calendar reminder; verify data survives reinstall (NFR-04). |
| TR-13 | A third-party sideloading tool misuses the Apple ID | Medium | Low | Use a separate Apple ID only for signing; never the main account. |
| TR-14 | A free tier changes terms (GitHub minutes, tool becomes paid) | Medium | Low–Medium | Keep the pipeline simple and swappable; recheck terms before relying on them. |
| TR-4 | Data loss (phone lost, app deleted, failed migration) | High | Low–Medium | Transactions, migrations, no auto-reset; prioritise data export after MVP. |
| TR-5 | Timeline cluttered by ~288 glucose readings/day | Medium | High if naive | Graph + tap-for-reading, not one row per reading (OQ-12, decided). |
| TR-6 | Time zone / DST bugs | Medium | Medium | UTC + tz + `local_date`; explicit tests (NFR-06). |
| TR-7 | Scope creep (food DB, AI, auto-imports) | Medium | Medium | Non-goals list; MoSCoW priorities; owner sign-off for changes. |
| TR-8 | Owner must read and maintain real code (no visual builder) | Medium | High | Codex writes code in small, explained steps; layered structure keeps each file simple. |
| TR-9 | Chart performance with month views (~8,600 points) | Low–Medium | Medium | Downsample for display in week/month views (e.g., hourly averages for drawing only). |
| TR-10 | Dexcom device/app changes (e.g., moving to a newer sensor) | Low | Medium | Design reads generic HealthKit blood glucose and is not Dexcom-specific beyond an optional source filter. |
| TR-11 | Learning curve for the owner | Medium | High | Small increments; explanations; spikes as learning exercises. |

**Key trade-offs made in this draft:**

- **Local-only vs cloud:** privacy, simplicity and cost were chosen over backup and multi-device.
- **Separate tables vs one events table:** correctness and clarity were chosen over a faster start.
- **Sliding-window sync vs anchored queries:** simplicity was chosen over efficiency and deletion detection.
- **Totals calculated on demand vs stored:** guaranteed correctness was chosen over a tiny performance gain.
- **Snapshot copy of saved meals:** accurate history was chosen over "edit once, update everywhere".
- **Glucose day by device time zone at import:** simplicity was accepted; readings taken while travelling may be assigned using a different time zone from manual records.

---

## 15. Future architectural considerations

These are **not** part of the MVP. They are listed so that today's design doesn't block them:

- **Data export** (e.g., CSV), the first recommended post-MVP item (mitigates TR-4). It fits easily on top of repositories.
- **Backup / multi-device sync:** would add a cloud storage layer behind the repositories. Requires a privacy review and a check of Apple's rules.
- **Automatic imports** of workouts, sleep or weight from Apple Health: would reuse the HealthKit adapter and sync pattern with `source = apple_health`.
- **Food database integration:** would plug into the food item form as a lookup. The data model already stores values per item.
- **Anchored HealthKit queries / background delivery:** an upgrade to the glucose sync service only.
- **Home-screen widgets** (e.g., water progress).
- **Flexible nutrient table:** if the micronutrient list grows a lot.

---

## 16. Project structure (files and modules) 🟡

These are the files and folders the implementation pipeline works in. The Flutter app lives in `app/` so the documents stay at the repository root. The layers from §2 map onto folders:

```
app/                              Flutter project (created with `flutter create`)
  pubspec.yaml                    dependencies (free, open-source packages only)
  lib/
    main.dart                     app start, tab navigation (§5)
    strings.dart                  all UI text in one place (English)
    screens/                      presentation layer (§4)
      dashboard/  entry_forms/  entry_detail/  glucose/  summaries/  settings/  onboarding/
    services/                     application logic layer (§3, §3.1)
      timeline_service.dart  nutrition_calculator.dart  targets_service.dart
      summary_service.dart  glucose_sync_service.dart  reminder_service.dart
      units_formatter.dart  validation.dart (SPEC §10 rules)
    data/                         data layer (§6, §9)
      database.dart               schema + versioned migrations
      models/                     one file per entity (§6.3)
      repositories/               one repository per record group
    platform/                     platform adapters
      healthkit_adapter.dart  notifications_adapter.dart
  test/                           mirrors lib/ (see §17)
  ios/Runner/Info.plist           Health usage description (added in step 2)
  ios/Runner/Runner.entitlements  HealthKit capability (added in step 2)
.github/workflows/ios-build.yml   unsigned .ipa build on the free macOS runner (§11.1)
docs/spikes/                      written spike results (SPIKE-01/02/03)
```

Packages not yet chosen: the local database package (`drift` or `sqflite`, decided in step 3) and the HealthKit plugin (`health`, confirmed or replaced in step 2). Each choice is recorded in this section when it is made.

## 17. Test strategy and commands

**What is tested, and where:**

| Level | What | Where it runs |
|---|---|---|
| Unit tests | Services: timeline sorting, nutrition totals and "incomplete" flags, targets on a date, summaries and coverage, unit conversion, validation rules (SPEC §10) | Windows (`flutter test`) |
| Repository tests | Save / update / delete / list by date against an in-memory database; migrations keep data | Windows (`flutter test`) |
| Widget tests | Forms: required fields, validation messages, Save only on success | Windows (`flutter test`) |
| Device checks (manual, by the owner) | HealthKit permission and reading glucose, notifications, data surviving a reinstall, the app running on the iPhone | iPhone 16 Pro, after sideloading |

**Authoritative commands** (run from `app/`; agents use exactly these):

| Purpose | Command |
|---|---|
| Install dependencies | `flutter pub get` |
| Static checks | `flutter analyze` |
| All automated tests | `flutter test` |
| iOS build | Not possible on Windows. Push to GitHub; `.github/workflows/ios-build.yml` builds the unsigned `.ipa`. |

The implementer and verifier MUST run `flutter analyze` and `flutter test` (once `app/` exists) before reporting. Steps with nothing to test yet (pure configuration) report that explicitly.

**Acceptance criteria:** each story's acceptance criteria in `EPICS_AND_USER_STORIES.md` are the test plan. Criteria that need the phone (HealthKit, notifications, persistence after reinstall) are checked manually by the owner and recorded in the step's pull-request description. All tests use synthetic data only.

## 18. Implementation order

Each step is **one run of the pipeline**: `/implement DESIGN.md <step>`. A run implements only its step, treats earlier steps as present, and must leave `flutter analyze` and `flutter test` green. Steps marked **Owner** are done by a person, not an agent.

| Step | Who | Content | Stories / tasks |
|---|---|---|---|
| 0 | **Owner** | Install Git for Windows and the Flutter SDK (both free) and check them with `flutter doctor`. Create a separate free Apple ID for signing. Enable Developer Mode on the iPhone. | T-S2.1 (install part) |
| 1 | Agent → Owner | Flutter project in `app/` with the §16 folder layout, `strings.dart`, a placeholder dashboard and one passing test; GitHub Actions workflow that builds an unsigned `.ipa`. **Then the owner** downloads the `.ipa`, sideloads it and confirms it opens. | T-S2.1, T-S2.2, T-S2.3 |
| 2 | Agent → Owner | HealthKit entitlement and usage text, plus a temporary test screen that requests read access and lists the last 24 h of glucose readings. **Then the owner** sideloads it and records the result in `docs/spikes/`. If HealthKit doesn't work, glucose is dropped (SPEC OQ-1) and steps 8 and the ⚠ parts of 9 are skipped. | T-S2.4, T-S1.1, T-S1.2 |
| 3 | Agent | Choose the database package, then build `database.dart` with versioned migrations, the common record fields (§6.2) and the water repository with tests. Record the choice in §16. | T-S3.1, T-S3.2, T-25.1 |
| 4 | Agent | Timeline service; dashboard with date navigation and empty state; add-entry chooser; water logging end to end; save-only-on-success. | US-01, US-03, US-16 (logging), US-25 |
| 5 | Agent | Insulin, exercise, sleep, weight and supplement logging; entry detail with edit and delete. | US-14, US-15, US-17, US-18, US-20, US-26 |
| 6 | Agent | Meals with food items and totals; saved meals. | US-10, US-11 |
| 7 | Agent | Dated targets; daily overview; nutrition review; water target and progress. | US-12, US-13, US-02, US-16 (target) |
| 8 | Agent ⚠ | Glucose import, refresh, sync status and day graph (only if step 2 passed). | US-05 – US-08 |
| 9 | Agent | Weekly and monthly summaries (glucose stats only if step 2 passed). | US-22, US-23 ⚠ |
| 10 | Agent | Reminders, units setting, first-launch disclaimer. | US-27, US-28, FR-56 |
| 11 | Agent | Should/Could items: timeline filter, multi-day glucose ⚠, weight chart, saved supplements, open a day from a summary. | US-04, US-09, US-19, US-21, US-24 |

After each step, the owner checks the result against the acceptance criteria (step 5 of the course workflow) before starting the next one.

---

## Appendix — Requirement coverage check

| SPEC area | Covered by design sections |
|---|---|
| FR-01 – FR-10 Timeline & dashboard | §3 Timeline service, §4 Dashboard, §8.1 |
| FR-11 – FR-23 Glucose ❓ | §10, §6.3 `GlucoseReading`, `GlucoseSyncState` |
| FR-24 – FR-33 Nutrition | §3 Nutrition calculator, Targets service; §6–7 Meal model; §8.2 |
| FR-34 – FR-43 Lifestyle logging | §4 forms; §6.3 entities |
| FR-44 – FR-47 Summaries | §3 Summary service; §4 Summaries screen |
| FR-48 – FR-50 Reminders | §3 Reminder service; §8.4 |
| FR-51 – FR-54 Persistence, edit, delete | §9, §13 |
| FR-55 Units | §3 Units formatter; §6.3 canonical units |
| FR-56 Disclaimer | §4 Welcome, Settings |
| Files and modules, test strategy, implementation order | §16, §17, §18 |
| NFR-01 – NFR-13 | §2 (offline, privacy), §6.2 (time), §12, §13, §14 |
