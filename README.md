# Integrated Health Tracker

A personal iPhone app that puts a whole day on **one timeline**: Dexcom G6 glucose history (read from Apple Health) next to manually logged meals, insulin, exercise, water, sleep, weight and supplements. It also shows nutrition and water against personal targets, weekly and monthly summaries, and water and meal reminders.

It is a record-keeping tool for one person, not a medical device. It never suggests insulin doses, predicts glucose or interprets health values.

## Status (2026-12-21)

| | |
|---|---|
| **Built** | Build steps 0 – 21 of 32 ([`DESIGN.md`](DESIGN.md) §18), including steps 14a and 21a. Every Must-have feature is in the app and runs on the owner's iPhone 16 Pro. The new app icon (21a) has not been installed on the phone yet. |
| **Next** | Steps 22 – 26, including 22a and 22b (Should and Could features), then step 27, the final check on the iPhone. |
| **Technical tests** | All three passed, with limitations: [Apple Health](docs/spikes/SPIKE-01.md), [build and install](docs/spikes/SPIKE-02.md), [storage](docs/spikes/SPIKE-03.md). Still open: whether data survives the weekly re-sign (MC-06). |
| **Phone checks** | [`docs/MANUAL_CHECKS.md`](docs/MANUAL_CHECKS.md): MC-01 – MC-13 passed except the last part of MC-06; MC-14 – MC-18 come with steps 22 and 27. |
| **Goal** | Review a day in 1 app instead of 4, with 14 consecutive days of real use, by 31 March 2027 ([`INITIATIVE.md`](INITIATIVE.md)). |

## How it is built (zero cost, no Mac)

- **Flutter 3.47.9** (Dart), written and tested on a Windows PC. The app is in [`app/`](app/).
- **Local SQLite database** through `drift`. All data stays on the phone; there is no server and no account.
- **iPhone builds** run on GitHub Actions' free macOS runner, started by hand (Actions → **iOS build** → **Run workflow**).
- **Install:** the `.ipa` is signed with a separate free Apple ID and installed from Windows with **Impactor**. The app must be reinstalled every 7 days.
- **AI-assisted development:** Claude Code builds one step at a time with the `/implement` pipeline. An implementer writes the code and tests, and a separate verifier checks them against the design.

Exact versions of every tool and package: [`DESIGN.md`](DESIGN.md) §11.2.

## Documents

Read them in this order:

| Document | What it answers |
|---|---|
| [`INITIATIVE.md`](INITIATIVE.md) | **Why:** the goal, the measurable target and the success criteria. |
| [`SPEC.md`](SPEC.md) | **What** the app must do: functions, requirements, validation messages, constraints and what is out of scope. |
| [`EPICS_AND_USER_STORIES.md`](EPICS_AND_USER_STORIES.md) | User stories US-01 – US-29 with acceptance criteria in *Given / When / Then* form. They are the test plan. |
| [`DESIGN.md`](DESIGN.md) | **How** it is built: architecture, data model, rules, tests, and the build steps (§18). §0 says what to read for one step. |
| [`CLAUDE.md`](CLAUDE.md) | Rules for the AI agents: commands, hard rules, which document wins in a conflict. |
| [`docs/GETTING_STARTED.md`](docs/GETTING_STARTED.md) | Setting up the PC, building, and installing on the iPhone. |
| [`docs/MANUAL_CHECKS.md`](docs/MANUAL_CHECKS.md) | The checklist for things only the iPhone can show. |
| [`docs/spikes/`](docs/spikes/) | Results of the three technical tests. |
| [`project.md`](project.md), [`project_context.md`](project_context.md) | The project brief and the background: purpose, limits and working principles. |

If two documents disagree, `SPEC.md` wins over `DESIGN.md`, and both win over the code.

## Running it

Run these in PowerShell from the `app` folder ([`DESIGN.md`](DESIGN.md) §17.2 has the full list):

```powershell
flutter pub get
flutter analyze
flutter test
```

Every push also runs `flutter analyze` and `flutter test` on GitHub (the **Tests** workflow).

- **On the PC (optional preview):** `flutter run -d windows`. It needs Visual Studio Community and Windows Developer Mode. Apple Health and reminders don't work on the PC.
- **On the iPhone:** [`docs/GETTING_STARTED.md`](docs/GETTING_STARTED.md), Part F.

## Rules that never change

- **Zero cost:** free tools only, free Apple ID, no App Store, no TestFlight.
- **No medical features:** no dose suggestions, predictions, alerts, diagnoses or interpretations.
- **No real health data** in the repository, tests or AI prompts. Tests use invented data.
- **No secrets** in the repository: no Apple ID, passwords, certificates or signing files.
