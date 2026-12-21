# Epics and User Stories — Integrated Health Tracker

> **Status:** v1.2 (2026-12-15), approved with `SPEC.md` (v1.0 on 2026-11-27). Changes are agreed with the owner; their history is in git.
>
> **Parent initiative:** INIT-01, one personal timeline for glucose history and daily lifestyle ([`INITIATIVE.md`](INITIATIVE.md)).
> **Related:** [`SPEC.md`](SPEC.md) says *what* the app must do (FR/NFR IDs). [`DESIGN.md`](DESIGN.md) says *how* it is built. DESIGN §17.3 maps every criterion below to its test, and §18 gives the build step that delivers it.

---

## 1. How to read this document

- **Epic:** a large functional area of the app (for example, "Nutrition Tracking"). Each epic contributes to the initiative.
- **User story:** one thing a user needs, written as *"As a [user], I want [capability], so that [benefit]."* Stories describe **what** and **why**, not how it is built.
- **Acceptance criteria (AC):** observable conditions that must be true for the story to count as done. Together they form the **test plan**.
  - **Format:** *Given* (the starting situation) → *When* (what the user or the app does) → *Then* (what must be observably true).
  - **IDs:** `AC-<story>.<n>`, for example `AC-10.5` is criterion 5 of US-10. Automated tests carry the same ID in their name, so anyone can search for which test checks which criterion (DESIGN §17.2).
- **Task:** a concrete piece of developer work needed to deliver a story. Tasks are listed in section 7 with the build step that contains them.
- **Hierarchy:** **Initiative → Epic → User story → Acceptance criteria → Tasks**.
- **Priority (MoSCoW):**
  - **Must have:** the MVP is not complete without it.
  - **Should have:** important, but the MVP still works without it.
  - **Could have:** nice to have if time allows.
  - **Won't have (MVP):** deliberately excluded from this version.
- **⚠ HealthKit:** the story or criterion uses Apple Health (tested and working: SPIKE-01, SPIKE-02).
- **"The user"** in every story means the single individual using the app on their own iPhone.
- **Test values** in the criteria (amounts, times, dates) are synthetic examples, never real health data.

### Changes from the suggested epic structure

The six suggested functional areas were kept, with two adjustments:

1. **EPIC-02 is renamed "Glucose History and Apple Health Integration".** This makes clear that glucose data comes *only* from Apple Health, through an integration that had to be tested first.
2. **EPIC-06 became "Reminders, Settings and Data Persistence".** Editing and deleting records and choosing measurement units apply to *every* record type, so they sit here instead of being repeated in each epic.

Technical investigation tasks are **not** user stories (a user does not "want" a feasibility study), so they are listed separately as **spikes** in section 3.

---

## 2. Epic overview

| Epic | Title | Stories | Contributes to the initiative by… |
|---|---|---|---|
| EPIC-01 | Daily Dashboard and Timeline | US-01 – US-04 | Delivering the central, unifying daily view. |
| EPIC-02 | Glucose History and Apple Health Integration ⚠ | US-05 – US-09 | Bringing historical glucose into the same place as lifestyle data. |
| EPIC-03 | Nutrition Tracking | US-10 – US-13 | Recording meals, nutrients and progress toward nutrition targets. |
| EPIC-04 | Lifestyle and Health Logging | US-14 – US-21 | Recording insulin, exercise, water, sleep, weight and supplements. |
| EPIC-05 | Progress Summaries and Reports | US-22 – US-24 | Making weekly and monthly review easy. |
| EPIC-06 | Reminders, Settings and Data Persistence | US-25 – US-29 | Making logging reliable, correctable, habitual and clearly non-medical. |

---

## 3. Technical spikes (enablers)

A **spike** is a short, time-boxed investigation that answers a technical question before you build on top of it. `project_context.md` says to "validate technical risks early", so these come first.

| ID | Spike | Question it answered | Build step (DESIGN §18) | Needed for | Result |
|---|---|---|---|---|---|
| SPIKE-02 | **Build and install pipeline (zero cost, no Mac)** | Can a Flutter app be built on GitHub Actions' free macOS runner, signed with a free Apple ID and sideloaded from Windows onto the iPhone 16 Pro, **with the HealthKit capability still working**? Checklist: DESIGN §11.1. | 1, 2 | All stories | ✅ **Works, with limitations:** install with Impactor, not Sideloadly. [SPIKE-02](docs/spikes/SPIKE-02.md) |
| SPIKE-01 | **HealthKit glucose feasibility** | Can the sideloaded app request permission for and read Dexcom G6 blood-glucose samples from Apple Health? How far back does the history go? Is the delay about 3 hours, as documented? Can Dexcom readings be told apart from other sources? Checklist: DESIGN §10.5. | 2 | US-05 – US-09, US-23 | ✅ **Works, with limitations:** at least 90 days, about 1 hour delay seen, source `Dexcom G6`. [SPIKE-01](docs/spikes/SPIKE-01.md) |
| SPIKE-03 | **Storage verification** | The database is chosen (SQLite through `drift`, DESIGN §9). Does it work in Windows tests, and does data survive a force-quit, a phone restart and the weekly reinstall on the iPhone? | 3 (Windows part), 5 (iPhone part) | US-25 and every logging story | ✅ **Works** in Windows tests and on the iPhone (force-quit, restart, newer builds). The weekly re-sign is not tested yet (MC-06). [SPIKE-03](docs/spikes/SPIKE-03.md) |

Each spike's full result is written up in `docs/spikes/`.

---

## 4. Epics and user stories

### EPIC-01 — Daily Dashboard and Timeline

| Field | Content |
|---|---|
| **Description** | The home screen of the app. It shows a selected day as one chronological timeline that combines glucose history with every type of manually logged record, plus an at-a-glance overview of the day. |
| **Objective** | Make a whole day reviewable in one place. This is the app's main differentiating feature and must not become a collection of unrelated tracking screens. |
| **User value** | The user no longer needs to switch between apps to understand what happened on a given day. |
| **Related stories** | US-01, US-02, US-03, US-04 |

---

#### US-01 — View a day's timeline

- **Epic:** EPIC-01 · **Priority:** Must have · **Spec:** FR-01 – FR-06, FR-09, FR-20, NFR-06
- **Story:** As a user, I want to view my daily health and lifestyle events in chronological order, so that I can review my day in one place.
- **Description:** Includes every manual record type (meals, insulin, exercise, water, sleep, weight, supplements) and, if available, the day's glucose graph.
- **Acceptance criteria:**
  - **AC-01.1:**
    - *Given* the app is not running,
    - *when* the user opens it,
    - *then* the dashboard shows today's date and today's records.
  - **AC-01.2:**
    - *Given* a day with records at 12:30, 07:15 and 19:00,
    - *when* the user views that day,
    - *then* the timeline lists them as 07:15, 12:30, 19:00.
  - **AC-01.3:**
    - *Given* two records with the same time,
    - *when* the user views the day,
    - *then* the one created first is listed first.
  - **AC-01.4:**
    - *Given* one record of each manual type,
    - *when* the user views the day,
    - *then* each item shows its type, its local time and the key information in SPEC §6.1 (for example, a meal shows its name or type, kcal and macros; an insulin event shows its units).
  - **AC-01.5:**
    - *Given* the user is viewing any day,
    - *when* they choose previous day, next day, a date from the date picker, or "Today",
    - *then* the dashboard shows that day. "Today" always takes one tap.
  - **AC-01.6:**
    - *Given* a day with no records,
    - *when* the user views it,
    - *then* the dashboard shows a "Nothing logged" message and a button that opens the add-entry chooser.
  - **AC-01.7:**
    - *Given* any timeline item,
    - *when* the user taps it,
    - *then* its detail view opens.
  - **AC-01.8 ⚠:**
    - *Given* a day with imported glucose readings and manual records,
    - *when* the user views it,
    - *then* glucose is shown as a graph above the timeline (not as one row per reading). It is marked "Imported from Apple Health" with a label as well as a colour, so it can be told apart from manual records without relying on colour.
  - **AC-01.9:**
    - *Given* a record saved at 08:00 while the phone was set to the `Europe/Bratislava` time zone,
    - *when* the phone's time zone later changes to `Europe/London`,
    - *then* the record still shows 08:00 on its original day.
  - **AC-01.10:**
    - *Given* records on the day clocks change for daylight saving,
    - *when* the user views that day and the days around it,
    - *then* every record appears exactly once, at the time it was entered.
- **Dependencies:** at least one logging story (US-10, US-14 – US-20). Glucose content depends on US-06.

#### US-02 — See a daily overview on the dashboard

- **Epic:** EPIC-01 · **Priority:** Must have · **Spec:** FR-07, FR-46
- **Story:** As a user, I want a short overview of the selected day at the top of the dashboard, so that I can see my progress without reading every entry.
- **Acceptance criteria:**
  - **AC-02.1:**
    - *Given* meals and nutrition targets exist for the day,
    - *when* the user views the dashboard,
    - *then* the overview shows total kcal, protein, carbohydrates and fat, each as "consumed / target" (for example "1,650 / 2,000 kcal").
  - **AC-02.2:**
    - *Given* water entries and a water target exist,
    - *when* the user views the dashboard,
    - *then* the overview shows the water total against the target (for example "1,250 / 2,000 ml").
  - **AC-02.3:**
    - *Given* no target is set for a measure,
    - *when* the user views the dashboard,
    - *then* that measure shows the total only, with no "/ target" part.
  - **AC-02.4 ⚠:**
    - *Given* glucose has been synced at least once,
    - *when* the user views the dashboard,
    - *then* the overview shows "Last updated <time> · newest reading <time>". If no glucose data exists, it shows "No glucose data available".
  - **AC-02.5:**
    - *Given* the dashboard is showing a day,
    - *when* a record of that day is added, edited or deleted,
    - *then* the overview figures change on returning to the dashboard, without restarting the app.
  - **AC-02.6:**
    - *Given* any overview figure,
    - *when* it is displayed,
    - *then* it is shown as neutral numbers only: no "good"/"bad" wording, scores, warnings or colour-coded judgements.
- **Dependencies:** US-12, US-13, US-16; US-07 for the glucose line.

#### US-03 — Add an entry from the dashboard

- **Epic:** EPIC-01 · **Priority:** Must have · **Spec:** FR-08, SPEC §10
- **Story:** As a user, I want to start logging any type of entry directly from the dashboard, so that recording something takes as little effort as possible.
- **Acceptance criteria:**
  - **AC-03.1:**
    - *Given* the dashboard is shown, on any day,
    - *when* the user taps the always-visible "Add" button,
    - *then* a chooser offers meal, insulin, exercise, water, sleep, weight and supplement.
  - **AC-03.2:**
    - *Given* the user is viewing today,
    - *when* they open any new-entry form,
    - *then* the date is today and the time is the current time.
  - **AC-03.3:**
    - *Given* the user is viewing a past day,
    - *when* they open a new-entry form,
    - *then* the date is that day, and the form cannot be saved until the user has set or confirmed the time.
  - **AC-03.4:**
    - *Given* a valid new entry,
    - *when* the user saves it,
    - *then* the app returns to the dashboard and the entry is visible at its correct position.
  - **AC-03.5:**
    - *Given* a partly filled new-entry form,
    - *when* the user cancels,
    - *then* nothing is saved and the timeline is unchanged.
  - **AC-03.6:**
    - *Given* a new-entry form,
    - *when* the user enters a time more than 5 minutes in the future and taps Save,
    - *then* the message "Time can't be in the future." appears next to the time and nothing is saved.
- **Dependencies:** US-01.

#### US-04 — Filter the timeline by event type

- **Epic:** EPIC-01 · **Priority:** Could have · **Spec:** FR-10
- **Story:** As a user, I want to show or hide certain types of events on the timeline, so that I can focus on what I'm reviewing (for example, only meals and insulin).
- **Acceptance criteria:**
  - **AC-04.1:**
    - *Given* a day with several record types,
    - *when* the user hides a type in the filter,
    - *then* records of that type disappear from the timeline and all others remain.
  - **AC-04.2:**
    - *Given* a hidden type,
    - *when* the user shows it again,
    - *then* its records reappear unchanged, because hiding never deletes data.
  - **AC-04.3:**
    - *Given* at least one type is hidden,
    - *when* the dashboard is shown,
    - *then* a visible "Filter on" indicator is displayed.
- **Dependencies:** US-01.

---

### EPIC-02 — Glucose History and Apple Health Integration ⚠

| Field | Content |
|---|---|
| **Description** | Import historical Dexcom G6 glucose readings from Apple Health (HealthKit), store them, show them on graphs, and show clearly how up to date they are. Route: **Dexcom G6 → Apple Health / HealthKit → Integrated Health Tracker**. |
| **Objective** | Put historical glucose in the same daily context as lifestyle records, **without** replacing Dexcom or attempting real-time monitoring. |
| **User value** | The user can review glucose history next to meals, insulin and exercise for the same day. |
| **Related stories** | US-05, US-06, US-07, US-08, US-09 |
| **Status** | In the MVP. Apple Health was tested first (SPIKE-01, SPIKE-02, build step 2). |

> **Known limitation:** Dexcom shares data to Apple Health with a delay of up to about **three hours** (about 1 hour was seen in testing). The newest reading in the app can therefore be up to about three hours old. This is expected behaviour, not a bug.

---

#### US-05 — Allow the app to read glucose from Apple Health ⚠

- **Epic:** EPIC-02 · **Priority:** Must have · **Spec:** FR-11, FR-12
- **Story:** As a user, I want to give the app permission to read my glucose readings from Apple Health, so that my Dexcom history can appear alongside my other records.
- **Acceptance criteria:**
  - **AC-05.1:**
    - *Given* the user starts connecting Apple Health (from first launch or Settings),
    - *when* the connect screen opens,
    - *then* it explains in plain language that the app reads blood glucose only, why, and that it never writes. The iOS prompt appears only after the user taps "Continue".
  - **AC-05.2:**
    - *Given* the user taps "Continue",
    - *when* iOS shows its Health permission sheet,
    - *then* the sheet asks for **read** access to Blood Glucose only, with no write access.
  - **AC-05.3:**
    - *Given* the connect screen,
    - *when* the user taps "Not now",
    - *then* no iOS prompt is shown and every non-glucose feature works normally.
  - **AC-05.4:**
    - *Given* Settings → Apple Health,
    - *when* the user opens it,
    - *then* it shows whether a connection was attempted and explains how to change access in the iOS Settings/Health app.
  - **AC-05.5:**
    - *Given* the whole codebase and iOS configuration,
    - *when* it is reviewed,
    - *then* no code path writes to Apple Health, and only the blood-glucose read type is requested.
- **Dependencies:** SPIKE-01, SPIKE-02.

#### US-06 — Import historical glucose readings ⚠

- **Epic:** EPIC-02 · **Priority:** Must have · **Spec:** FR-13 – FR-15, FR-22, SPEC §10.2
- **Story:** As a user, I want my historical glucose readings imported from Apple Health, so that I can review them without opening another app.
- **Acceptance criteria:**
  - **AC-06.1:**
    - *Given* access was granted and no readings are stored,
    - *when* the first import runs,
    - *then* readings from the last 90 days (SPEC OQ-7) are imported.
  - **AC-06.2:**
    - *Given* a reading from Apple Health,
    - *when* it is stored,
    - *then* the app keeps its value (in mg/dL), timestamp, source name and HealthKit identifier unchanged.
  - **AC-06.3:**
    - *Given* readings that are already stored,
    - *when* the same period is imported again,
    - *then* no duplicate readings are created.
  - **AC-06.4:**
    - *Given* imported readings,
    - *when* the app is closed and reopened,
    - *then* the same readings are still shown.
  - **AC-06.5:**
    - *Given* an imported reading,
    - *when* the user opens its detail,
    - *then* no Edit or Delete action is offered.
  - **AC-06.6:**
    - *Given* stored readings,
    - *when* an import fails,
    - *then* the user sees "Couldn't update glucose data. Your existing data is unchanged." and every previously stored reading is still present.
  - **AC-06.7:**
    - *Given* an import of several batches,
    - *when* a later batch fails,
    - *then* readings from the batches that succeeded are kept, and a retry imports the rest without duplicates.
- **Dependencies:** US-05, SPIKE-03.

#### US-07 — See how up to date glucose data is, and where it is missing ⚠

- **Epic:** EPIC-02 · **Priority:** Must have · **Spec:** FR-16 – FR-18
- **Story:** As a user, I want to see when glucose data was last updated and where readings are missing, so that I never mistake old or incomplete data for current data.
- **Acceptance criteria:**
  - **AC-07.1:**
    - *Given* at least one successful sync,
    - *when* the user views the dashboard or the Glucose tab,
    - *then* both the time of the last successful sync and the timestamp of the newest reading are shown.
  - **AC-07.2:**
    - *Given* the Glucose tab,
    - *when* it is shown,
    - *then* it states that Dexcom data in Apple Health may be delayed by up to three hours.
  - **AC-07.3:**
    - *Given* access was granted,
    - *when* the app is opened or returns to the foreground,
    - *then* a refresh starts automatically.
  - **AC-07.4:**
    - *Given* the Glucose tab,
    - *when* the user taps "Refresh",
    - *then* a refresh runs and the status updates.
  - **AC-07.5:**
    - *Given* a reading that Apple Health received late (up to 48 hours older than the newest stored reading),
    - *when* a refresh runs,
    - *then* that reading is imported.
  - **AC-07.6:**
    - *Given* no glucose data is found,
    - *when* the app shows glucose status,
    - *then* it shows a neutral message covering both "no data yet" and "access not granted". It never claims that permission was denied, because iOS does not reveal this.
- **Dependencies:** US-06.

#### US-08 — View the day's glucose graph ⚠

- **Epic:** EPIC-02 · **Priority:** Must have · **Spec:** FR-19, FR-20, FR-23
- **Story:** As a user, I want to see the selected day's glucose readings on a graph aligned with my timeline, so that I can see glucose in the context of my meals, insulin and activities.
- **Acceptance criteria:**
  - **AC-08.1:**
    - *Given* a day with readings,
    - *when* the dashboard shows that day,
    - *then* a graph above the timeline covers local midnight to midnight.
  - **AC-08.2:**
    - *Given* the graph,
    - *when* the user taps a point,
    - *then* that reading's value, unit and time are shown.
  - **AC-08.3:**
    - *Given* two consecutive readings more than 15 minutes apart,
    - *when* the graph is drawn,
    - *then* the line is broken between them rather than joined.
  - **AC-08.4:**
    - *Given* the glucose unit is set to mmol/L,
    - *when* the graph is shown,
    - *then* axis and values are in mmol/L (one decimal). With mg/dL they are whole numbers.
  - **AC-08.5:**
    - *Given* any glucose display,
    - *when* it is shown,
    - *then* there are no predictions, trend arrows, alerts, target-range bands, classifications or interpretations.
- **Dependencies:** US-06; US-28 for units.

#### US-09 — View glucose history over several days ⚠

- **Epic:** EPIC-02 · **Priority:** Should have · **Spec:** FR-21
- **Story:** As a user, I want to view glucose history over a week or a month, so that I can review it over longer periods.
- **Acceptance criteria:**
  - **AC-09.1:**
    - *Given* the Glucose tab,
    - *when* the user chooses Week or Month,
    - *then* a graph shows that period's readings, and the user can move to the previous or next period.
  - **AC-09.2:**
    - *Given* a period with some days without readings,
    - *when* the graph is shown,
    - *then* those days are visibly empty.
  - **AC-09.3:**
    - *Given* the week or month graph,
    - *when* the user taps a day,
    - *then* the dashboard opens on that day.
- **Dependencies:** US-08.

---

### EPIC-03 — Nutrition Tracking

| Field | Content |
|---|---|
| **Description** | Manual meal logging (a name with its calories, macronutrients and selected micronutrients); saved meals for reuse; personal daily nutrition targets; daily nutrition review. |
| **Objective** | Make nutrition logging simple and reusable without a food database. |
| **User value** | The user sees exactly what they ate and how it compares with their own targets. |
| **Related stories** | US-10, US-11, US-12, US-13 |

---

#### US-10 — Log a meal with nutritional values

- **Epic:** EPIC-03 · **Priority:** Must have · **Spec:** FR-24 – FR-27, SPEC §10
- **Story:** As a user, I want to record a meal by its name and nutritional values, so that my nutrition intake is tracked. *(Simple meals, owner decision.)*
- **Acceptance criteria:**
  - **AC-10.1:**
    - *Given* the meal form for a new meal,
    - *when* the user enters a date/time, a name, optionally a meal type (breakfast, lunch, dinner, snack) and any of the nutrition values,
    - *then* the meal can be saved, without being asked for a food name, quantity or unit.
  - **AC-10.2:**
    - *Given* a new meal with an empty name,
    - *when* the user taps Save,
    - *then* the message "Please enter a name." is shown and nothing is saved. (A meal saved earlier with several food items still needs at least one: "Add at least one food item.")
  - **AC-10.3:**
    - *Given* the food item form,
    - *when* the name, quantity or quantity unit is empty,
    - *then* the item cannot be added and the empty field shows a message.
  - **AC-10.4:**
    - *Given* the food item form,
    - *when* it is shown,
    - *then* kcal, protein, carbohydrates, fat and the 14 micronutrients of SPEC FR-26 are all available as optional fields, each with its unit from SPEC §9.3.
  - **AC-10.5:**
    - *Given* a meal with items of 200 kcal and 350 kcal,
    - *when* the meal is shown,
    - *then* its total is 550 kcal. The same applies to every nutrient.
  - **AC-10.6:**
    - *Given* a meal where one item has kcal recorded and another has kcal left empty,
    - *when* totals are shown,
    - *then* the kcal total is marked as incomplete. If no item has a value, the total shows "not recorded" instead of 0.
  - **AC-10.7:**
    - *Given* a saved meal entry,
    - *when* the user views its day,
    - *then* it appears on the timeline at its time with its name (or type), total kcal and macros.
  - **AC-10.8:**
    - *Given* the food item form,
    - *when* kcal is above 5,000 or a macronutrient is above 1,000 g,
    - *then* a message is shown next to the field and the item cannot be added.
  - **AC-10.9:**
    - *Given* 100 kcal and 200 g protein, on a meal, food item or saved meal,
    - *when* the user saves,
    - *then* the message of calorie check rule 1 (SPEC §10.1) is shown next to the calories and nothing is saved.
  - **AC-10.10:**
    - *Given* 500 kcal, 10 g protein, 10 g carbs and 2 g fat,
    - *when* the user saves,
    - *then* the message of calorie check rule 2 is shown and nothing is saved. With one of the three left empty, it is saved.
  - **AC-10.11:**
    - *Given* values within the margin (20 kcal or 10 % of the calories, whichever is more), including exactly on it, or no calories entered,
    - *when* the user saves,
    - *then* they are accepted.
  - **AC-10.12:**
    - *Given* a meal saved earlier,
    - *when* the user opens it for editing,
    - *then* with one food item it shows the simple form, and with two or more it shows the food list, where items can still be added, changed and removed. No stored value is lost by saving without changes.
- **Dependencies:** US-01.

#### US-11 — Save and reuse meals

- **Epic:** EPIC-03 · **Priority:** Must have · **Spec:** FR-28 – FR-30
- **Story:** As a user, I want to save meals I eat often and log them again quickly, so that I don't have to re-enter the same nutritional values.
- **Description:** A saved meal may contain a single food item. This also covers the "saved food presets" in `project.md`, so one mechanism serves both *(decided, SPEC OQ-11)*.
- **Acceptance criteria:**
  - **AC-11.1:**
    - *Given* a logged meal or a new meal being created,
    - *when* the user chooses "Save as saved meal" and enters a name,
    - *then* a saved meal with the same items and values is created. Without a name it cannot be saved.
  - **AC-11.2:**
    - *Given* at least one saved meal,
    - *when* the user taps Add → Meal → "Use saved meal" and picks one,
    - *then* the meal form opens pre-filled with its items and values, ready to save.
  - **AC-11.3:**
    - *Given* a saved meal of 400 kcal and 20 g protein,
    - *when* the user sets servings to 1.5 before saving,
    - *then* every quantity and nutrient is multiplied by 1.5 (600 kcal, 30 g protein).
  - **AC-11.4:**
    - *Given* a meal logged from a saved meal,
    - *when* the saved meal is later edited,
    - *then* the already logged meal keeps its original values.
  - **AC-11.5:**
    - *Given* Settings → Saved meals,
    - *when* the user renames, edits or deletes a saved meal,
    - *then* the change is stored. Deleting it does not delete any meal already logged from it.
- **Dependencies:** US-10.

#### US-12 — Set daily nutrition targets

- **Epic:** EPIC-03 · **Priority:** Must have · **Spec:** FR-31, FR-33
- **Story:** As a user, I want to set my own daily targets for calories, macronutrients and selected micronutrients, so that I can track progress toward them.
- **Acceptance criteria:**
  - **AC-12.1:**
    - *Given* Settings → Targets,
    - *when* the user sets, changes or clears a target for kcal, protein, carbohydrates, fat or any of the 14 micronutrients,
    - *then* the new value (or "no target") is stored.
  - **AC-12.2:**
    - *Given* a fresh installation,
    - *when* the user opens Targets,
    - *then* every field is empty. The app works fully without any target.
  - **AC-12.3:**
    - *Given* a 2,000 kcal target since 1 March,
    - *when* the user changes it to 1,800 kcal on 10 March,
    - *then* days from 10 March on are compared with 1,800, and 1 – 9 March are still compared with 2,000.
  - **AC-12.4:**
    - *Given* a target changed twice on the same day,
    - *when* that day is viewed,
    - *then* the last value entered applies.
  - **AC-12.5:**
    - *Given* the Targets screen,
    - *when* it is shown,
    - *then* no value is suggested, calculated or pre-filled by the app.
  - **AC-12.6:**
    - *Given* a target field,
    - *when* the user enters 0 or a negative number,
    - *then* the message "Enter a number greater than 0." is shown and nothing is saved.
  - **AC-12.7:**
    - *Given* a calorie target of 1,500 and targets of 200 g protein and 250 g carbs,
    - *when* the user saves,
    - *then* the calorie check (SPEC §6.3) refuses them with its message and nothing is saved.
- **Dependencies:** none.

#### US-13 — Review daily nutrition against targets

- **Epic:** EPIC-03 · **Priority:** Must have · **Spec:** FR-32, NFR-05
- **Story:** As a user, I want to review my day's nutrition totals against my targets, so that I can see how my intake compares with what I planned.
- **Acceptance criteria:**
  - **AC-13.1:**
    - *Given* a day with meals,
    - *when* the user opens the nutrition review,
    - *then* it shows totals for kcal, macros and every micronutrient that has at least one recorded value that day.
  - **AC-13.2:**
    - *Given* a target of 2,000 kcal and 1,650 kcal consumed,
    - *when* the review is shown,
    - *then* it shows target 2,000, consumed 1,650, remaining 350. With 2,150 consumed it shows "exceeded by 150".
  - **AC-13.3:**
    - *Given* the hand-calculated test day in DESIGN §17.4,
    - *when* its records are entered,
    - *then* every total equals the hand-calculated value exactly.
  - **AC-13.4:**
    - *Given* the review is showing a day,
    - *when* a meal of that day is added, edited or deleted,
    - *then* the totals reflect the change on returning to the review.
  - **AC-13.5:**
    - *Given* a day with meals and supplement records that hold micronutrient values,
    - *when* the review is shown,
    - *then* each micronutrient total includes amount × value of every supplement, and kcal and macros include meals only. A supplement without a value for a nutrient does not make that total "incomplete".
  - **AC-13.6:**
    - *Given* the review is showing a day,
    - *when* a supplement of that day is added, edited or deleted,
    - *then* the totals reflect the change on returning to the review.
- **Dependencies:** US-10, US-12; US-21 for AC-13.5 and 13.6.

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

- **Epic:** EPIC-04 · **Priority:** Must have · **Spec:** FR-34, FR-35
- **Story:** As a user, I want to record an insulin event with its amount and time, so that it appears in my daily record.
- **Acceptance criteria:**
  - **AC-14.1:**
    - *Given* the insulin form,
    - *when* the user enters an amount between 0 and 100 units (decimals allowed, for example 4.5), a date/time, and optionally an insulin type/name and notes,
    - *then* the event is saved.
  - **AC-14.2:**
    - *Given* the insulin form,
    - *when* the amount is empty, 0, negative or above 100,
    - *then* the message "Enter an amount between 0 and 100 units." is shown and nothing is saved.
  - **AC-14.3:**
    - *Given* a saved insulin event,
    - *when* the user views its day,
    - *then* it appears at its time showing its units and type/name.
  - **AC-14.4:**
    - *Given* any situation (including a meal with carbohydrates logged just before),
    - *when* the insulin form opens,
    - *then* the amount field is empty. No amount is suggested, calculated, pre-filled or commented on anywhere in the app.
- **Dependencies:** US-01.

#### US-15 — Log an exercise session

- **Epic:** EPIC-04 · **Priority:** Must have · **Spec:** FR-36
- **Story:** As a user, I want to record an exercise or gym session, so that my physical activity is part of my daily record.
- **Acceptance criteria:**
  - **AC-15.1:**
    - *Given* the exercise form,
    - *when* the user picks an activity type (gym/strength, cardio, walking, other), optionally a custom name, a start date/time and a duration, and optionally intensity (low, moderate, high) and notes,
    - *then* the session is saved.
  - **AC-15.2:**
    - *Given* the exercise form,
    - *when* the duration is below 1 or above 600 minutes,
    - *then* the message "Enter a duration between 1 and 600 minutes." is shown and nothing is saved.
  - **AC-15.3:**
    - *Given* a saved session,
    - *when* the user views its day,
    - *then* it appears at its start time showing its type (or custom name) and duration.
- **Dependencies:** US-01.

#### US-16 — Log water intake and track a daily water target

- **Epic:** EPIC-04 · **Priority:** Must have · **Spec:** FR-37, FR-38
- **Story:** As a user, I want to quickly log water and see my progress toward a daily target, so that I stay aware of my hydration.
- **Acceptance criteria:**
  - **AC-16.1:**
    - *Given* the user is viewing today,
    - *when* they tap Add → Water → "250 ml" (or "500 ml"),
    - *then* that amount is saved immediately at the current time.
  - **AC-16.2:**
    - *Given* the water form,
    - *when* the user enters a custom amount above 0 and up to 5,000 ml,
    - *then* it is saved. Outside that range, "Enter an amount between 0 and 5,000 ml." is shown.
  - **AC-16.3:**
    - *Given* Settings → Targets,
    - *when* the user sets, changes or clears the daily water target,
    - *then* it is stored with the same dated rule as nutrition targets (AC-12.3).
  - **AC-16.4:**
    - *Given* water entries of 250 ml and 500 ml on a day with a 2,000 ml target,
    - *when* the user views that day,
    - *then* the day's total is 750 ml, shown as progress toward 2,000 ml.
  - **AC-16.5:**
    - *Given* a saved water entry,
    - *when* the user views its day,
    - *then* it appears on the timeline at its time with its amount.
- **Dependencies:** US-01.

#### US-17 — Log sleep

- **Epic:** EPIC-04 · **Priority:** Must have · **Spec:** FR-39, SPEC §10
- **Story:** As a user, I want to record when I slept, so that my sleep duration is part of my daily record.
- **Acceptance criteria:**
  - **AC-17.1:**
    - *Given* the sleep form,
    - *when* the user enters a start of 23:00 on 3 March and an end of 07:00 on 4 March,
    - *then* the record is saved with a duration of 8 h 0 min.
  - **AC-17.2:**
    - *Given* the sleep form,
    - *when* the end is not after the start, or the duration is over 24 h,
    - *then* "Wake time must be after sleep time." (or "Sleep can't be longer than 24 hours.") is shown and nothing is saved.
  - **AC-17.3:**
    - *Given* the record from AC-17.1,
    - *when* the user views 4 March,
    - *then* it is shown on that day (the wake-up day, SPEC OQ-13), positioned at its end time. It is not shown on 3 March.
  - **AC-17.4:**
    - *Given* an existing sleep record,
    - *when* the user saves another one whose time span overlaps it,
    - *then* "This overlaps another sleep record." is shown and nothing is saved.
  - **AC-17.5:**
    - *Given* the sleep form,
    - *when* the user adds notes (up to 500 characters),
    - *then* they are saved with the record.
- **Dependencies:** US-01.

#### US-18 — Log body weight

- **Epic:** EPIC-04 · **Priority:** Must have · **Spec:** FR-40
- **Story:** As a user, I want to record my body weight, so that I can keep a history of it.
- **Acceptance criteria:**
  - **AC-18.1:**
    - *Given* the weight form,
    - *when* the user enters a value in their chosen unit (kg or lb), a date/time and optional notes,
    - *then* it is saved.
  - **AC-18.2:**
    - *Given* the weight form,
    - *when* the value is outside 20 – 400 kg (or the same range in lb),
    - *then* a message is shown and nothing is saved.
  - **AC-18.3:**
    - *Given* a saved weight,
    - *when* the user views its day,
    - *then* it appears at its time with value and unit.
  - **AC-18.4:**
    - *Given* several weight records,
    - *when* the user opens Settings → Weight history,
    - *then* all of them are listed, newest first.
- **Dependencies:** US-01, US-28.

#### US-19 — View weight trend

- **Epic:** EPIC-04 · **Priority:** Could have · **Spec:** FR-41
- **Story:** As a user, I want to see my weight history on a simple chart, so that I can see how it has changed over time.
- **Acceptance criteria:**
  - **AC-19.1:**
    - *Given* weight records,
    - *when* the user opens the weight chart and picks a period (30 days, 90 days, 1 year or all),
    - *then* the chart shows the records in that period.
  - **AC-19.2:**
    - *Given* the chart,
    - *when* it is drawn,
    - *then* it shows only recorded values, with no trend line, projection or goal line.
- **Dependencies:** US-18.

#### US-20 — Log supplements and vitamins

- **Epic:** EPIC-04 · **Priority:** Must have · **Spec:** FR-42
- **Story:** As a user, I want to record supplements and vitamins I take, so that they appear in my daily record.
- **Acceptance criteria:**
  - **AC-20.1:**
    - *Given* the supplement form,
    - *when* the user enters a name, optionally an amount with unit (for example "1 capsule", "1000 IU"), a date/time and optional notes,
    - *then* it is saved. Without a name, "Please enter a name." is shown.
  - **AC-20.2:**
    - *Given* a saved supplement record,
    - *when* the user views its day,
    - *then* it appears at its time with name and amount.
  - **AC-20.3:**
    - *Given* the whole app,
    - *when* it is reviewed,
    - *then* it never recommends a supplement or an amount.
- **Dependencies:** US-01.

#### US-21 — Reuse saved supplements

- **Epic:** EPIC-04 · **Priority:** Should have · **Spec:** FR-43
- **Story:** As a user, I want a list of the supplements I take regularly, so that I can log how many I took with a few taps instead of typing everything.
- **Acceptance criteria:**
  - **AC-21.1:**
    - *Given* Settings → Saved supplements,
    - *when* the user saves a supplement with its usual amount and unit,
    - *then* it appears in the list.
  - **AC-21.2:**
    - *Given* a saved supplement,
    - *when* the user picks it in the supplement form,
    - *then* the form is pre-filled and can be adjusted before saving.
  - **AC-21.3:**
    - *Given* a supplement record logged from a saved supplement,
    - *when* the saved supplement is edited or deleted,
    - *then* the past record is unchanged.
  - **AC-21.4:**
    - *Given* a new install, or the first start after the update that adds the list,
    - *when* the user opens Settings → Saved supplements,
    - *then* the starter list of DESIGN §6.8 is there, with the amounts and units shown in it.
  - **AC-21.5:**
    - *Given* a starter entry that the user edited or deleted,
    - *when* the app is closed and opened again,
    - *then* the change is kept and the entry does not come back.
  - **AC-21.6:**
    - *Given* a saved supplement of 1 tablet picked in the supplement form,
    - *when* the user changes the amount to 2 and saves,
    - *then* the timeline shows its name and "2 tablets".
  - **AC-21.7:**
    - *Given* the form of a saved supplement,
    - *when* the user fills in any of the 14 micronutrients of SPEC FR-26 for one piece and saves,
    - *then* the values are kept and shown when the entry is opened again. If any value is filled in and the unit is empty, "This field is required." is shown.
  - **AC-21.8:**
    - *Given* a supplement logged from an entry with micronutrient values,
    - *when* its detail view is opened,
    - *then* it shows amount × value for each of them, and later changing or deleting the entry in the list does not change them.
  - **AC-21.9:**
    - *Given* the supplement form with micronutrient values from the list,
    - *when* the user changes the name or the unit, *then* the values are removed, because they belong to another product;
    - *when* the user empties the amount and saves, *then* "This field is required." is shown.
  - **AC-21.10:**
    - *Given* the form of a saved supplement,
    - *when* the user turns "Daily check" on or off and saves,
    - *then* today's dashboard shows or hides it with a tick box. For the starter entry Creatine it is on at first.
  - **AC-21.11:**
    - *Given* today's dashboard with an unticked daily check,
    - *when* the user ticks it,
    - *then* a supplement record is saved with the time now and the entry's usual amount, if it has one; it is on the timeline and the box is ticked.
  - **AC-21.12:**
    - *Given* a ticked daily check,
    - *when* the user unticks it and confirms the deletion, *then* the record is gone and the box is empty;
    - *when* they cancel, *then* nothing changes.
  - **AC-21.13:**
    - *Given* a daily check,
    - *when* a supplement with the same name is logged today with the supplement form, *then* the box is ticked;
    - *when* another day is selected, *then* no daily checks are shown;
    - *when* a new day starts, *then* the box is empty again.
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

- **Epic:** EPIC-05 · **Priority:** Must have · **Spec:** FR-44, FR-46
- **Story:** As a user, I want weekly and monthly summaries of my records, so that I can review my habits over longer periods.
- **Acceptance criteria:**
  - **AC-22.1:**
    - *Given* the Summaries tab,
    - *when* the user picks Week or Month and taps previous or next,
    - *then* the summary moves one period. A week is Monday – Sunday (SPEC OQ-14), and a month is a calendar month.
  - **AC-22.2:**
    - *Given* a period with data,
    - *when* the summary is shown,
    - *then* it contains: average daily kcal, protein, carbs and fat; average daily water; number of exercise sessions and total exercise minutes; average sleep duration; first and last weight in the period; number of supplement records.
  - **AC-22.3:**
    - *Given* a week where water was logged on 5 of 7 days,
    - *when* the summary is shown,
    - *then* average water is calculated over those 5 days only and labelled "avg over 5 of 7 days". The same rule applies to every average.
  - **AC-22.4:**
    - *Given* the hand-calculated test week in DESIGN §17.4,
    - *when* its records are entered,
    - *then* every summary figure equals the hand-calculated value.
  - **AC-22.5:**
    - *Given* any summary,
    - *when* it is shown,
    - *then* it contains no medical conclusions, scores, classifications or recommendations.
  - **AC-22.6:**
    - *Given* a period with no records,
    - *when* the summary is shown,
    - *then* it says "No records in this period."
- **Dependencies:** EPIC-03 and EPIC-04 logging stories.

#### US-23 — Include glucose in summaries ⚠

- **Epic:** EPIC-05 · **Priority:** Should have · **Spec:** FR-45, FR-46
- **Story:** As a user, I want weekly and monthly summaries to include basic glucose statistics, so that I can review glucose history together with my other records.
- **Acceptance criteria:**
  - **AC-23.1:**
    - *Given* a period with imported readings,
    - *when* the summary is shown,
    - *then* it shows the number of readings, the average, the lowest and highest value, and the number of days with readings.
  - **AC-23.2:**
    - *Given* the glucose unit setting,
    - *when* glucose statistics are shown,
    - *then* they use that unit.
  - **AC-23.3:**
    - *Given* glucose statistics,
    - *when* they are shown,
    - *then* no interpretation, classification (such as "in range") or advice is shown.
- **Dependencies:** US-06, US-22.

#### US-24 — Open a day from a summary

- **Epic:** EPIC-05 · **Priority:** Could have · **Spec:** FR-47
- **Story:** As a user, I want to open a specific day from a summary, so that I can look at the details behind the numbers.
- **Acceptance criteria:**
  - **AC-24.1:**
    - *Given* a weekly or monthly summary showing its days,
    - *when* the user taps a day,
    - *then* the dashboard opens on that day.
- **Dependencies:** US-01, US-22.

---

### EPIC-06 — Reminders, Settings and Data Persistence

| Field | Content |
|---|---|
| **Description** | Saving data reliably across app restarts, correcting mistakes (edit/delete), simple water, meal and daily-check reminders, basic settings such as units, and a clear statement that the app is not a medical tool. |
| **Objective** | Make the app trustworthy and easy to use every day. |
| **User value** | The user's records are safe and correctable, and gentle reminders help them keep logging. |
| **Related stories** | US-25, US-26, US-27, US-28, US-29 |

---

#### US-25 — Keep my records after closing the app

- **Epic:** EPIC-06 · **Priority:** Must have · **Spec:** FR-51, FR-52, NFR-04, SPEC §10.2
- **Story:** As a user, I want everything I record to still be there when I reopen the app, so that I can rely on it for my history.
- **Acceptance criteria:**
  - **AC-25.1:**
    - *Given* records of every type, saved meals, saved supplements, targets, reminder settings, unit settings and imported glucose,
    - *when* the database is closed and opened again,
    - *then* all of it is still present and unchanged.
  - **AC-25.2:**
    - *Given* records on the iPhone,
    - *when* the app is force-quit and reopened, and separately when the phone is restarted,
    - *then* all records are still present.
  - **AC-25.3:**
    - *Given* records on the iPhone,
    - *when* a newer build is installed over the app, and when the app is re-signed and reinstalled after the 7-day expiry,
    - *then* all records are still present.
  - **AC-25.4:**
    - *Given* any form,
    - *when* the user taps Save,
    - *then* the form closes and confirms only after the database reports success.
  - **AC-25.5:**
    - *Given* the database fails to write,
    - *when* the user taps Save,
    - *then* the message "Couldn't save. Please try again." is shown, the form stays open and everything typed is still there.
  - **AC-25.6:**
    - *Given* the database cannot be opened at launch,
    - *when* the app starts,
    - *then* it shows an error with a "Try again" button and never deletes, resets or recreates the existing database file.
  - **AC-25.7:**
    - *Given* a database created by an older build,
    - *when* a newer build with a changed structure opens it,
    - *then* the migration keeps every existing record.
- **Dependencies:** SPIKE-03.

#### US-26 — Edit or delete a record

- **Epic:** EPIC-06 · **Priority:** Must have · **Spec:** FR-09, FR-22, FR-53, FR-54
- **Story:** As a user, I want to correct or remove records I entered by mistake, so that my history stays accurate.
- **Description:** Not stated explicitly in the source documents. It is needed because accurate totals and reliable history are impossible if mistakes can't be fixed (decided, SPEC OQ-20).
- **Acceptance criteria:**
  - **AC-26.1:**
    - *Given* any manual record's detail view,
    - *when* the user taps Edit, changes a value and saves,
    - *then* the record shows the new value everywhere. For meals, items can be added, changed and removed.
  - **AC-26.2:**
    - *Given* any manual record's detail view,
    - *when* the user taps Delete,
    - *then* a confirmation dialog appears. "Delete" removes the record, and "Cancel" keeps it unchanged.
  - **AC-26.3:**
    - *Given* a record counted in the overview, nutrition review or a summary,
    - *when* it is edited or deleted,
    - *then* those figures reflect the change the next time they are shown.
  - **AC-26.4 ⚠:**
    - *Given* an imported glucose reading,
    - *when* it is shown anywhere,
    - *then* no Edit or Delete action is offered.
- **Dependencies:** logging stories (US-10, US-14 – US-20).

#### US-27 — Configure water, meal and daily-check reminders

- **Epic:** EPIC-06 · **Priority:** Must have · **Spec:** FR-48 – FR-50, SPEC §12
- **Story:** As a user, I want simple reminders to drink water, to log my meals and to tick off my daily supplements, so that I keep my records complete.
- **Acceptance criteria:**
  - **AC-27.1:**
    - *Given* Settings → Reminders,
    - *when* the user turns water reminders on and picks an interval (30, 60, 90, 120, 180 or 240 minutes) and active hours (for example 08:00 – 20:00),
    - *then* reminders are scheduled at each interval inside those hours, every day (08:00, 10:00 … 20:00 for 120 min).
  - **AC-27.2:**
    - *Given* Settings → Reminders,
    - *when* the user turns meal reminders on and sets one or more daily times (at most 6),
    - *then* a reminder is scheduled at each time, every day.
  - **AC-27.3:**
    - *Given* notification permission has never been requested,
    - *when* the user turns on their first reminder,
    - *then* iOS asks for permission. It is never asked earlier.
  - **AC-27.4:**
    - *Given* the user declined notification permission,
    - *when* they view Reminders,
    - *then* the screen says notifications are off and explains how to enable them in iOS Settings.
  - **AC-27.5:**
    - *Given* reminders are set up on the iPhone,
    - *when* the app is closed and the reminder time comes,
    - *then* the notification arrives.
  - **AC-27.6:**
    - *Given* any reminder,
    - *when* it is shown,
    - *then* its text is generic ("Time to drink some water", "Time to log your meal") and contains no health data. The only exception is the daily-check reminder, which may name the supplement (AC-27.10).
  - **AC-27.7:**
    - *Given* the reminder settings change, or the app is launched,
    - *when* the reminder service runs,
    - *then* all reminders of that kind are cancelled and rescheduled from the current settings.
  - **AC-27.8:**
    - *Given* the whole app,
    - *when* it is reviewed,
    - *then* there are no glucose-related reminders, alerts or notifications.
  - **AC-27.9:**
    - *Given* Settings → Reminders,
    - *when* the user turns the daily-check reminder on and picks a time,
    - *then* one reminder is scheduled for that time on each of the next 7 days. It is off until the user does this, and the screen says that it is renewed whenever the app is opened.
  - **AC-27.10:**
    - *Given* the daily-check reminder is on,
    - *when* exactly one daily check is open for a day, *then* the text is "Did you take your {name} today?";
    - *when* several are open, *then* it is "Did you take your supplements today?", without names.
  - **AC-27.11:**
    - *Given* the daily-check reminder is on,
    - *when* the last open daily check of today is ticked before the reminder time, *then* no reminder comes today, and the following days stay scheduled;
    - *when* it is unticked again before that time, *then* today's reminder is back.
- **Dependencies:** none.

#### US-28 — Choose measurement units

- **Epic:** EPIC-06 · **Priority:** Should have · **Spec:** FR-55, SPEC §9.3
- **Story:** As a user, I want to choose the units used for glucose, weight and water, so that values appear in the units I'm used to.
- **Acceptance criteria:**
  - **AC-28.1:**
    - *Given* a fresh installation,
    - *when* the user opens Settings → Units,
    - *then* glucose is mg/dL, weight is kg and water is ml. The alternatives are mmol/L, lb and fl oz (US).
  - **AC-28.2:**
    - *Given* a stored weight of 80 kg,
    - *when* the weight unit is switched to lb,
    - *then* it is displayed as 176.4 lb, and the stored value is still exactly 80 kg. Switching back shows 80.0 kg.
  - **AC-28.3:**
    - *Given* the weight unit is lb,
    - *when* the user enters 176.4 lb,
    - *then* it is stored as kg (80.01 kg) and shown as 176.4 lb.
  - **AC-28.4:**
    - *Given* the conversion rules in DESIGN §6.5,
    - *when* any glucose, weight or water value is displayed,
    - *then* it is converted and rounded exactly as those rules state.
- **Dependencies:** none.

#### US-29 — See that the app is not medical advice

- **Epic:** EPIC-06 · **Priority:** Should have · **Spec:** FR-56, NFR-10
- **Story:** As a user, I want a clear statement of what the app is and isn't, so that I never mistake it for a medical tool.
- **Acceptance criteria:**
  - **AC-29.1:**
    - *Given* the app's first launch,
    - *when* it opens,
    - *then* a welcome screen states that the app is a personal tracking tool, does not provide medical advice and does not replace the Dexcom app. The dashboard is reached only after the user taps "I understand".
  - **AC-29.2:**
    - *Given* the user has tapped "I understand",
    - *when* the app is opened again,
    - *then* the welcome screen is not shown again.
  - **AC-29.3:**
    - *Given* Settings → About,
    - *when* the user opens it,
    - *then* the same statement is shown.
  - **AC-29.4:**
    - *Given* all text the app can display (`lib/strings.dart`),
    - *when* it is checked,
    - *then* it contains none of the forbidden medical terms listed in DESIGN §17.5.
- **Dependencies:** none.

---

## 5. Won't have for the MVP

Excluded on purpose, based on the non-goals in `project.md` and `project_context.md`:

| Item | Reason |
|---|---|
| Real-time glucose monitoring, glucose alerts or glucose reminders | Non-goal; the Dexcom app does this. |
| Insulin dose recommendations or calculators | Non-goal; safety. |
| Glucose prediction, trend analysis, target-range bands, medical interpretation, diagnosis | Non-goal. |
| AI health recommendations | Non-goal. |
| Food photo recognition, barcode scanning, food database | Non-goal. |
| Automatic import of workouts, sleep, weight etc. from Apple Health or other apps | Non-goal ("automatically import every possible health activity"); listed as a future extension. |
| Writing data to Apple Health | Not requested; keeps permissions minimal. |
| Multiple users, accounts, social features, sharing | Non-goal. |
| Advanced workout planning | Non-goal. |
| Data export, cloud sync across devices | Future extensions in `project.md`. |
| In-app lock (Face ID / passcode) | Not in the MVP; the iPhone's own lock is relied on (SPEC OQ-15). |

---

## 6. Traceability summary

| Story | Epic | Priority | ⚠ HealthKit | Spec requirements | Criteria | Build step (DESIGN §18) |
|---|---|---|---|---|---|---|
| US-01 | EPIC-01 | Must | AC-01.8 only | FR-01 – FR-06, FR-09, FR-20, NFR-06 | AC-01.1 – 01.10 | 4 (AC-01.6: 5; AC-01.7: 6; AC-01.4 completed in 7–10; AC-01.8: 17) |
| US-02 | EPIC-01 | Must | AC-02.4 only | FR-07 | AC-02.1 – 02.6 | 13 (AC-02.4 in 17) |
| US-03 | EPIC-01 | Must | No | FR-08 | AC-03.1 – 03.6 | 5 (AC-03.1 completed in 7–10) |
| US-04 | EPIC-01 | Could | No | FR-10 | AC-04.1 – 04.3 | 24 |
| US-05 | EPIC-02 | Must | **Yes** | FR-11, FR-12 | AC-05.1 – 05.5 | 16 |
| US-06 | EPIC-02 | Must | **Yes** | FR-13 – FR-15, FR-22 | AC-06.1 – 06.7 | 15 (AC-06.5 in 17) |
| US-07 | EPIC-02 | Must | **Yes** | FR-16 – FR-18 | AC-07.1 – 07.6 | 15 (logic), 17 (display) |
| US-08 | EPIC-02 | Must | **Yes** | FR-19, FR-20, FR-23 | AC-08.1 – 08.5 | 17 |
| US-09 | EPIC-02 | Should | **Yes** | FR-21 | AC-09.1 – 09.3 | 23 |
| US-10 | EPIC-03 | Must | No | FR-24 – FR-27 | AC-10.1 – 10.12 | 10, 14a |
| US-11 | EPIC-03 | Must | No | FR-28 – FR-30 | AC-11.1 – 11.5 | 11 |
| US-12 | EPIC-03 | Must | No | FR-31, FR-33 | AC-12.1 – 12.7 | 12, 14a |
| US-13 | EPIC-03 | Must | No | FR-32 | AC-13.1 – 13.6 | 13 (AC-13.5, 13.6: 22a) |
| US-14 | EPIC-04 | Must | No | FR-34, FR-35 | AC-14.1 – 14.4 | 7 |
| US-15 | EPIC-04 | Must | No | FR-36 | AC-15.1 – 15.3 | 7 |
| US-16 | EPIC-04 | Must | No | FR-37, FR-38 | AC-16.1 – 16.5 | 4–5 (logging), 12 (target), 13 (progress) |
| US-17 | EPIC-04 | Must | No | FR-39 | AC-17.1 – 17.5 | 8 |
| US-18 | EPIC-04 | Must | No | FR-40 | AC-18.1 – 18.4 | 8 (lb input: 14) |
| US-19 | EPIC-04 | Could | No | FR-41 | AC-19.1 – 19.2 | 25 |
| US-20 | EPIC-04 | Must | No | FR-42 | AC-20.1 – 20.3 | 9 |
| US-21 | EPIC-04 | Should | No | FR-43 | AC-21.1 – 21.13 | 22 (AC-21.7 – 21.9: 22a; AC-21.10 – 21.13: 22b) |
| US-22 | EPIC-05 | Must | No | FR-44, FR-46 | AC-22.1 – 22.6 | 18 |
| US-23 | EPIC-05 | Should | **Yes** | FR-45 | AC-23.1 – 23.3 | 19 |
| US-24 | EPIC-05 | Could | No | FR-47 | AC-24.1 | 26 |
| US-25 | EPIC-06 | Must | No | FR-51, FR-52, NFR-04 | AC-25.1 – 25.7 | 3 (database), 4 (open error), 5 (forms, iPhone check), 7+ (migrations) |
| US-26 | EPIC-06 | Must | AC-26.4 only | FR-53, FR-54 | AC-26.1 – 26.4 | 6 (AC-26.3: 13, 18; AC-26.4: 17) |
| US-27 | EPIC-06 | Must | No | FR-48 – FR-50 | AC-27.1 – 27.11 | 20 (AC-27.9 – 27.11: 22b) |
| US-28 | EPIC-06 | Should | No | FR-55 | AC-28.1 – 28.4 | 14 |
| US-29 | EPIC-06 | Should | No | FR-56 | AC-29.1 – 29.4 | 21 (AC-29.4 from step 1) |

**Build order:** the authoritative order is [`DESIGN.md`](DESIGN.md) §18, where each step is one `/implement` run. In short:
1. Prove the risky parts first: build pipeline, HealthKit and storage.
2. Build the first end-to-end slice: log water, see it on the timeline, and confirm it is still there after a restart.
3. Add the remaining logging types one or two at a time.
4. Then nutrition, targets and the overview.
5. Then units, glucose, summaries, reminders and the disclaimer.
6. Should- and Could-have stories come last.

---

## 7. Tasks per user story

These follow the course format: *initiative → epic → user story → tasks*. Each task is small enough to be implemented and checked on its own. The AI agent implements **one build step at a time** (DESIGN §18). Every task that adds behaviour also adds the tests listed for its criteria in DESIGN §17.3.

Component names (Timeline service, repositories, etc.) refer to [`DESIGN.md`](DESIGN.md) §3.

### Spikes

| Task | Description | Step |
|---|---|---|
| T-S2.1 | Flutter project created on Windows with the pinned Flutter version; `flutter test` passes. | 0 (install), 1 |
| T-S2.2 | GitHub Actions workflow that builds the iOS `.ipa` (ad-hoc signed with the HealthKit entitlement since step 2); second workflow that runs the tests. | 1 |
| T-S2.3 | Install the `.ipa` on the iPhone with Impactor and a separate free Apple ID. | 1 (owner) |
| T-S2.4 | Add the HealthKit entitlement and usage text, rebuild and confirm the Health permission prompt appears. | 2 |
| T-S1.1 | Read and show the last 24 h of Dexcom glucose readings on the iPhone. | 2 |
| T-S1.2 | Read 90 days of readings; record count, timing, source names and observed delay. | 2 (owner) |
| T-S3.1 | Set up `drift`; save, read, update and delete test records including a transaction, in Windows tests. | 3 |
| T-S3.2 | Confirm stored data survives force-quit, phone restart and a reinstall on the iPhone. | 5 (owner) |
| T-S0.1 | Write up each spike's result in `docs/spikes/` and update `SPEC.md` / `DESIGN.md` if needed. | 2, 3, 5 |

### EPIC-01 — Daily Dashboard and Timeline

| Story | Tasks | Step |
|---|---|---|
| US-01 View a day's timeline | T-01.1 Timeline service: collect one day's records of all types and sort them (§3, sort rules §6.6) · T-01.2 Dashboard screen with the timeline list · T-01.3 Date navigation (previous/next day, date picker, Today) · T-01.4 Empty-day view with an "Add" shortcut · T-01.5 A timeline item layout for each record type, added with the type's step | 4 (T-01.5: 5, 7–10) |
| US-02 Daily overview | T-02.1 Overview panel: nutrition and water against targets · T-02.2 Glucose status line ⚠ · T-02.3 Overview refreshes automatically when records change | 13 (T-02.2: 17) |
| US-03 Add from dashboard | T-03.1 "Add" button and entry-type chooser · T-03.2 Default date/time rules and future-time check for new entries | 5 |
| US-04 Filter timeline | T-04.1 Type filter control, filtered timeline view, "Filter on" indicator | 24 |

### EPIC-02 — Glucose History and Apple Health Integration ⚠

| Story | Tasks | Step |
|---|---|---|
| US-05 Allow glucose access | T-05.1 HealthKit entitlement and usage text (done in step 2, kept) · T-05.2 Connect screen with explanation before the permission prompt · T-05.3 Apple Health status in Settings | 16 |
| US-06 Import history | T-06.1 Glucose readings table with unique HealthKit ID · T-06.2 HealthKit adapter: read blood glucose for a date range · T-06.3 Initial 90-day import in 7-day batches | 15 |
| US-07 Freshness and gaps | T-07.1 Refresh on app open, on return to foreground and on request (48 h overlap window) · T-07.2 Store sync status (last success, newest reading, last error) · T-07.3 Show status, delay note and neutral "no data" message | 15 (T-07.3: 17) |
| US-08 Day glucose graph | T-08.1 Day chart with gaps shown as breaks · T-08.2 Tap to see one reading · T-08.3 Chart on the dashboard above the timeline, Glucose tab | 17 |
| US-09 Multi-day glucose | T-09.1 Week/month chart (simplified for drawing) · T-09.2 Open a day from the chart | 23 |

### EPIC-03 — Nutrition Tracking

| Story | Tasks | Step |
|---|---|---|
| US-10 Log a meal | T-10.1 Meal and meal-item tables and repository · T-10.2 Meal form and food item form with validation · T-10.3 Nutrition calculator: meal totals with "incomplete" and "not recorded" · T-10.4 Simple meal form (name and nutrition on one form) and the calorie check | 10 (T-10.4: 14a) |
| US-11 Saved meals | T-11.1 Saved meal tables and repository · T-11.2 "Use saved meal" picker with a servings multiplier (copies values) · T-11.3 "Save as saved meal" and a screen to rename, edit and delete saved meals | 11 |
| US-12 Nutrition targets | T-12.1 Dated targets tables and the "target in effect on a date" lookup · T-12.2 Targets screen (nutrition and water) · T-12.3 Calorie check on the targets | 12 (T-12.3: 14a) |
| US-13 Review vs targets | T-13.1 Daily nutrition totals · T-13.2 Nutrition review view (consumed / target / remaining or exceeded) | 13 |

### EPIC-04 — Lifestyle and Health Logging

| Story | Tasks | Step |
|---|---|---|
| US-14 Insulin | T-14.1 Insulin events table and repository · T-14.2 Insulin form (empty amount, never suggested) · T-14.3 Timeline item | 7 |
| US-15 Exercise | T-15.1 Exercise sessions table and repository · T-15.2 Exercise form · T-15.3 Timeline item | 7 |
| US-16 Water + target | T-16.1 Water intake table and repository · T-16.2 Water form with quick-add buttons · T-16.3 Water target (with nutrition targets) · T-16.4 Water progress display | 3, 5 (T-16.3: 12; T-16.4: 13) |
| US-17 Sleep | T-17.1 Sleep records table and repository (assigned to the wake-up day) · T-17.2 Sleep form with start/end, 24 h and overlap checks · T-17.3 Timeline item | 8 |
| US-18 Weight | T-18.1 Weight table and repository · T-18.2 Weight form · T-18.3 Weight history list | 8 |
| US-19 Weight chart | T-19.1 Weight chart for a chosen period | 25 |
| US-20 Supplements | T-20.1 Supplement intake table and repository · T-20.2 Supplement form · T-20.3 Timeline item | 9 |
| US-21 Saved supplements | T-21.1 Saved supplements table with the starter list, list screen and quick-log picker · T-21.2 Micronutrients per piece, counted in the daily totals · T-21.3 Daily check on today's dashboard | 22, 22a, 22b |

### EPIC-05 — Progress Summaries and Reports

| Story | Tasks | Step |
|---|---|---|
| US-22 Week/month summaries | T-22.1 Summary service: averages, counts and "n of N days" coverage · T-22.2 Summaries screen with week/month switch and period navigation | 18 |
| US-23 Glucose in summaries ⚠ | T-23.1 Glucose statistics in the summary service · T-23.2 Show them on the summaries screen | 19 |
| US-24 Open a day from a summary | T-24.1 Tapping a day opens the dashboard on that date | 26 |

### EPIC-06 — Reminders, Settings and Data Persistence

| Story | Tasks | Step |
|---|---|---|
| US-25 Records persist | T-25.1 Database with versioned migrations and the "never reset" rule · T-25.2 Forms close only after a successful save; show an error otherwise · T-25.3 iPhone persistence check (force-quit, restart, reinstall) | 3 (T-25.2: 5; T-25.3: 5 owner) |
| US-26 Edit/delete | T-26.1 Entry detail view with Edit and Delete · T-26.2 Delete confirmation dialog · T-26.3 Imported glucose shown without Edit/Delete ⚠ | 6 (T-26.3: 17) |
| US-27 Reminders | T-27.1 Reminder settings table and screen · T-27.2 Ask for notification permission when a reminder is first enabled · T-27.3 Reminder service: cancel and reschedule local notifications · T-27.4 Daily-check reminder | 20 (T-27.4: 22b) |
| US-28 Units | T-28.1 Units setting screen · T-28.2 Units formatter for display and input conversion | 14 |
| US-29 Disclaimer | T-29.1 Welcome screen shown until acknowledged · T-29.2 About screen in Settings · T-29.3 Forbidden-terms test over `strings.dart` | 21 (T-29.3: 1) |
