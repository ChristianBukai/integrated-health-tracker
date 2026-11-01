# Epics and User Stories — Integrated Health Tracker

> **Status:** DRAFT for project-owner review.
> **Parent initiative:** INIT-01 — One personal timeline for glucose history and daily lifestyle ([`INITIATIVE.md`](INITIATIVE.md)).
> **Sources of truth:** [`project.md`](project.md), [`project_context.md`](project_context.md). Items not stated there are marked *(inferred)* or *(proposed)*.

---

## 1. How to read this document

- **Epic** — a large functional area of the app (e.g., "Nutrition Tracking"). Each epic contributes to the initiative.
- **User story** — one thing a user needs, written as *"As a [user], I want [capability], so that [benefit]."* Stories describe **what** and **why**, not how it is built.
- **Acceptance criteria** — observable conditions that must be true for the story to be considered done. They are what you test against.
- **Priority (MoSCoW):**
  - **Must have** — the MVP is not complete without it.
  - **Should have** — important, but the MVP still works without it.
  - **Could have** — nice to have if time allows.
  - **Won't have (MVP)** — deliberately excluded from this version.
- **⚠ HealthKit-dependent** — the story can only be delivered if the HealthKit feasibility check (SPIKE-01) succeeds. Its priority is **conditional**.
- **"The user"** in every story means the single individual using the app on their own iPhone.

### Changes from the suggested epic structure

The six suggested functional areas were kept, with two adjustments:

1. **EPIC-02 is renamed "Glucose History and Apple Health Integration"** to make clear that glucose data comes *only* from Apple Health and depends on an unverified integration.
2. **EPIC-06 became "Reminders, Settings and Data Persistence".** Editing/deleting records and choosing measurement units apply to *every* record type, so they sit here instead of being repeated in each epic. Data persistence is both a user story (US-25) and a non-functional requirement in `SPEC.md`.

Technical investigation tasks are **not** user stories (a user does not "want" a feasibility study), so they are listed separately as **spikes** in section 3.

---

## 2. Epic overview

| Epic | Title | Stories | Contributes to initiative by… |
|---|---|---|---|
| EPIC-01 | Daily Dashboard and Timeline | US-01 – US-04 | Delivering the central, unifying daily view. |
| EPIC-02 | Glucose History and Apple Health Integration ⚠ | US-05 – US-09 | Bringing historical glucose into the same place as lifestyle data. |
| EPIC-03 | Nutrition Tracking | US-10 – US-13 | Recording meals, nutrients and progress toward nutrition targets. |
| EPIC-04 | Lifestyle and Health Logging | US-14 – US-21 | Recording insulin, exercise, water, sleep, weight and supplements. |
| EPIC-05 | Progress Summaries and Reports | US-22 – US-24 | Making weekly and monthly review easy. |
| EPIC-06 | Reminders, Settings and Data Persistence | US-25 – US-28 | Making logging reliable, correctable and habitual. |

---

## 3. Technical spikes (enablers)

A **spike** is a short, time-boxed investigation that answers a technical question before you commit to building on top of it. `project_context.md` says to "validate technical risks early", so these come first.

| ID | Spike | Question to answer | Blocks |
|---|---|---|---|
| SPIKE-01 | **HealthKit glucose feasibility** | Can a test app built on the candidate platform, running on the iPhone 16 Pro, request permission for and read Dexcom G6 blood-glucose samples from Apple Health? How far back does the history go? Is the ~3-hour delay as documented? Can Dexcom readings be told apart from other sources? | US-05 – US-09, US-23 |
| SPIKE-02 | **Platform and build pipeline** | Can the candidate platform (FlutterFlow) build, sign and install an iOS app with the HealthKit capability on the iPhone 16 Pro from a Windows PC? What Apple Developer account is needed? | All stories |
| SPIKE-03 | **Storage approach** | Which storage option meets the persistence, privacy and offline needs with the least complexity on the chosen platform? | US-25 and every logging story |

**Outcome of each spike:** a short written result (works / works with limitations / does not work) committed to the repository, plus an update to `SPEC.md` and `DESIGN.md`.

---

## 4. Epics and user stories

### EPIC-01 — Daily Dashboard and Timeline

| Field | Content |
|---|---|
| **Description** | The home screen of the app. Shows a selected day as one chronological timeline that combines glucose history with every type of manually logged record, plus an at-a-glance overview of the day. |
| **Objective** | Make a whole day reviewable in one place. This is the app's main differentiating feature and must not become a collection of unrelated tracking screens. |
| **User value** | The user no longer needs to switch between apps to understand what happened on a given day. |
| **Related stories** | US-01, US-02, US-03, US-04 |

---

#### US-01 — View a day's timeline

- **Epic:** EPIC-01
- **Priority:** Must have
- **Story:** As a user, I want to view my daily health and lifestyle events in chronological order, so that I can review my day in one place.
- **Description:** Includes every manual record type (meals, insulin, exercise, water, sleep, weight, supplements) and, if available, glucose readings.
- **Acceptance criteria:**
  1. When the app opens, the timeline shows **today** by default.
  2. Recorded events for the selected day are listed in chronological order (earliest first).
  3. Each event shows its type, its time and its key information (e.g., meal name and calories; insulin amount; exercise type and duration).
  4. The user can move to the previous day, the next day, or pick any date; and can return to today in one action.
  5. A day with no records shows a clear "nothing logged" message and a way to add an entry.
  6. Imported glucose information is visually distinguishable from manually entered records.
  7. Selecting an event opens its details.
- **Dependencies:** At least one logging story (US-10, US-14 – US-20). Glucose content depends on US-06.

#### US-02 — See a daily overview on the dashboard

- **Epic:** EPIC-01
- **Priority:** Must have
- **Story:** As a user, I want a short overview of the selected day at the top of the dashboard, so that I can see my progress without reading every entry.
- **Acceptance criteria:**
  1. The overview shows the day's total calories, protein, carbohydrates and fat, each against its target if a target is set.
  2. The overview shows the day's total water intake against the water target if one is set.
  3. The overview shows when glucose data was last updated, or that glucose data is unavailable. *(HealthKit-dependent part only.)*
  4. The overview updates immediately after a record is added, edited or deleted.
  5. The overview presents numbers neutrally (e.g., "1,650 / 2,000 kcal"), with no medical judgements.
- **Dependencies:** US-12, US-13, US-16; US-07 for the glucose line.

#### US-03 — Add an entry from the dashboard

- **Epic:** EPIC-01
- **Priority:** Must have
- **Story:** As a user, I want to start logging any type of entry directly from the dashboard, so that recording something takes as little effort as possible.
- **Acceptance criteria:**
  1. A single, always-visible "add" control lets the user choose an entry type (meal, insulin, exercise, water, sleep, weight, supplement).
  2. The new entry's date defaults to the day being viewed. For today, the time defaults to the current time; for another day, the user must set or confirm the time.
  3. After saving, the user returns to the timeline and the new entry is visible in its correct position.
  4. Cancelling discards the entry without saving anything.
- **Dependencies:** US-01.

#### US-04 — Filter the timeline by event type

- **Epic:** EPIC-01
- **Priority:** Could have
- **Story:** As a user, I want to show or hide certain types of events on the timeline, so that I can focus on what I'm reviewing (e.g., only meals and insulin).
- **Acceptance criteria:**
  1. The user can toggle visibility of each event type.
  2. Hidden types are not deleted and reappear when re-enabled.
  3. It is clearly visible when a filter is active.
- **Dependencies:** US-01.

---

### EPIC-02 — Glucose History and Apple Health Integration ⚠

| Field | Content |
|---|---|
| **Description** | Import historical Dexcom G6 glucose readings from Apple Health (HealthKit), store them, show them in the timeline and on graphs, and show clearly how up to date they are. Route: **Dexcom G6 → Apple Health / HealthKit → Integrated Health Tracker**. |
| **Objective** | Put historical glucose in the same daily context as lifestyle records **without** replacing Dexcom or attempting real-time monitoring. |
| **User value** | The user can review glucose history next to meals, insulin and exercise for the same day. |
| **Related stories** | US-05, US-06, US-07, US-08, US-09 |
| **Status** | **Conditional.** Every story in this epic depends on SPIKE-01 (and SPIKE-02). If the spike fails, the owner must decide on a fallback (see Open Questions in `SPEC.md`). |

> **Known limitation:** Dexcom documents a **three-hour delay** for data shared to Apple Health. The newest reading in the app will usually be about three hours old or more. This is expected behaviour, not a bug.

---

#### US-05 — Allow the app to read glucose from Apple Health ⚠

- **Epic:** EPIC-02
- **Priority:** Must have *(conditional on SPIKE-01)*
- **Story:** As a user, I want to give the app permission to read my glucose readings from Apple Health, so that my Dexcom history can appear alongside my other records.
- **Acceptance criteria:**
  1. Before the iOS permission prompt appears, the app explains in plain language what it will read (blood glucose only), why, and that it only reads data.
  2. The standard iOS Health permission prompt is shown for blood-glucose **read** access.
  3. The user can skip this step, and the rest of the app still works without glucose data.
  4. The user can find the connection status, and instructions for changing the permission in iOS Settings/Health, from the app's settings.
  5. The app never writes data to Apple Health.
- **Dependencies:** SPIKE-01, SPIKE-02.

#### US-06 — Import historical glucose readings ⚠

- **Epic:** EPIC-02
- **Priority:** Must have *(conditional on SPIKE-01)*
- **Story:** As a user, I want my historical glucose readings imported from Apple Health, so that I can review them without opening another app.
- **Acceptance criteria:**
  1. After permission is granted, the app imports available readings for an initial history period *(length to be decided — see SPEC open questions)*.
  2. Each imported reading keeps its original value, unit and timestamp.
  3. Importing the same period again never creates duplicate readings.
  4. Imported readings remain available in the app after it is closed and reopened.
  5. Imported readings cannot be edited in the app (they are a copy of the source data).
  6. If the import fails, the user sees a clear message and previously imported readings are unaffected.
- **Dependencies:** US-05, SPIKE-03.

#### US-07 — See how up to date glucose data is, and where it is missing ⚠

- **Epic:** EPIC-02
- **Priority:** Must have *(conditional on SPIKE-01)*
- **Story:** As a user, I want to see when glucose data was last updated and where readings are missing, so that I never mistake old or incomplete data for current data.
- **Acceptance criteria:**
  1. The app shows the time of the last successful import **and** the timestamp of the most recent reading.
  2. The app explains that Apple Health data from Dexcom is delayed by about three hours.
  3. New readings are fetched when the app is opened or brought to the foreground, and the user can trigger a refresh manually.
  4. Periods without readings are shown as gaps, not as invented or joined-up values.
  5. When no glucose data is found, the app shows a neutral message that covers both "no data yet" and "permission not granted" (iOS does not tell apps which one applies).
- **Dependencies:** US-06.

#### US-08 — View the day's glucose graph ⚠

- **Epic:** EPIC-02
- **Priority:** Must have *(conditional on SPIKE-01)*
- **Story:** As a user, I want to see the selected day's glucose readings on a graph aligned with my timeline, so that I can see glucose in the context of my meals, insulin and activities.
- **Acceptance criteria:**
  1. For the selected day, a graph shows glucose value over time (midnight to midnight, local time).
  2. The user can identify the value and time of an individual reading.
  3. Gaps in the data are visible as breaks in the line.
  4. The graph uses the user's chosen glucose unit (mg/dL or mmol/L).
  5. No predictions, trend arrows, alerts or medical interpretations are shown.
- **Dependencies:** US-06; US-28 for units.

#### US-09 — View glucose history over several days ⚠

- **Epic:** EPIC-02
- **Priority:** Should have *(conditional on SPIKE-01)*
- **Story:** As a user, I want to view glucose history over a week or a month, so that I can review it over longer periods.
- **Acceptance criteria:**
  1. The user can choose a week or month range and see glucose readings for that range on a graph.
  2. Days without readings are clearly visible.
  3. The user can open a specific day's timeline from this view.
- **Dependencies:** US-08.

---

### EPIC-03 — Nutrition Tracking

| Field | Content |
|---|---|
| **Description** | Manual meal logging with food items, quantities, calories, macronutrients and selected micronutrients; saved meals for reuse; personal daily nutrition targets; daily nutrition review. |
| **Objective** | Make nutrition logging simple and reusable without a food database. |
| **User value** | The user sees exactly what they ate and how it compares with their own targets. |
| **Related stories** | US-10, US-11, US-12, US-13 |

---

#### US-10 — Log a meal with nutritional values

- **Epic:** EPIC-03
- **Priority:** Must have
- **Story:** As a user, I want to record a meal with its food items, quantities and nutritional values, so that my nutrition intake is tracked.
- **Acceptance criteria:**
  1. The user can create a meal with a date/time, an optional meal type (breakfast, lunch, dinner, snack) and an optional name.
  2. A meal contains one or more food items, each with a name and quantity with unit.
  3. For each item, the user can enter calories, protein, carbohydrates and fat, and optionally the selected micronutrients.
  4. The meal shows the totals of its items.
  5. A value left empty is treated as "not recorded", not as zero, and totals make this visible.
  6. The saved meal appears in the timeline at its time.
- **Dependencies:** US-01; micronutrient list (open question).

#### US-11 — Save and reuse meals

- **Epic:** EPIC-03
- **Priority:** Must have
- **Story:** As a user, I want to save meals I eat often and log them again quickly, so that I don't have to re-enter the same nutritional values.
- **Description:** A saved meal may contain a single food item. This also covers the "saved food presets" in `project.md`, so one mechanism serves both *(proposed — see open questions)*.
- **Acceptance criteria:**
  1. The user can save a logged meal, or create a new one, as a saved meal with a name.
  2. The user can log a saved meal in a few taps and adjust the quantities or number of servings before saving.
  3. Logging a saved meal copies its values. Later changes to the saved meal do **not** change meals already logged.
  4. The user can rename, edit and delete saved meals. Deleting a saved meal does not delete meals already logged from it.
- **Dependencies:** US-10.

#### US-12 — Set daily nutrition targets

- **Epic:** EPIC-03
- **Priority:** Must have
- **Story:** As a user, I want to set my own daily targets for calories, macronutrients and selected micronutrients, so that I can track progress toward them.
- **Acceptance criteria:**
  1. The user can set, change or clear a daily target for calories, protein, carbohydrates, fat and each selected micronutrient.
  2. Every target is optional.
  3. A changed target applies from the day it is changed. Past days keep the target that was in effect on that day *(proposed)*.
  4. The app does not suggest or calculate target values.
- **Dependencies:** none.

#### US-13 — Review daily nutrition against targets

- **Epic:** EPIC-03
- **Priority:** Must have
- **Story:** As a user, I want to review my day's nutrition totals against my targets, so that I can see how my intake compares with what I planned.
- **Acceptance criteria:**
  1. For the selected day, the app shows totals for calories, macronutrients and recorded micronutrients.
  2. Where a target exists, the app shows the target, the amount consumed and the amount remaining or exceeded.
  3. Totals exactly equal the sum of all meal items for that day (verified against a hand-calculated test day).
  4. Totals update immediately when a meal is added, edited or deleted.
- **Dependencies:** US-10, US-12.

---

### EPIC-04 — Lifestyle and Health Logging

| Field | Content |
|---|---|
| **Description** | Simple manual logging of insulin events, exercise, water intake, sleep, body weight and supplements, all shown in the timeline. |
| **Objective** | Capture the non-nutrition parts of the day with minimal effort. |
| **User value** | The user has a complete daily record in one place. |
| **Related stories** | US-14 – US-21 |

---

#### US-14 — Log an insulin event

- **Epic:** EPIC-04
- **Priority:** Must have
- **Story:** As a user, I want to record an insulin event with its amount and time, so that it appears in my daily record.
- **Acceptance criteria:**
  1. The user can record an amount in units (greater than 0), a date/time, an optional insulin type/name and optional notes.
  2. The event appears in the timeline at its time.
  3. The app **never** suggests, calculates, pre-fills or comments on an insulin amount (for example, it does not calculate doses from carbohydrates).
- **Dependencies:** US-01.

#### US-15 — Log an exercise session

- **Epic:** EPIC-04
- **Priority:** Must have
- **Story:** As a user, I want to record an exercise or gym session, so that my physical activity is part of my daily record.
- **Acceptance criteria:**
  1. The user can choose an activity type (gym/strength, cardio, walking, other) and optionally give it a custom name.
  2. The user records a start date/time and a duration in minutes, plus optional intensity and notes.
  3. The session appears in the timeline at its start time, showing its type and duration.
- **Dependencies:** US-01.

#### US-16 — Log water intake and track a daily water target

- **Epic:** EPIC-04
- **Priority:** Must have
- **Story:** As a user, I want to quickly log water and see my progress toward a daily target, so that I stay aware of my hydration.
- **Acceptance criteria:**
  1. The user can log an amount of water with a time, using quick-add amounts or a custom amount.
  2. The user can set, change or clear a daily water target.
  3. The app shows the day's accumulated total and progress toward the target.
  4. Water entries appear in the timeline.
- **Dependencies:** US-01.

#### US-17 — Log sleep

- **Epic:** EPIC-04
- **Priority:** Must have
- **Story:** As a user, I want to record when I slept, so that my sleep duration is part of my daily record.
- **Acceptance criteria:**
  1. The user records a sleep start and end date/time, and the app calculates the duration.
  2. The end time must be after the start time.
  3. A sleep record belongs to the day on which the user woke up *(proposed — open question)*, and is shown on that day's timeline.
  4. Optional notes can be added.
- **Dependencies:** US-01.

#### US-18 — Log body weight

- **Epic:** EPIC-04
- **Priority:** Must have
- **Story:** As a user, I want to record my body weight, so that I can keep a history of it.
- **Acceptance criteria:**
  1. The user records a weight value in their chosen unit, with a date/time and optional notes.
  2. The measurement appears in the timeline.
  3. The user can see a list of previous weight records, newest first.
- **Dependencies:** US-01, US-28.

#### US-19 — View weight trend

- **Epic:** EPIC-04
- **Priority:** Could have
- **Story:** As a user, I want to see my weight history on a simple chart, so that I can see how it has changed over time.
- **Acceptance criteria:**
  1. A chart shows the weight records over a selectable period.
  2. The chart shows only recorded values and does not project future weight.
- **Dependencies:** US-18.

#### US-20 — Log supplements and vitamins

- **Epic:** EPIC-04
- **Priority:** Must have
- **Story:** As a user, I want to record supplements and vitamins I take, so that they appear in my daily record.
- **Acceptance criteria:**
  1. The user records a supplement name, an optional amount with unit (e.g., "1 capsule", "1000 IU"), a date/time and optional notes.
  2. The record appears in the timeline.
  3. The app does not recommend supplements or amounts.
- **Dependencies:** US-01.

#### US-21 — Reuse saved supplements

- **Epic:** EPIC-04
- **Priority:** Should have
- **Story:** As a user, I want a list of the supplements I take regularly, so that I can log them with one or two taps.
- **Acceptance criteria:**
  1. The user can save a supplement with its usual amount and unit.
  2. The user can log a saved supplement quickly and adjust it before saving.
  3. Editing or deleting a saved supplement does not change past records.
- **Dependencies:** US-20.

---

### EPIC-05 — Progress Summaries and Reports

| Field | Content |
|---|---|
| **Description** | Weekly and monthly summaries of recorded data. The daily summary is provided by the dashboard overview (US-02) and the daily nutrition review (US-13). |
| **Objective** | Make longer-term review possible without manually adding up days. |
| **User value** | The user can see patterns in their own records over weeks and months. The app describes the data; it does not interpret it medically. |
| **Related stories** | US-22, US-23, US-24 |

---

#### US-22 — View weekly and monthly summaries

- **Epic:** EPIC-05
- **Priority:** Must have
- **Story:** As a user, I want weekly and monthly summaries of my records, so that I can review my habits over longer periods.
- **Acceptance criteria:**
  1. The user can choose a week or a calendar month and move to the previous or next period.
  2. The summary shows, at minimum: average daily calories and macronutrients; average daily water; number of exercise sessions and total exercise minutes; average sleep duration; first and last weight in the period; number of supplement records.
  3. Averages only count days that have data for that measure, and the summary shows how many days had data (e.g., "avg over 5 of 7 days").
  4. Summaries are purely descriptive: no medical conclusions, scores or recommendations.
  5. A period with no data shows an empty-state message.
- **Dependencies:** EPIC-03 and EPIC-04 logging stories.

#### US-23 — Include glucose in summaries ⚠

- **Epic:** EPIC-05
- **Priority:** Should have *(conditional on SPIKE-01)*
- **Story:** As a user, I want weekly and monthly summaries to include basic glucose statistics, so that I can review glucose history together with my other records.
- **Acceptance criteria:**
  1. For the period, the summary shows the number of readings, average, lowest and highest value, and how many days had readings.
  2. Values use the user's chosen glucose unit.
  3. No interpretation, classification or advice is shown.
- **Dependencies:** US-06, US-22.

#### US-24 — Open a day from a summary

- **Epic:** EPIC-05
- **Priority:** Could have
- **Story:** As a user, I want to open a specific day from a summary, so that I can look at the details behind the numbers.
- **Acceptance criteria:**
  1. Selecting a day in a weekly or monthly view opens that day's timeline.
- **Dependencies:** US-01, US-22.

---

### EPIC-06 — Reminders, Settings and Data Persistence

| Field | Content |
|---|---|
| **Description** | Saving data reliably across app restarts, correcting mistakes (edit/delete), simple water and meal reminders, and basic settings such as units. |
| **Objective** | Make the app trustworthy and easy to use every day. |
| **User value** | The user's records are safe and correctable, and gentle reminders help them keep logging. |
| **Related stories** | US-25, US-26, US-27, US-28 |

---

#### US-25 — Keep my records after closing the app

- **Epic:** EPIC-06
- **Priority:** Must have
- **Story:** As a user, I want everything I record to still be there when I reopen the app, so that I can rely on it for my history.
- **Acceptance criteria:**
  1. All manual records, saved meals, saved supplements, targets, reminder settings, other settings and imported glucose readings are still present after the app is closed, force-quit or the phone is restarted.
  2. The app only confirms a save after the data has been stored successfully.
  3. If saving fails, the user sees an error and the entered data is not silently lost (the form stays open).
- **Dependencies:** SPIKE-03.

#### US-26 — Edit or delete a record *(inferred)*

- **Epic:** EPIC-06
- **Priority:** Must have
- **Story:** As a user, I want to correct or remove records I entered by mistake, so that my history stays accurate.
- **Description:** Not stated explicitly in the source documents. It is inferred because accurate totals and reliable history (`project_context.md`, "Prioritize reliability") are impossible if mistakes can't be fixed.
- **Acceptance criteria:**
  1. Any manually entered record can be opened from the timeline and edited.
  2. Any manually entered record can be deleted after a confirmation step.
  3. Totals, overviews and summaries update immediately after an edit or deletion.
  4. Imported glucose readings cannot be edited or deleted in the app.
- **Dependencies:** logging stories (US-10, US-14 – US-20).

#### US-27 — Configure water and meal reminders

- **Epic:** EPIC-06
- **Priority:** Must have
- **Story:** As a user, I want simple reminders to drink water and to log my meals, so that I keep my records complete.
- **Acceptance criteria:**
  1. The user can turn water reminders on or off and set them to repeat at a chosen interval within chosen active hours (e.g., every 2 hours from 08:00 to 20:00).
  2. The user can turn meal-logging reminders on or off and set one or more fixed daily times.
  3. Notification permission is requested only when the user first enables a reminder. If permission is denied, the app explains how to enable it in iOS Settings.
  4. Reminders arrive at the configured times even when the app is closed.
  5. Reminder text is generic (e.g., "Time to log your meal") and contains no health data.
  6. There are no glucose-related reminders or alerts.
- **Dependencies:** none.

#### US-28 — Choose measurement units

- **Epic:** EPIC-06
- **Priority:** Should have
- **Story:** As a user, I want to choose the units used for glucose, weight and water, so that values appear in the units I'm used to.
- **Acceptance criteria:**
  1. The user can choose the glucose unit (mg/dL or mmol/L), weight unit (kg or lb) and water unit (ml or fl oz).
  2. Changing a unit converts how existing values are displayed, without changing or losing the stored data.
- **Dependencies:** none. *(Default units are an open question.)*

---

## 5. Won't have for the MVP

Excluded on purpose, based on the non-goals in `project.md` and `project_context.md`:

| Item | Reason |
|---|---|
| Real-time glucose monitoring, glucose alerts or glucose reminders | Non-goal; the Dexcom app does this. |
| Insulin dose recommendations or calculators | Non-goal; safety. |
| Glucose prediction, trend analysis, medical interpretation, diagnosis | Non-goal. |
| AI health recommendations | Non-goal. |
| Food photo recognition, barcode scanning, food database | Non-goal. |
| Automatic import of workouts, sleep, weight etc. from Apple Health or other apps | Non-goal ("automatically import every possible health activity"); listed as a future extension. |
| Writing data to Apple Health | Not requested; keeps permissions minimal. *(proposed)* |
| Multiple users, accounts, social features, sharing | Non-goal. |
| Advanced workout planning | Non-goal. |
| Data export, cloud sync across devices | Future extensions in `project.md`. |

---

## 6. Traceability summary

| Story | Epic | Priority | HealthKit-dependent | Spec requirements |
|---|---|---|---|---|
| US-01 | EPIC-01 | Must | Partly (glucose content) | FR-01 – FR-06, FR-09 |
| US-02 | EPIC-01 | Must | Partly (glucose line) | FR-07 |
| US-03 | EPIC-01 | Must | No | FR-08 |
| US-04 | EPIC-01 | Could | No | FR-10 |
| US-05 | EPIC-02 | Must* | **Yes** | FR-11, FR-12 |
| US-06 | EPIC-02 | Must* | **Yes** | FR-13 – FR-15, FR-22 |
| US-07 | EPIC-02 | Must* | **Yes** | FR-16 – FR-18 |
| US-08 | EPIC-02 | Must* | **Yes** | FR-19, FR-20, FR-23 |
| US-09 | EPIC-02 | Should* | **Yes** | FR-21 |
| US-10 | EPIC-03 | Must | No | FR-24 – FR-27 |
| US-11 | EPIC-03 | Must | No | FR-28 – FR-30 |
| US-12 | EPIC-03 | Must | No | FR-31, FR-33 |
| US-13 | EPIC-03 | Must | No | FR-32 |
| US-14 | EPIC-04 | Must | No | FR-34, FR-35 |
| US-15 | EPIC-04 | Must | No | FR-36 |
| US-16 | EPIC-04 | Must | No | FR-37, FR-38 |
| US-17 | EPIC-04 | Must | No | FR-39 |
| US-18 | EPIC-04 | Must | No | FR-40 |
| US-19 | EPIC-04 | Could | No | FR-41 |
| US-20 | EPIC-04 | Must | No | FR-42 |
| US-21 | EPIC-04 | Should | No | FR-43 |
| US-22 | EPIC-05 | Must | No | FR-44, FR-46 |
| US-23 | EPIC-05 | Should* | **Yes** | FR-45 |
| US-24 | EPIC-05 | Could | No | FR-47 |
| US-25 | EPIC-06 | Must | No | FR-51, FR-52 |
| US-26 | EPIC-06 | Must | No | FR-53, FR-54 |
| US-27 | EPIC-06 | Must | No | FR-48 – FR-50 |
| US-28 | EPIC-06 | Should | No | FR-55 |

\* Conditional on SPIKE-01.

### Suggested build order *(proposed)*

1. SPIKE-02 → SPIKE-01 → SPIKE-03 (validate risks first).
2. US-25 + one simple logging story (e.g., US-16 water) + US-01 → the first end-to-end slice: log something, see it on the timeline, and it persists.
3. Remaining EPIC-04 logging stories, then US-26.
4. EPIC-03 nutrition, then US-02.
5. EPIC-02 glucose (if the spike succeeded).
6. EPIC-05 summaries, then US-27 reminders and US-28 units.
7. Should- and Could-have stories as time allows.
