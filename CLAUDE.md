# Project rules — Integrated Health Tracker

A personal iPhone app that puts Dexcom G6 glucose history (via Apple Health) and manually logged meals, insulin, exercise, water, sleep, weight and supplements on one daily timeline.

## Source of truth

| Document | Role |
|---|---|
| `SPEC.md` | **What** to build. v1.2, approved by the owner. Functions 1.1–6.5, FR/NFR requirements, validation messages, constraints, out of scope. |
| `DESIGN.md` | **How** to build it. v1.2, approved. Reading guide (§0), architecture, data model with column types (§6.4), calculation/time/unit rules (§6.5–6.7), pinned versions (§11.2), project structure (§16), tests and the criterion-to-test map (§17), implementation steps and progress (§18). |
| `EPICS_AND_USER_STORIES.md` | User stories US-01 – US-29, acceptance criteria `AC-xx.y` in Given/When/Then form (= the test plan), spike results, tasks. |
| `INITIATIVE.md` | Why: goal, measurable target and success criteria. |
| `docs/MANUAL_CHECKS.md` | The owner's checklist for things only the iPhone can show (MC-01 – MC-18). |
| `docs/spikes/SPIKE-01.md` – `SPIKE-03.md` | Results of the three technical tests: HealthKit, build and install, storage. |
| `docs/GETTING_STARTED.md` | The owner's setup guide and the build-and-install routine. |
| `project.md`, `project_context.md` | The project brief and the background (purpose, limits, principles). Updated to the current state on 2026-12-15; the originals are in git history. |

**Which document wins:** if two documents disagree, `SPEC.md` wins over `DESIGN.md`, and both win over the code. Do not contradict these documents. If something is missing or conflicts, stop and ask the owner.

**Don't read everything.** The documents are about 43,000 words. For one build step, read what `DESIGN.md` §0 lists for it.

## Working with the owner

The owner is learning software development and AI-assisted development.
- Explain decisions and results in plain language; don't assume programming vocabulary.
- Work in small steps. Implementation runs only through `/implement DESIGN.md <step>`, one step at a time (DESIGN.md §18).
- Clearly separate what was verified (tests ran, works on the phone) from what is assumed.
- Commit before each `/implement` run. Never push or merge without being asked.

## Hard rules

- **Zero cost.** No paid services, plans, subscriptions or memberships. Free Apple ID only. No App Store, no TestFlight.
- **No medical features.** Never suggest, calculate or pre-fill insulin doses. No glucose predictions, alerts, diagnoses or medical interpretations. Summaries are descriptive only.
- **No real health data** in the repository, tests, fixtures or AI prompts. Use synthetic data. Spike write-ups contain counts and timings, never glucose values.
- **No secrets** in the repository: no Apple ID, passwords, certificates, provisioning profiles or keys.
- Keep the MVP scope: anything in SPEC "Out of scope" stays out.
- **Pinned versions** (DESIGN §11.2): don't change a version or add a package that isn't listed. That is a design change for the owner.

## Coding rules (for every agent step)

- Commands, run from `app/`:
  - `flutter pub get`
  - `dart run build_runner build --delete-conflicting-outputs` (after table changes)
  - `dart run drift_dev make-migrations` (after raising the schema version)
  - `flutter analyze`
  - `flutter test`
  - Details are in DESIGN §17.2.
- **Test names start with the acceptance-criterion ID** they check, e.g. `test('AC-10.5 meal total is the sum of its items', …)`. Every automated criterion in a step's scope must have one (DESIGN §17.3).
- All user-visible text goes in `lib/strings.dart`. The forbidden-terms test (DESIGN §17.5) must stay green.
- The database is never reset or recreated. Migrations only add (DESIGN §9.2).
- Generated `*.g.dart` files and `pubspec.lock` are committed.

## Environment

- **Windows PC, no Mac.** The shell is PowerShell. iOS builds happen only on GitHub Actions (free macOS runner, started manually). Installing on the iPhone (with **Impactor**, not Sideloadly, which removes the HealthKit permission) and anything with an Apple ID is done by the owner, not by an agent.
- **Flutter 3.47.9** at `C:\src\flutter`. The app lives in `app/` (DESIGN §16).
- **Git for Windows** is installed (`C:\Program Files\Git\cmd\git.exe`). A shell opened before it was installed may not have it on PATH; use the full path then.
