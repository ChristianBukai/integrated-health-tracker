# Initiative — Integrated Health Tracker

> **Status:** v1.2 (2026-12-15). Accepted with `SPEC.md` on 2026-11-27. The history of changes is in git.
>
> **Based on:** [`project.md`](project.md) and [`project_context.md`](project_context.md). Where this document adds something not stated in those files, it is marked *(proposed)*.
> **Related documents:** [`EPICS_AND_USER_STORIES.md`](EPICS_AND_USER_STORIES.md) · [`SPEC.md`](SPEC.md) · [`DESIGN.md`](DESIGN.md)

---

## INIT-01 — One personal timeline for glucose history and daily lifestyle

> **Initiative in one sentence:** Review a whole day — glucose history, meals, insulin, exercise, water, sleep, weight and supplements — in **one** iPhone app instead of several.
>
> **Measurable target:** reduce the number of apps needed to review one day from **4** to **1**, with the owner logging in the app on **14 consecutive days**, by **31 March 2027**.
>
> *How the numbers were chosen (the owner asked Claude to set them, and may adjust them):*
> - **4 apps today:** the source documents name four places a day is currently spread over: the Dexcom app (glucose), a nutrition app, a fitness app, and other tools or notes (water, sleep, weight, insulin, supplements).
> - **31 March 2027:** the build has 30 small steps (DESIGN §18). At about two steps a week, the app is complete by mid-March 2027, which leaves the 14 days of real use to finish by the end of March.
> - **Check:** on 31 March 2027, the owner can review a whole day using only this app, and has 14 consecutive days with at least one entry (MC-18 in `docs/MANUAL_CHECKS.md`).

### What an initiative is (and is not)

An **initiative** is the single, high-level goal that all the work serves. It answers *"why are we building this, and how will we know it worked?"* It is deliberately **not** a list of features — features live in the epics and user stories that break this initiative down.

### Problem being addressed

People who monitor glucose and also track their lifestyle use several separate tools: a continuous glucose monitoring (CGM) app for glucose, a nutrition app for meals and calories, fitness apps for exercise, and other tools (or nothing at all) for water, sleep, weight, insulin events and supplements.

Because the information is fragmented:

- it is inconvenient to review a single day as a whole;
- historical review requires jumping between apps;
- it is hard to see different activities *in the context of the same day* (for example, a meal, an insulin event and a gym session alongside that day's glucose history).

### Target users

- **Primary (and only, for the MVP):** one individual — the project owner — who uses a Dexcom G6 with an iPhone 16 Pro and wants to review historical glucose readings alongside nutrition, exercise and other daily habits.
- **Broader audience (future, not MVP):** individuals who use continuous glucose monitoring and want a unified personal overview of their daily records.

The application is for individual personal use. It is not a social, clinical or multi-user product.

### Desired outcome

The user can open the iPhone app, pick any day, and see **in one chronological timeline** what happened that day — glucose history (where available), meals and nutrition, insulin events, exercise, water, sleep, weight and supplements — and can review progress toward personal targets over days, weeks and months.

### Product value

| Value | Explanation |
|---|---|
| **Centralisation** | One place to record and review information that currently lives in several apps. |
| **Daily context** | Events are shown together on the same timeline, making a day easier to review. |
| **Convenient history** | Past days, weeks and months can be reviewed without reconstructing them from multiple sources. |
| **Personal targets** | Simple, user-defined targets (nutrition, water) make daily progress visible. |
| **Learning value** | The project is also a vehicle for the owner to learn AI-assisted software development, so a small, well-documented, incremental build is itself a goal. |

There is no commercial goal; "value" here means personal usefulness and learning.

### Scope boundaries

**In scope (MVP):**

- Daily dashboard with a unified chronological timeline (the central feature).
- Historical glucose import and visualisation via Dexcom G6 → Apple Health → app.
- Manual meal and nutrition logging: calories, macronutrients, selected micronutrients, saved meals, personal daily targets.
- Manual logging of insulin events, exercise, water intake, sleep, body weight and supplements.
- Daily, weekly and monthly summaries.
- Basic water and meal-logging reminders.
- Persistent storage of all records across app restarts.

**Out of scope (explicit non-goals):**

- Real-time glucose monitoring or alerts; replacing the Dexcom app.
- Recommending insulin doses or any treatment decision.
- Diagnosing conditions, medical advice, glucose prediction, automated medical interpretation, AI health recommendations.
- Food photo recognition, barcode scanning, a comprehensive food database.
- Automatically importing every possible health activity (e.g., workouts or sleep from other platforms).
- Social features or multiple user accounts.
- Advanced workout planning.

**Important limitation:** Dexcom shares glucose data to Apple Health with a delay of up to about **three hours**. The app therefore always shows *historical* glucose, never the current value.

### Key dependencies and risks

These were tested first, in build steps 1 – 5, before any feature that depends on them.

| ID | Dependency / risk | Why it matters | Status |
|---|---|---|---|
| R-1 | **Reading Dexcom glucose from Apple Health.** | All glucose features depend on it. | ✅ Works ([SPIKE-01](docs/spikes/SPIKE-01.md)). |
| R-2 | **No Mac, zero cost, no App Store** *(owner decision)*. The app is written in Flutter, built on a free cloud Mac (GitHub Actions) and installed with a free Apple ID. | The Apple Health permission must survive installing, and the app must be reinstalled every 7 days. | ✅ Works with the install tool **Impactor**. Impactor is no longer maintained, so it gets no more fixes ([SPIKE-02](docs/spikes/SPIKE-02.md)). |
| R-3 | **Data is stored only on the phone** (SQLite through `drift`). | Data persistence is a core requirement. There is no backup in the MVP; the owner accepted the risk of loss (SPEC OQ-6). | ✅ Data survives a force-quit, a phone restart and newer builds. Still open: the weekly reinstall (MC-06, [SPIKE-03](docs/spikes/SPIKE-03.md)). |

### Success criteria

Criteria 1–7 come directly from `project.md`. Criteria 8–10 are *(proposed)* measurable additions, in use as checks: 8 is manual check MC-14, 9 is the measurable target above (MC-18), and 10 is checked by the forbidden-terms test and the review checks R-01 – R-08 (DESIGN §17.5, §17.6).

| # | Criterion | How it is checked |
|---|---|---|
| 1 | The main dashboard displays a chronological daily timeline. | Demo: entries of every type appear in time order for a selected day. |
| 2 | Meals, insulin events and lifestyle activities can be logged and reviewed. | Each record type can be created, viewed, edited and deleted. |
| 3 | Nutrition totals and progress toward personal targets are calculated correctly. | Totals match a hand-calculated test day exactly. |
| 4 | Historical glucose readings can be imported and displayed. | Readings in the app match those shown in Apple Health for the same period. |
| 5 | Historical records remain available after closing and reopening the app. | Force-quit and reopen, and restart the phone; all records are still present. |
| 6 | Basic reminders work as configured. | Water and meal reminders arrive at the configured times. |
| 7 | The application can be demonstrated on an iPhone. | Installed and running on the owner's iPhone 16 Pro. |
| 8 *(proposed)* | Logging is quick enough for daily use. | A common entry (e.g., water, saved meal) can be logged in under 30 seconds. |
| 9 *(proposed)* | The app is genuinely used. | The owner uses the app to log at least one entry per day for 14 consecutive days. |
| 10 *(proposed)* | Non-goals are respected. | Review confirms no dose recommendations, predictions, medical interpretations or real-time alerts exist anywhere in the app. |

### Breakdown

This initiative is delivered through six epics:

| Epic | Title |
|---|---|
| EPIC-01 | Daily Dashboard and Timeline |
| EPIC-02 | Glucose History and Apple Health Integration |
| EPIC-03 | Nutrition Tracking |
| EPIC-04 | Lifestyle and Health Logging |
| EPIC-05 | Progress Summaries and Reports |
| EPIC-06 | Reminders, Settings and Data Persistence |

Details: [`EPICS_AND_USER_STORIES.md`](EPICS_AND_USER_STORIES.md).
