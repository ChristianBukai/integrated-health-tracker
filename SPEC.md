# Functional Specification — Integrated Health Tracker

> **Status:** v1.2 (2026-12-15), approved by the owner (v1.0 on 2026-11-27). Changes are agreed with the owner; their history is in git. No open question in §17 blocks implementation.
>
> **Purpose of this document:** describe **what** the application must do, in enough detail to guide implementation and testing. **How** it is built is covered in [`DESIGN.md`](DESIGN.md).
> **Based on:** [`project.md`](project.md), [`project_context.md`](project_context.md). Related: [`INITIATIVE.md`](INITIATIVE.md), [`EPICS_AND_USER_STORIES.md`](EPICS_AND_USER_STORIES.md).

**Markers used in this document**

| Marker | Meaning |
|---|---|
| ⚠ | Uses Apple Health (HealthKit). Tested and working on the owner's iPhone ([SPIKE-01](docs/spikes/SPIKE-01.md), [SPIKE-02](docs/spikes/SPIKE-02.md)). |
| *(proposed)* | Not stated in the source documents, but an **adopted default**, which agents implement as written. The owner may change it; that is a spec change. |
| *(inferred)* | Not stated explicitly, but needed for a stated requirement to work. |
| **shall** | Mandatory requirement. |
| **should** | Recommended; the MVP can be accepted without it. |

---

## 0. Specification at a glance (course format)

This short version is meant to be read by someone who has never heard of the project. Sections 1–18 below give the full detail.

| Section | Integrated Health Tracker |
|---|---|
| **Problem** | Glucose, meals, insulin, exercise, water, sleep, weight and supplements are spread over several apps, so it's hard to review one day as a whole. |
| **Users and roles** | One role only: the owner, a single person using the app on their own iPhone. There is no admin role, no accounts and no other users. |
| **Functions** | The list 1.1 – 6.5 below. Each is one sentence, from the user's point of view. |
| **Constraints** | iPhone app tested on an iPhone 16 Pro. Built with Flutter on a Windows PC with no Mac. **Zero cost**: free tools only, free Apple ID, sideloaded install, no App Store. Data stays on the phone, in a local SQLite database. Glucose comes only from Apple Health (Dexcom G6, delayed by up to about 3 h). The app is installed with Impactor, which keeps the HealthKit permission. English UI. |
| **Out of scope** | Real-time glucose and alerts, replacing Dexcom, insulin dose advice, diagnosis, predictions, AI recommendations, food photos, barcodes, food database, automatic import of other activities, multiple users, social features, workout planning, data export, cloud sync. These are deliberately left out of version 1. |
| **Decided questions** *(owner)* | Data is stored only on the phone, and the risk of losing it is accepted (OQ-6). Micronutrients: fibre, sodium, potassium, calcium, magnesium, iron and the common vitamins A, C, D, E, K, B6, B12 and folate (OQ-9). Glucose is shown in mg/dL by default (OQ-10). One "saved meal" feature also covers saved foods (OQ-11). Glucose appears as a graph above the timeline, not one row per reading (OQ-12). Overnight sleep belongs to the wake-up day (OQ-13). Targets are dated, so past days keep their old targets (OQ-18). Edit and delete are in the MVP (OQ-20). The local database is SQLite through `drift` (OQ-6, DESIGN §9). |
| **Open questions** | None are open for implementation: each has an adopted default that agents follow. Defaults the owner may still change: initial glucose import of 90 days (OQ-7), weeks start on Monday (OQ-14), no in-app lock (OQ-15), English only (OQ-16), no glucose reference band (OQ-17), name "Integrated Health Tracker" (OQ-19). Full list in §17. |

### Functions

The labels in brackets link each function to its user story in [`EPICS_AND_USER_STORIES.md`](EPICS_AND_USER_STORIES.md). ⚠ = depends on HealthKit.

**1. Daily dashboard**
- 1.1 I can see all of one day's records in a single timeline, in time order, and move between days. (US-01)
- 1.2 I can see a short overview of the day's nutrition and water against my targets, and how fresh my glucose data is. (US-02)
- 1.3 I can add any kind of entry straight from the dashboard. (US-03)
- 1.4 I can hide or show certain kinds of entries on the timeline. (US-04, Could)

**2. Glucose history ⚠**
- 2.1 I can let the app read my glucose readings from Apple Health. (US-05)
- 2.2 I can see my glucose history imported from Apple Health, without duplicates. (US-06)
- 2.3 I can see how old the newest reading is and where readings are missing. (US-07)
- 2.4 I can see a day's glucose on a graph next to my timeline. (US-08)
- 2.5 I can view glucose over a week or a month. (US-09, Should)

**3. Nutrition**
- 3.1 I can log a meal with its name, calories, macronutrients and selected micronutrients. (US-10)
- 3.2 I can save meals I eat often and log them again in a few taps. (US-11)
- 3.3 I can set my own daily nutrition targets. (US-12)
- 3.4 I can compare the day's nutrition with my targets. (US-13)

**4. Lifestyle logging**
- 4.1 I can log an insulin event with its amount and time. The app never suggests a dose. (US-14)
- 4.2 I can log an exercise or gym session. (US-15)
- 4.3 I can log water quickly and see progress toward my daily water target. (US-16)
- 4.4 I can log when I went to sleep and woke up. (US-17)
- 4.5 I can log my body weight and see past weights. (US-18)
- 4.6 I can see my weight on a chart. (US-19, Could)
- 4.7 I can log the supplements and vitamins I take. (US-20)
- 4.8 I can keep a list of my regular supplements, which starts with a few products already filled in, and log how many tablets or capsules I took. I can tick off the ones I take every day, such as creatine. (US-21, Should)

**5. Summaries**
- 5.1 I can see weekly and monthly summaries of my records. (US-22)
- 5.2 I can see basic glucose statistics in those summaries. (US-23, Should ⚠)
- 5.3 I can open a specific day from a summary. (US-24, Could)

**6. Reminders, settings and data**
- 6.1 Everything I record is still there after I close the app or restart the phone. (US-25)
- 6.2 I can edit or delete records I entered by mistake. (US-26)
- 6.3 I can set simple reminders to drink water, to log meals and to tick off my daily supplements. (US-27)
- 6.4 I can choose the units for glucose, weight and water. (US-28, Should)
- 6.5 I am told clearly that the app is a personal tracking tool, not medical advice. (US-29, Should)

**Acceptance criteria:**
- Every function has numbered acceptance criteria in `EPICS_AND_USER_STORIES.md` (`AC-<story>.<n>`, written as Given / When / Then).
- DESIGN §17.3 maps each criterion to its automated test or manual check.
- Together they are the test plan used to check the finished app (step 5 below).

### How this document is used (the course workflow)

| Step | Who | What | Status |
|---|---|---|---|
| 1 | **Owner** | Writes and approves this spec and its criteria, including the answered questions and what is out of scope. | ✅ Drafted with AI help and approved by the owner. |
| 2 | Agent | Proposes `DESIGN.md` (data model, API, structure), with no code yet. | ✅ Done. |
| 3 | **Owner** | Reads and approves the design. This is the cheap moment to fix things: changing a sentence is easier than changing code. | ✅ Approved by the owner. |
| 4 | Agent | Implements according to spec and design, one step per run: `/implement DESIGN.md <step>` (DESIGN §18). | ⏳ In progress (DESIGN §18 shows which steps are done). |
| 5 | **Owner** | Checks the result against the acceptance criteria and the manual checks (`docs/MANUAL_CHECKS.md`). | After each step. |

---

## 1. Introduction and project purpose

Integrated Health Tracker is a personal iPhone application. It brings **historical glucose readings** (from a Dexcom G6, via Apple Health) and **manually recorded health and lifestyle information** together in one place.

The central feature is a **daily dashboard with a unified chronological timeline**. On it, glucose history, meals and nutrition, insulin events, exercise, water, sleep, body weight and supplements are shown in the context of the same day.

The app is for personal tracking, organisation and historical review. It is **not** a medical device, does not provide real-time monitoring and does not give medical advice.

## 2. Problem statement

People who monitor glucose and track their lifestyle use several separate applications: a CGM app, a nutrition app, fitness apps and other tools. The result is fragmented information, inconvenient historical review and limited ability to look at different activities together. This app centralises that information in one interface organised around the day.

## 3. Target users

| User | Description |
|---|---|
| **Primary user (MVP)** | One individual (the project owner). Uses a Dexcom G6 and an iPhone 16 Pro, and wants to review glucose history alongside nutrition, insulin, exercise, hydration, sleep, weight and supplements. |
| **Future users (not MVP)** | Other individuals using CGM who want a unified personal overview. |

There is one user per installation, with no login, accounts or sharing.

## 4. Scope and non-goals

### 4.1 In scope (MVP)

1. Daily dashboard and chronological timeline.
2. Historical glucose import and visualisation ⚠.
3. Manual meal and nutrition logging (calories, macronutrients, selected micronutrients).
4. Saved meals and personal nutrition targets.
5. Manual logging of insulin events, exercise, water, sleep, body weight and supplements.
6. Daily, weekly and monthly summaries.
7. Basic water, meal-logging and daily-check reminders.
8. Persistent storage.
9. Its own app icon (§6.8).

### 4.2 Non-goals (the MVP shall NOT)

- Replace the Dexcom application, or provide real-time glucose monitoring or glucose alerts.
- Recommend insulin doses or make treatment decisions.
- Diagnose conditions, provide medical advice, predict glucose levels or provide automated medical interpretation.
- Provide AI-based health recommendations.
- Include food photo recognition, barcode scanning or a comprehensive food database.
- Automatically import every possible health activity (workouts, sleep etc. are logged manually).
- Support multiple user accounts or social features.
- Provide advanced workout planning.

### 4.3 Future extensions (outside MVP)

These come from `project.md`: food database integration, automatic activity and sleep import, data export and more advanced historical analysis.

**Common-foods list** *(requested by the owner; not designed or approved for building yet)*: a short list built into the app (for example a banana, an apple, an orange, 5 % fat ground beef, 100 g potatoes, 100 g rice) with their nutrition filled in, plus foods the user adds themselves. A meal could then hold several of them. The built-in values must come from a published source that is free to use, never guessed. Amounts are entered **in grams**, not in servings *(owner, 2026-12-21)*: the list holds the values per 100 g, and the app multiplies.

**The "no medical features" rule may be revisited** *(noted by the owner on 2026-12-15; not decided)*: in the future the owner may reconsider some of the excluded features (dose suggestions, predictions, alerts, diagnoses or interpretations, §4.2). **Until the owner changes this spec, the rule stays in force in full**, and agents keep following it (`CLAUDE.md`, R-01, R-02, the forbidden-terms test). Changing it would be a spec change touching §4.2, FR-23, FR-35, FR-46, NFR-10, INITIATIVE success criterion 10, DESIGN §17.5 – §17.6 and `CLAUDE.md`, and it would need its own safety review first. *(Owner, 2026-12-21)*: the app is made for one person, who decides what they take. If the app ever shows data to help with lifestyle decisions, it is only a suggestion, never medical advice.

---

## 5. Functional requirements

Each requirement has a unique ID, a priority (M = Must, S = Should, C = Could) and the user story it traces to. Detailed acceptance criteria live in [`EPICS_AND_USER_STORIES.md`](EPICS_AND_USER_STORIES.md).

### 5.1 Daily dashboard and timeline (EPIC-01)

| ID | Requirement | Pri. | Story |
|---|---|---|---|
| FR-01 | The app shall open on the dashboard showing **today's** timeline. | M | US-01 |
| FR-02 | The timeline shall list all records for the selected day in ascending time order. Records with identical times shall appear in the order they were created. | M | US-01 |
| FR-03 | Each timeline item shall show its record type, local time and type-specific key information (see §6.1). | M | US-01 |
| FR-04 | The user shall be able to go to the previous day or the next day, pick any date, and return to today in one action. | M | US-01 |
| FR-05 | Imported glucose data shall be visually distinguishable from manually entered records. | M | US-01, US-07 |
| FR-06 | A day with no records shall show an empty-state message and an option to add an entry. | M | US-01 |
| FR-07 | The dashboard shall show a daily overview: calorie and macronutrient totals against targets; water total against target; glucose last-update status ⚠. It shall refresh immediately after any record change. | M | US-02 |
| FR-08 | The dashboard shall provide one always-visible "add" control for every manual record type. The new record's date shall default to the selected day. For today, the time shall default to now; for other days, the user shall confirm the time. | M | US-03 |
| FR-09 | Selecting a timeline item shall open its detail view. Manual records offer edit and delete from there (see FR-53, FR-54). | M | US-01, US-26 |
| FR-10 | The user should be able to show or hide record types on the timeline. Hiding a type never deletes data, and an active filter is clearly indicated. | C | US-04 |

### 5.2 Glucose history and Apple Health integration (EPIC-02) ⚠

All requirements in this section use Apple Health (see §13.1).

| ID | Requirement | Pri. | Story |
|---|---|---|---|
| FR-11 | Before requesting Health permission, the app shall show a plain-language explanation: it reads blood glucose only, why it does so, and that it is read-only. The user may skip this, and the rest of the app works without glucose data. | M | US-05 |
| FR-12 | The app shall request **read-only** access to blood-glucose data and shall never write to Apple Health *(proposed)*. | M | US-05 |
| FR-13 | After access is granted, the app shall import available readings for an initial history period of 90 days *(adopted default, OQ-7)*. | M | US-06 |
| FR-14 | Each imported reading shall be stored with its value, unit, timestamp, source name and a stable source identifier. | M | US-06 |
| FR-15 | Repeated imports shall never create duplicate readings. | M | US-06 |
| FR-16 | The app shall check for new readings when it is opened or returns to the foreground, and when the user requests a manual refresh. | M | US-07 |
| FR-17 | The app shall display (a) the time of the last successful import and (b) the timestamp of the newest reading. It shall also state that Dexcom data in Apple Health may be delayed by up to three hours. | M | US-07 |
| FR-18 | Periods without readings shall be shown as gaps. If no data is found at all, the app shall show a neutral message that covers both "no data" and "access not granted". | M | US-07 |
| FR-19 | For the selected day, the app shall show a glucose graph (local midnight to midnight). The user can identify individual readings' values and times, and gaps appear as breaks in the line. | M | US-08 |
| FR-20 | The dashboard shall show the day's glucose as a graph above the timeline, so it can be viewed in the context of that day's records. Individual readings are shown on tap, not as separate timeline rows *(decided, OQ-12)*. | M | US-01, US-08 |
| FR-21 | The user should be able to view glucose readings over a week or a month and open a day from that view. | S | US-09 |
| FR-22 | Imported glucose readings shall not be editable or deletable in the app. | M | US-06, US-26 |
| FR-23 | The app shall not show glucose predictions, trend arrows, alerts, classifications or medical interpretations. | M | US-08 |

### 5.3 Nutrition tracking (EPIC-03)

| ID | Requirement | Pri. | Story |
|---|---|---|---|
| FR-24 | The user shall be able to create a meal with a date/time, an optional meal type (breakfast, lunch, dinner, snack), a name (required) and its nutrition values, entered directly on the meal form *(simple meals, owner decision)*. | M | US-10 |
| FR-25 | A meal's calories, protein, carbohydrates and fat are each optional. An empty value means "not recorded" and is never treated as zero. A meal saved earlier with several food items keeps them, and they can still be edited: each item has a name (required), a quantity with unit (required) and its own values. Entered values must pass the calorie check (§6.3). | M | US-10 |
| FR-26 | Each food item may record the selected micronutrients (all optional). List *(decided, OQ-9)*: fibre, sodium, potassium, calcium, magnesium, iron, and vitamins A, C, D, E, K, B6, B12 and folate (units in §9.3). | M | US-10 |
| FR-27 | A meal shall show the totals of its items. Where some items lack a value, the total shall indicate that it is incomplete. | M | US-10 |
| FR-28 | The user shall be able to save a meal (new or already logged) as a named saved meal. A saved meal may contain a single food item, which covers "saved food presets". | M | US-11 |
| FR-29 | Logging from a saved meal shall copy its items and values into a new meal. The user may adjust quantities or servings before saving. Later edits to the saved meal shall not change meals already logged. | M | US-11 |
| FR-30 | The user shall be able to rename, edit and delete saved meals. Deleting one does not affect logged meals. | M | US-11 |
| FR-31 | The user shall be able to set, change or clear optional daily targets for calories, protein, carbohydrates, fat and each selected micronutrient. The app shall not suggest target values. | M | US-12 |
| FR-32 | For the selected day, the app shall show nutrition totals (from meals and, for micronutrients, logged supplements, §6.9) and, where a target exists, the target, the amount consumed and the amount remaining or exceeded. | M | US-13 |
| FR-33 | A target change shall apply from the day it is made. Past days shall keep the target in effect on that day *(decided, OQ-18)*. | M | US-12 |

### 5.4 Lifestyle and health logging (EPIC-04)

| ID | Requirement | Pri. | Story |
|---|---|---|---|
| FR-34 | The user shall be able to log an insulin event: amount in units (> 0, decimals allowed), date/time, optional insulin type/name and optional notes. | M | US-14 |
| FR-35 | The app shall never suggest, calculate, pre-fill or comment on insulin amounts. | M | US-14 |
| FR-36 | The user shall be able to log exercise: activity type (gym/strength, cardio, walking, other), optional custom name, start date/time, duration in minutes, optional intensity (low/moderate/high) and optional notes. | M | US-15 |
| FR-37 | The user shall be able to log water: an amount with time, via quick-add buttons (250 ml and 500 ml) or a custom amount. | M | US-16 |
| FR-38 | The user shall be able to set, change or clear a daily water target. The app shall show the day's total and progress toward it. | M | US-16 |
| FR-39 | The user shall be able to log sleep with a start and end date/time. The app calculates duration. A sleep record belongs to the day of its **end** time *(decided, OQ-13)*. | M | US-17 |
| FR-40 | The user shall be able to log body weight: a value in the chosen unit, date/time and optional notes. The user can view a list of past weights, newest first. | M | US-18 |
| FR-41 | The app could show a chart of weight records over a selectable period, showing recorded values only. | C | US-19 |
| FR-42 | The user shall be able to log a supplement: name (required), optional amount with unit, date/time and optional notes. The app shall not recommend supplements or amounts. | M | US-20 |
| FR-43 | The user should be able to keep a list of saved supplements and log one quickly by the number of pieces taken. The list starts with the starter list of §6.9 and may hold the selected micronutrients (FR-26) of one piece. Edits to the list do not change past records. An entry may have a **daily check**: today's dashboard shows it with a tick box, and ticking it logs it (§6.9). | S | US-21 |

### 5.5 Summaries and reports (EPIC-05)

| ID | Requirement | Pri. | Story |
|---|---|---|---|
| FR-44 | The app shall provide weekly summaries (Monday–Sunday, OQ-14) and calendar-month summaries, with navigation to the previous/next period. Each shows: average daily calories and macronutrients; average daily water; number of exercise sessions and total minutes; average sleep duration; first and last weight in the period; and number of supplement records. Averages count only days with data for that measure, and show "n of N days". | M | US-22 |
| FR-45 | Summaries should include glucose statistics for the period: number of readings, average, minimum, maximum and number of days with readings ⚠. | S | US-23 |
| FR-46 | Summaries shall be descriptive only, with no medical conclusions, scores, classifications or recommendations. | M | US-22, US-23 |
| FR-47 | Selecting a day within a summary could open that day's timeline. | C | US-24 |

### 5.6 Reminders, settings and persistence (EPIC-06)

| ID | Requirement | Pri. | Story |
|---|---|---|---|
| FR-48 | The user shall be able to configure (a) water reminders: on/off, repeat interval and active hours; (b) meal-logging reminders: on/off and one or more fixed daily times; and (c) a daily-check reminder: on/off and one time, sent only on days when a daily check is not ticked yet (Should). | M | US-27 |
| FR-49 | Notification permission shall be requested only when the user first enables a reminder. If permission is denied, the app shall explain how to enable it in iOS Settings. | M | US-27 |
| FR-50 | Reminder text shall be generic and contain no health data. One exception, decided by the owner: the daily-check reminder may name the supplement. There shall be no glucose-related notifications. | M | US-27 |
| FR-51 | All manual records, saved meals, saved supplements, targets, reminder settings, other settings and imported glucose readings shall persist across app close, force-quit and phone restart. | M | US-25 |
| FR-52 | The app shall confirm a save only after successful storage. On failure, it shall show an error and keep the entered data in the form. | M | US-25 |
| FR-53 | The user shall be able to edit any manual record. All totals, overviews and summaries shall reflect the change immediately. | M | US-26 |
| FR-54 | The user shall be able to delete any manual record after confirmation. All totals, overviews and summaries shall reflect the change immediately. | M | US-26 |
| FR-55 | The user should be able to choose units: glucose (mg/dL or mmol/L), weight (kg or lb) and water (ml or fl oz). Changing a unit changes only how values are displayed, never the stored data. | S | US-28 |
| FR-56 | On first launch, and permanently in Settings, the app should show a short statement that it is a personal tracking tool, does not provide medical advice and does not replace the Dexcom app *(proposed; supports the non-goals)*. | S | US-29 |

---

## 6. Detailed feature descriptions

### 6.1 Timeline item content

| Record type | Timeline shows | Positioned at |
|---|---|---|
| Glucose ⚠ | Graph for the day; individual reading value + time on selection; "imported" marker | Reading time |
| Meal | Meal type/name, total kcal, carbs/protein/fat | Meal time |
| Insulin | Amount (units), insulin type/name if given | Event time |
| Exercise | Activity type/name, duration | Start time |
| Water | Amount | Entry time |
| Sleep | Start–end and duration | Wake (end) time, on the wake-up day *(decided, OQ-13)* |
| Weight | Value + unit | Measurement time |
| Supplement | Name, amount if given | Entry time |

### 6.2 Dashboard overview

The overview is a compact summary at the top of the dashboard for the selected day. It shows:

- kcal, protein, carbs and fat against targets;
- water against its target;
- glucose status ("Last updated 14:05 · newest reading 11:02" or "No glucose data available") ⚠.

It also serves as the **daily summary** required by the source documents.

### 6.3 Nutrition model

- **Simple meals** *(owner decision)*: a new meal is a name (required), an optional meal type, a time and the nutrition values, all on one form. The user is not asked for a food name, quantity or unit.
  - It is stored as **one food item** (the meal's name, quantity 1, unit "serving"), so the database does not change.
  - A meal or saved meal with one food item uses the same form. Its stored quantity and unit are kept. The name field shows the meal's name, or the food's name if the meal has none; saving writes it to both. If an older meal's name and food name differ and the name field is left unchanged, both are kept.
  - The detail view does not show a food list for the food item stored this way (one item named like the meal, quantity 1, unit "serving"). Any other food list is shown.
  - A meal or saved meal with **two or more** food items (saved earlier) keeps its list of foods.
- **Meal** → one or more **food items**. Each item has quantity + unit and its own nutrient values.
- **Calorie check** *(owner decision)*, so that values cannot contradict each other. Protein and carbohydrates count 4 kcal per gram and fat 9. The margin is 20 kcal or 10 % of the entered calories, whichever is more. The check runs only when calories are entered:
  1. The protein, carbs and fat that are filled in may not add up to more than the calories plus the margin.
  2. When all three are filled in, the calories may not be more than what they add up to (plus 2 kcal per gram of fibre, if entered) plus the margin.
  - It applies to every food item, simple meal and saved meal, and to the daily targets. With a saved meal, the values of one serving are checked, before servings are applied. Records saved before this rule are not changed; they are checked when next saved.
- **Totals:** meal total = sum of its items; daily total = sum of all meals that day, plus the micronutrients of that day's supplements (§6.9).
- **No food database.** Values are typed in or copied from a saved meal.
- **Saved meals** are templates. Logging one creates an independent copy (a "snapshot"). This keeps history accurate when a saved meal is later edited.
- **Servings:** when logging from a saved meal, the user may enter a multiplier (e.g., 1.5 servings), which scales all quantities and nutrient values *(proposed)*. On the simple form, the fields show one serving, and what is saved is the fields × servings.

### 6.4 Targets

- Nutrition targets: calories, protein, carbs, fat and selected micronutrients. Water target: one daily amount.
- All targets are optional and user-defined. The app never proposes values.
- Targets are **dated** *(decided, OQ-18)*: each change records the date it takes effect. This way a past day is always compared with the target that applied then.

### 6.5 Glucose ⚠

- **Source:** Dexcom G6 → Apple Health → app. The app does not talk to Dexcom directly.
- **Read-only**, and **historical only**, with a delay of up to about 3 hours.
- Readings are stored locally after import so that they persist and can be shown offline.
- Displayed in the user's chosen unit. Conversion: mmol/L = mg/dL ÷ 18.016 (rounded to 1 decimal place for display) *(proposed)*.

### 6.6 Summaries

These are weekly and monthly descriptive statistics only (see FR-44, FR-45). Days with no data for a measure are excluded from that measure's average, and the coverage is shown.

### 6.7 Reminders

These are local notifications scheduled on the phone. No server is involved, and they work with the app closed. Only three kinds exist: water, meal logging and the daily check (§6.9).

### 6.8 App icon *(owner decision, 2026-12-20)*

The app has its own icon instead of Flutter's placeholder logo. The design is the **"day window"**: a round window onto one day, inside a thin ring that stands for the day.
- In the window: a light sky above darker hills. The edge of the hills is a smooth curve, like the glucose graph, with three white dots along it for logged entries.
- **Colours come from the app's own colour scheme** (the main colour as the background, the glucose graph's colour for the hills, lighter tints for the sky and the ring), so a change of the app's colours changes the icon too.
- It is readable at home-screen size, has no text, and has no medical symbols: no hearts, crosses, warning signs or red.
- The exact drawing is in DESIGN §4.1.

### 6.9 Saved supplements *(owner decision, 2026-12-21)*

- **Counted by the piece.** One entry of the list describes **one** tablet or capsule. When logging, the user enters how many were taken, for example 2 tablets of a multivitamin. The manufacturer's suggested serving is not used and not shown.
- **Starter list.** The list is not empty at first: it holds seven products chosen by the owner, one piece each (creatine without an amount). The exact list, with label values, is in DESIGN §6.8. The entries behave like any other: the user can edit and delete them, and add new ones (for example after changing brand). A deleted entry never comes back by itself.
- **Micronutrients.** An entry may hold the amounts of the selected micronutrients (FR-26) in one piece, as printed on the label. A supplement logged from it adds amount × value to the day's micronutrient totals. Calories and macronutrients are not affected. Ingredients that are not among the selected micronutrients (for example zinc or omega-3) are not counted.
- **Daily check** *(for something taken once a day, such as creatine)*. Each entry has a switch "Daily check". It is on for creatine at first and off for the others.
  - Today's dashboard shows every entry with the switch on, with a tick box and no amount. Ticking it logs the supplement now, with its usual amount if it has one. Unticking deletes that record, after the usual confirmation.
  - The box is ticked when today has a supplement record with that name, however it was logged.
  - One optional reminder a day, at a time the user picks, asks "Did you take your Creatine today?". With several entries still open it asks "Did you take your supplements today?". Nothing comes once everything is ticked.
  - The reminder is planned 7 days ahead and renewed whenever the app is opened. If the app stays closed for longer, it stops until the next opening. The Reminders screen says so.
- **Not a recommendation.** The list says what a piece contains, never how many to take or when.

---

## 7. User stories and acceptance criteria

The authoritative, complete list of user stories with full acceptance criteria and dependencies is in [`EPICS_AND_USER_STORIES.md`](EPICS_AND_USER_STORIES.md). It is not copied here, so there is only one place to update. Summary:

| ID | Title | Epic | Priority | Key acceptance points |
|---|---|---|---|---|
| US-01 | View a day's timeline | EPIC-01 | Must | Today by default; chronological; key info per item; date navigation; empty state |
| US-02 | Daily overview on dashboard | EPIC-01 | Must | Nutrition and water vs targets; glucose freshness; live updates |
| US-03 | Add an entry from the dashboard | EPIC-01 | Must | One add control; defaults to selected day; appears in place after saving |
| US-04 | Filter timeline by type | EPIC-01 | Could | Toggle types; no data loss; filter indicated |
| US-05 | Allow glucose read access ⚠ | EPIC-02 | Must | Explanation first; read-only; skippable |
| US-06 | Import glucose history ⚠ | EPIC-02 | Must | Initial period; no duplicates; persists; not editable |
| US-07 | Glucose freshness and gaps ⚠ | EPIC-02 | Must | Last import + newest reading; delay note (up to 3 hours); gaps shown |
| US-08 | Daily glucose graph ⚠ | EPIC-02 | Must | Midnight–midnight; individual readings; chosen unit; no predictions |
| US-09 | Multi-day glucose history ⚠ | EPIC-02 | Should | Week/month range; open a day |
| US-10 | Log a meal | EPIC-03 | Must | Name and nutrition on one form (simple meal); optional micros; empty ≠ zero; calorie check |
| US-11 | Save and reuse meals | EPIC-03 | Must | Save, adjust, snapshot copy, manage |
| US-12 | Set nutrition targets | EPIC-03 | Must | Optional; dated; no suggestions |
| US-13 | Review nutrition vs targets | EPIC-03 | Must | Totals exact; remaining/exceeded; live updates |
| US-14 | Log insulin event | EPIC-04 | Must | Units > 0; never suggests doses |
| US-15 | Log exercise | EPIC-04 | Must | Type, start, duration |
| US-16 | Log water + target | EPIC-04 | Must | Quick-add; daily total vs target |
| US-17 | Log sleep | EPIC-04 | Must | Start/end; duration; wake-day attribution |
| US-18 | Log weight | EPIC-04 | Must | Value + unit; history list |
| US-19 | Weight trend chart | EPIC-04 | Could | Recorded values only |
| US-20 | Log supplements | EPIC-04 | Must | Name, optional amount; no recommendations |
| US-21 | Saved supplements | EPIC-04 | Should | Starter list; log by the piece; daily check; nutrients count toward the day; edits don't affect history |
| US-22 | Weekly/monthly summaries | EPIC-05 | Must | Defined metrics; coverage shown; descriptive |
| US-23 | Glucose in summaries ⚠ | EPIC-05 | Should | Count/avg/min/max; no interpretation |
| US-24 | Open day from summary | EPIC-05 | Could | Navigates to timeline |
| US-25 | Records persist | EPIC-06 | Must | Survive restart; confirmed saves; no silent loss |
| US-26 | Edit/delete records | EPIC-06 | Must | Edit; delete with confirmation; totals update |
| US-27 | Water, meal and daily-check reminders | EPIC-06 | Must | Configurable; permission on demand; generic text (the daily check may name the supplement) |
| US-28 | Measurement units | EPIC-06 | Should | Glucose, weight, water units; display-only conversion |
| US-29 | Not-medical-advice statement | EPIC-06 | Should | Welcome screen until acknowledged; About; no medical terms |

---

## 8. Main user workflows

**W-1 First launch**

1. The app shows the short statement about personal tracking and no medical advice (FR-56).
2. The app optionally offers to connect Apple Health for glucose, with an explanation (FR-11). The user may skip.
3. Targets and units are set later, whenever the user wants, in Settings (defaults: no targets, mg/dL, kg, ml).
4. The dashboard opens on today.

**W-2 Log a meal from a saved meal**

1. Dashboard → Add → Meal → choose saved meal.
2. Adjust servings/quantities if needed → Save.
3. The meal appears in the timeline, and the overview totals update.

**W-3 Log a new meal manually**

1. Dashboard → Add → Meal → set time and type.
2. Enter the meal's name and its nutrition values (all optional) → Save.
3. Optionally choose "Save as saved meal".

**W-4 Quick water log**

1. Dashboard → Add → Water → tap a quick amount.
2. The entry is saved, and the water total and progress update.

**W-5 Review a past day**

1. Dashboard → previous day / date picker.
2. Review the timeline, the glucose graph ⚠ and the overview.
3. Tap an item to see its details, and edit or delete if needed.

**W-6 Glucose refresh ⚠**

1. The app is opened or brought to the foreground; the app fetches new readings from Apple Health.
2. Freshness information updates. On failure, a message is shown and existing data is kept.

**W-7 Weekly/monthly review**

1. Summaries tab → choose Week or Month → navigate between periods.
2. Optionally tap a day to open its timeline (FR-47).

**W-8 Configure reminders**

1. Settings → Reminders → enable water and/or meal reminders and set times.
2. iOS notification permission is requested the first time.

---

## 9. Data requirements

### 9.1 Common fields (all manual records)

| Field | Required | Notes |
|---|---|---|
| Unique ID | Yes | Generated by the app. |
| Event date/time | Yes | The moment the event happened (start time for exercise and sleep). |
| Time zone | Yes | The time zone in which the event was recorded, so days stay correct when travelling. |
| Created at / updated at | Yes | For ordering and troubleshooting. |
| Source | Yes | `manual` or `apple_health` — supports FR-05. |
| Notes | No | Free text, maximum 500 characters *(proposed)*. |

### 9.2 Record-specific data

| Record | Fields |
|---|---|
| Glucose reading ⚠ | value, unit, timestamp, source name, source identifier (for de-duplication) |
| Meal | meal type (optional), name (required for simple meals), food items |
| Food item | name, quantity, quantity unit, kcal, protein g, carbs g, fat g, micronutrients (optional) |
| Saved meal | name, food items (same structure) |
| Insulin event | amount (units), insulin type/name (optional) |
| Exercise | activity type, custom name (optional), duration (min), intensity (optional) |
| Water | amount |
| Sleep | start, end (duration derived) |
| Weight | value |
| Supplement | name, amount (optional), amount unit (optional), micronutrients per piece (optional, from the saved supplement) |
| Saved supplement | name, usual amount and unit, micronutrients per piece (optional), daily check on/off |
| Nutrition targets | per nutrient (optional), effective-from date |
| Water target | amount, effective-from date |
| Reminder settings | type, enabled, times/interval, active hours |
| User settings | units, Apple Health connection state, last glucose import time, first-launch acknowledgement |

### 9.3 Units *(glucose default decided, OQ-10; the others adopted defaults)*

Exact conversion factors and display rounding are in DESIGN §6.5.

| Measure | Stored as | Display options |
|---|---|---|
| Glucose | mg/dL | **mg/dL (default, matches the owner's Dexcom app)**, mmol/L |
| Weight | kg | kg, lb |
| Water | ml | ml, fl oz |
| Macronutrients | grams | grams |
| Energy | kcal | kcal |
| Fibre | g | g |
| Sodium, potassium, calcium, magnesium, iron | mg | mg |
| Vitamins C, E, B6 | mg | mg |
| Vitamins A, D, K, B12, folate | µg | µg *(labels sometimes give vitamin D in IU: 1 µg = 40 IU; the user converts when entering)* |
| Insulin | units | units |
| Food quantity | free unit chosen by user (g, ml, piece, cup, serving…) | as entered |

### 9.4 Data volume (for planning)

A CGM produces a reading about every 5 minutes, which is around 288 readings per day and around 105,000 per year ⚠. Manual records are expected to number tens per day.

---

## 10. Input validation and error handling

### 10.1 Validation rules *(the numeric limits are adopted plausibility bounds)*

These messages are exact. They live in `lib/strings.dart`, and widget tests check them.

| Field | Rule | Message |
|---|---|---|
| Any required name field | Must not be empty after trimming | "Please enter a name." |
| Other required fields (quantity, unit, amount, time) | Must not be empty | "This field is required." |
| Event date/time (sleep: the end) | Not more than 5 minutes in the future | "Time can't be in the future." |
| Event time on a day other than today | Must be set or confirmed by the user before saving | "Please confirm the time." |
| Numeric fields | Numbers only (`.` or `,` as decimal separator); no negatives | "Enter a number of 0 or more." |
| Insulin amount | > 0 and ≤ 100 units | "Enter an amount between 0 and 100 units." |
| Food item quantity | > 0 | "Enter a quantity greater than 0." |
| Food item kcal | 0 – 5,000 per item | "Enter a value between 0 and 5,000 kcal." |
| Macros per item | 0 – 1,000 g | "Enter a value between 0 and 1,000 g." |
| Calorie check, rule 1 (§6.3), shown next to the calories | Protein, carbs and fat not above calories + margin | "Protein, carbs and fat add up to about {sum} kcal, which is more than the calories." |
| Calorie check, rule 2 (§6.3), shown next to the calories | With all three filled in, calories not above their sum + margin | "The calories are much higher than the other values add up to (about {sum} kcal)." |
| Meal | At least one food item | "Add at least one food item." |
| Supplement amount, when the record has micronutrient values (§6.9) | Must not be empty | "This field is required." |
| Saved supplement unit, when micronutrient values are filled in (§6.9) | Must not be empty | "This field is required." |
| Saved supplement usual amount, when the daily check is on and micronutrient values are filled in (§6.9) | Must not be empty | "This field is required." |
| Servings (saved meal) | > 0 and ≤ 10 | "Enter servings between 0 and 10." |
| Water per entry | > 0 and ≤ 5,000 ml (converted from fl oz if needed) | "Enter an amount between 0 and 5,000 ml." |
| Exercise duration | 1 – 600 min | "Enter a duration between 1 and 600 minutes." |
| Sleep | End after start | "Wake time must be after sleep time." |
| Sleep | Duration ≤ 24 h | "Sleep can't be longer than 24 hours." |
| Sleep | Must not overlap another sleep record | "This overlaps another sleep record." |
| Weight | 20 – 400 kg (checked after converting from lb) | "Enter a weight between 20 and 400 kg." (in lb: "between 44.1 and 881.8 lb") |
| Targets | > 0 if set; empty means "no target" | "Enter a number greater than 0." |
| Water reminder hours | Start before end | "The start time must be before the end time." |
| Meal reminder times | 1 – 6 times, no duplicates | "Add between 1 and 6 different times." |
| Names | Trimmed; ≤ 100 characters | "Keep it under 100 characters." |
| Units (quantity, supplement) | ≤ 20 characters | "Keep it under 20 characters." |
| Notes | Trimmed; ≤ 500 characters | "Keep notes under 500 characters." |

**When editing a saved record** *(owner decision)*:
- Its saved time counts as already confirmed, so changing only the date to another day does not ask "Please confirm the time."
- A date and time left unchanged is not checked against the future, so the record can still be corrected after travelling to an earlier time zone. A changed time is checked as usual.

Validation messages shall appear next to the field. The Save button shall not succeed while errors remain. Validation shall never block a value just because it is medically unusual. The limits only catch typing mistakes, and the app does not judge whether a value is "healthy".

### 10.2 Error handling

| Situation | Required behaviour |
|---|---|
| Storage write fails | "Couldn't save. Please try again." The form stays open with its data intact (FR-52). |
| Storage read fails on launch | "Couldn't open your data." with a **Try again** button. The app must not overwrite or reset existing data. |
| Glucose import fails ⚠ | "Couldn't update glucose data. Your existing data is unchanged." |
| Apple Health unavailable / access not granted ⚠ | Neutral message (FR-18); the rest of the app works normally. |
| Glucose import partially fails ⚠ | Keep successfully imported readings; show the last successful import time; allow retry. |
| Notification permission denied | Reminder settings show that notifications are off, with instructions. |
| Deleting a record | Confirmation dialog before deletion: "Delete this entry?" / "This can't be undone." |
| Deleting a record fails | "Couldn't delete. Please try again." The record is kept. |

---

## 11. Data persistence requirements

- **NFR-linked:** see NFR-04 and NFR-05.
- Everything listed in FR-51 shall persist.
- Data shall be stored so that it survives app updates during development (re-installing a new build over an old one) *(inferred)*.
- **Storage technology:** an on-device SQLite database through the free `drift` package (DESIGN §9), tested on Windows and on the iPhone ([SPIKE-03](docs/spikes/SPIKE-03.md)).
- **Backup and data loss:** the owner accepts that data may be lost if the phone is lost or the app is deleted (OQ-6). Data export is a future extension and the recommended first improvement after the MVP.

## 12. Notification and reminder requirements

- Only **water**, **meal-logging** and **daily-check** reminders (FR-48).
- Local, on-device notifications. No server and no internet needed.
- Permission is requested on first use (FR-49).
- Generic text, with no health data on the lock screen, except the supplement's name in the daily-check reminder (FR-50).
- Reminders shall be rescheduled correctly after settings change, after the phone restarts and after time-zone changes *(inferred)*.
- No glucose alerts of any kind.
- **Platform constraint:** iOS limits how many local notifications one app can have scheduled at the same time (commonly cited as 64). Simple repeating reminders fit well within this. The design should use repeating schedules rather than pre-scheduling many individual notifications.

## 13. External integrations

### 13.1 Apple HealthKit ⚠

| Aspect | Specification |
|---|---|
| Purpose | Read historical blood-glucose readings that Dexcom G6 shares to Apple Health. |
| Data type | Blood glucose. Dexcom G6 readings are readable from it, with the source name `Dexcom G6` (SPIKE-01). |
| Access | Read-only, after explicit user authorisation. |
| Known limitation | Dexcom documents a delay of about 3 hours for Apple Health data (about 1 hour was seen in testing), so the app says the data may be delayed by **up to** 3 hours. |
| Privacy behaviour | iOS does not tell an app whether *read* permission was denied; it simply returns no data. The UI must therefore phrase "no data" messages neutrally (FR-18). |
| Not used for | Writing data, real-time display, workouts, sleep, weight or any other type in the MVP. |
| History available | At least 90 days; reading 90 days takes about 1 second. |
| **Status** | Tested on the owner's iPhone: works, with limitations ([`SPIKE-01`](docs/spikes/SPIKE-01.md), [`SPIKE-02`](docs/spikes/SPIKE-02.md)). |

### 13.2 Other platform services

- **iOS local notifications:** for reminders.
- No other external services, APIs or servers are required by this specification.

---

## 14. Non-functional requirements

| ID | Category | Requirement | Verification |
|---|---|---|---|
| NFR-01 | Platform | The app shall run on iPhone 16 Pro with the current iOS version at the time of development. Other devices are not required. | Install and run on the device. |
| NFR-02 | Offline | All manual logging, viewing and summaries shall work without an internet connection *(proposed)*. | Use in airplane mode. |
| NFR-03 | Performance | Opening a day's timeline (including ~288 glucose readings ⚠ and ~30 manual records) shall take under 2 seconds on the test device *(proposed target)*. | Timed manual test. |
| NFR-04 | Reliability | No saved record shall be lost through normal use, app close, force-quit, phone restart, installing a newer development build, or the weekly re-sign and reinstall required by free Apple ID signing (§16.3). | Persistence test script. |
| NFR-05 | Data integrity | Totals and summaries shall always equal the sum of the stored records they cover. | Compare with hand-calculated test data. |
| NFR-06 | Time handling | Each record shall keep the time zone it was recorded in. Day boundaries shall use local midnight. Daylight-saving transitions shall not shift or duplicate records. | Test across a DST change and a time-zone change. |
| NFR-07 | Usability | A common entry (water quick-add, saved meal, saved supplement) shall be loggable in under 30 seconds *(proposed)*. | Timed manual test. |
| NFR-08 | Accessibility | The app should support iOS Dynamic Type text sizes and VoiceOver labels, and shall not rely on colour alone to distinguish record types or imported data. | Manual check. |
| NFR-09 | Privacy | Health data shall not leave the device in the MVP (local storage decided, OQ-6). | Design review; no network calls carry health data. |
| NFR-10 | Safety | No screen or notification shall contain dose recommendations, predictions, diagnoses or medical interpretation. | Review checklist before release. |
| NFR-11 | Cost | The MVP shall cost nothing to build, run and install: no paid services, subscriptions, memberships or plans *(owner decision)*. | Owner review of every tool and service. |
| NFR-12 | Maintainability | Source code and documentation shall be kept in the GitHub repository and built incrementally in small, reviewable changes. | Repository history. |
| NFR-13 | Language | The UI shall be in English *(proposed — OQ-16)*. | Review. |
| NFR-14 | Identity | The app shall show its own icon (§6.8) on the home screen, not the Flutter placeholder. | Automated check of the icon files; look at the home screen. |

## 15. Privacy and security considerations

- **Sensitive data:** glucose, insulin, weight, sleep and nutrition are personal health information.
- **Minimum permissions:** HealthKit read-only for blood glucose only. Notification permission only when reminders are enabled.
- **Data stays on the device** in the MVP *(proposed)*. No analytics, advertising or third-party tracking SDKs.
- **Device protection:** rely on iOS data protection (data encrypted when the phone is locked). An in-app passcode/Face ID lock is **not** in the MVP (OQ-15).
- **Lock screen:** notifications contain no health data, except the supplement's name in the daily-check reminder (owner decision, FR-50).
- **Apple rules:** Apple's HealthKit and App Store guidelines restrict how health data may be used and stored. For example, it may not be used for advertising, and there are rules on storing health data in iCloud. The current wording must be checked before choosing any cloud storage or distribution route.
- **Repository hygiene:** no real health data, Apple certificates, signing keys or API keys may be committed to GitHub. Test data shall be synthetic.
- **Medical safety:** the app is a record-keeping tool (FR-35, FR-46, FR-56, NFR-10).

## 16. Technical constraints and assumptions

### 16.1 Confirmed

| Item | Status |
|---|---|
| Target platform | iOS (iPhone) |
| Test device | iPhone 16 Pro |
| Development computer | Windows PC |
| Source control | Git + GitHub (`ChristianBukai/integrated-health-tracker`) |
| AI coding agent | **Claude Code**, through the `/implement` pipeline (implementer → verifier, see `CLAUDE.md`). |
| **Framework** | **Flutter 3.47.9** (free, open source). FlutterFlow is ruled out: its free plan cannot download code or deploy an app. Exact versions: DESIGN §11.2. |
| **Storage** | Local SQLite database on the phone, through the free `drift` package (DESIGN §9). |
| Glucose source | Dexcom G6 → Apple Health → app (tested, SPIKE-01) |
| **Build and install** | GitHub Actions' free macOS runner builds the app; **Impactor** signs it with a separate free Apple ID and installs it from Windows (tested, SPIKE-02). |
| **Cost** | **Zero.** No paid services, subscriptions or memberships of any kind (owner decision). |
| **Distribution** | **Personal device only.** No App Store and no TestFlight (owner decision). |
| **Apple account** | Free Apple ID (no paid Apple Developer Program). |
| **Hardware** | No Mac available. Only the Windows PC and the iPhone 16 Pro. |

### 16.2 Tools that are not used

- **Sideloadly:** it installs the app but removes the HealthKit permission, so Apple Health stops working (SPIKE-02).
- **FlutterFlow:** its free plan cannot download code or deploy an app.

### 16.3 Constraints

- **iOS apps cannot be compiled on Windows, and there is no Mac.** Apple's build tools (Xcode) run only on macOS. The zero-cost route, tested in build steps 1 and 2, is:
  1. Write and test most of the app on Windows.
  2. Compile the iOS app on a free cloud macOS machine, with only a free placeholder ("ad-hoc") signature that carries the HealthKit permission (GitHub Actions; private repositories on the free plan get a limited monthly allowance, documented as 2,000 minutes with macOS counted ×10, so roughly 200 macOS minutes or about 10–20 builds a month. Check the current terms).
  3. Sign and install it from Windows with **Impactor**, a free sideloading tool, using a separate free Apple ID. (A build takes about 4 – 5 minutes; SPIKE-02.)
- **Free Apple ID signing limits:**
  - The installed app stops opening after **7 days** and must be re-signed and reinstalled.
  - Only a few sideloaded apps can be active at once, and new app IDs are rate-limited.
  - **Developer Mode** must be enabled on the iPhone.
- **HealthKit on a free account:** Apple's capability table lists HealthKit as available to free "Apple Developer" (Apple ID) accounts. Whether the sideloading tool keeps the HealthKit entitlement depends on the tool: Impactor 2.7.3 keeps it, Sideloadly v0.80 does not (SPIKE-02). Impactor's repository was archived on 2026-12-04, so it gets no more fixes.
- **Sideloading tools are third-party software** that sign in with an Apple ID. Mitigation, in use: a **separate Apple ID created only for signing**, never the main Apple ID, with the password typed into the tool by the owner.
- **HealthKit requires native configuration.** This means a special permission (an "entitlement") and permission text in the app's configuration, and it can only be tested on a physical iPhone. The simulator does not have the real Dexcom data. In a Flutter project these are plain text files that can be edited on Windows.
- **Dexcom delay** to Apple Health: documented by Dexcom as about 3 hours; about 1 hour was seen (SPIKE-01).

### 16.4 Assumptions

- A1. One user, one device. No sync between devices.
- A2. The owner continues to use Dexcom G6 with Apple Health sharing enabled.
- A3. The app is for personal use only and will never be published on the App Store *(confirmed by the owner)*.
- A4. Nutrition values are entered by the user (from packaging or other sources). Their accuracy is the user's responsibility.

## 17. Open questions and unresolved decisions

| ID | Question | Answer or adopted default | Blocks |
|---|---|---|---|
| OQ-1 | ~~What happens if HealthKit glucose import is not feasible?~~ | **No longer relevant:** it is feasible (SPIKE-01). | — |
| OQ-2 | ~~Can FlutterFlow support the native HealthKit integration?~~ | **Resolved:** FlutterFlow is ruled out by the zero-cost rule. The follow-up question (does a sideloaded Flutter build keep HealthKit?) is part of OQ-3. | — |
| OQ-3 | ~~How will the iOS app be built and installed from Windows? Does the sideloaded build keep HealthKit?~~ | **Answered by testing:** GitHub Actions free macOS build → install from Windows with **Impactor** and a separate free Apple ID; HealthKit is kept (§16.3, SPIKE-02). | — |
| OQ-4 | ~~Which Apple Developer account is needed?~~ | **Resolved:** free Apple ID only; ideally a separate one used just for signing. | — |
| OQ-5 | ~~Distribution: direct install, TestFlight or App Store?~~ | **Resolved:** sideloaded onto the owner's iPhone only. No App Store, no TestFlight. | — |
| OQ-6 | ~~Storage: local, cloud or both? Backup?~~ | **Decided:** local on-device storage only; backup risk accepted; data export after the MVP. Package: SQLite through `drift` (DESIGN §9.2). | — |
| OQ-7 | How far back should the initial glucose import go? | **Adopted default:** 90 days. The HealthKit test read 90 days in about 1 second, so it was kept. | — |
| OQ-8 | ~~How are duplicates prevented and deletions in Apple Health handled?~~ | **Decided (design):** a unique HealthKit sample identifier prevents duplicates. Deletions in Apple Health are not detected in the MVP (DESIGN §10.2). | — |
| OQ-9 | ~~Which micronutrients?~~ | **Decided:** fibre, sodium, potassium, calcium, magnesium, iron + vitamins A, C, D, E, K, B6, B12, folate. | — |
| OQ-10 | ~~Which units are default/supported?~~ | **Decided:** glucose default mg/dL. Other defaults as in §9.3 (proposed). | — |
| OQ-11 | ~~Saved foods vs saved meals: one concept or two?~~ | **Decided:** one concept, saved meals, which may contain a single food. | — |
| OQ-12 | ~~How do ~288 glucose readings/day appear in the timeline?~~ | **Decided:** day graph above the timeline; individual readings on tap. | — |
| OQ-13 | ~~Which day does overnight sleep belong to?~~ | **Decided:** the wake-up day. | — |
| OQ-14 | First day of the week for weekly summaries? | **Adopted default:** Monday. | — |
| OQ-15 | Is an in-app lock (Face ID/passcode) needed? | **Adopted default:** not in the MVP; rely on the iPhone lock. | — |
| OQ-16 | UI language(s)? | **Adopted default:** English only. | — |
| OQ-17 | Should the glucose graph show a user-defined reference range band? | **Adopted default:** no, to avoid any implied interpretation (AC-08.5). The owner may decide otherwise later. | — |
| OQ-18 | ~~Dated targets or a single current value?~~ | **Decided:** dated (FR-33). | — |
| OQ-19 | Product name: "Integrated Health Tracker" or "Integrated Health and Lifestyle Tracker"? | **Adopted default:** "Integrated Health Tracker" (used in most sources). | — |
| OQ-20 | ~~Is edit/delete of records in the MVP?~~ | **Decided:** yes. | — |

## 18. MVP success criteria

From `project.md`, each made testable:

| # | Criterion | Test | Related |
|---|---|---|---|
| SC-1 | The dashboard displays a chronological daily timeline. | A test day with one record of each type displays in correct order. | FR-01 – FR-06 |
| SC-2 | Meals, insulin events and lifestyle activities can be logged and reviewed. | Create, view, edit and delete each record type. | FR-24 – FR-43, FR-53, FR-54 |
| SC-3 | Nutrition totals and target progress are calculated correctly. | Totals match a hand-calculated test day exactly. | FR-27, FR-32, NFR-05 |
| SC-4 | Historical glucose readings can be imported and displayed. | Readings for a sample day match Apple Health. | FR-11 – FR-23 |
| SC-5 | Records remain after closing and reopening the app. | Force-quit and phone-restart test. | FR-51, NFR-04 |
| SC-6 | Basic reminders work as configured. | Reminders arrive at configured times with the app closed. | FR-48 – FR-50 |
| SC-7 | The app can be demonstrated on an iPhone. | Runs on the iPhone 16 Pro. | NFR-01 |

Proposed additional criteria (from `INITIATIVE.md`): logging under 30 seconds (NFR-07), 14 consecutive days of real use, and a non-goals compliance review (NFR-10).
