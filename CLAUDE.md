# Project rules — Integrated Health Tracker

A personal iPhone app that puts Dexcom G6 glucose history (via Apple Health) and manually logged meals, insulin, exercise, water, sleep, weight and supplements on one daily timeline.

## Source of truth

| Document | Role |
|---|---|
| `SPEC.md` | **What** to build. v1.0, approved by the owner. Functions 1.1–6.4, FR/NFR requirements, constraints, out of scope. |
| `DESIGN.md` | **How** to build it. v1.0, approved. Architecture, data model, internal API, project structure, test commands, implementation order. |
| `EPICS_AND_USER_STORIES.md` | User stories, acceptance criteria (= the test plan), tasks. |
| `INITIATIVE.md` | Why: goal and success criteria. |
| `project.md`, `project_context.md` | Original background. Never modify `project.md`. Where `project_context.md` names FlutterFlow, it is superseded by SPEC §16 (Flutter, zero cost). |

Do not contradict these documents. If something is missing or conflicts, stop and ask the owner.

## Working with the owner

The owner is learning software development and AI-assisted development.
- Explain decisions and results in plain language; don't assume programming vocabulary.
- Work in small steps. Implementation runs only through `/implement DESIGN.md <step>`, one step at a time (DESIGN.md §18).
- Clearly separate what was verified (tests ran, works on the phone) from what is assumed.
- Commit before each `/implement` run. Never push or merge without being asked.

## Hard rules

- **Zero cost.** No paid services, plans, subscriptions or memberships. Free Apple ID only. No App Store, no TestFlight.
- **No medical features.** Never suggest, calculate or pre-fill insulin doses. No glucose predictions, alerts, diagnoses or medical interpretations. Summaries are descriptive only.
- **No real health data** in the repository, tests, fixtures or AI prompts. Use synthetic data.
- **No secrets** in the repository: no Apple ID, passwords, certificates, provisioning profiles or keys.
- Keep the MVP scope: anything in SPEC "Out of scope" stays out.

## Environment

- **Windows PC, no Mac.** The shell is PowerShell. iOS builds happen only on GitHub Actions (free macOS runner). Installing on the iPhone (sideloading) and anything with an Apple ID is done by the owner, not by an agent.
- **Flutter app** lives in `app/` (DESIGN.md §16). Test commands are in DESIGN.md §17.
- **git is not on PATH.** Until Git for Windows is installed, use the copy that comes with GitHub Desktop:
  ```powershell
  $git = (Get-ChildItem "$env:LOCALAPPDATA\GitHubDesktop\app-*\resources\app\git\cmd\git.exe" | Sort-Object LastWriteTime | Select-Object -Last 1).FullName
  & $git status
  ```
