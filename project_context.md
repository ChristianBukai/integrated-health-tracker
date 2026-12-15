# Project context — Integrated Health Tracker

> Background for anyone, human or AI, joining the project. First written on 2026-11-01 as the AI coding assistant's briefing; shortened on 2026-12-15 to what is still true (the original is in git history). The rules an AI agent must follow are in [`CLAUDE.md`](CLAUDE.md); the requirements are in [`SPEC.md`](SPEC.md); the status is in [`README.md`](README.md).

## 1. What the app is

Integrated Health Tracker is a personal iPhone app that brings historical glucose data and manually recorded health and lifestyle information together in one place: meals and nutrition, insulin events, exercise, water, sleep, body weight and supplements.

**The central idea is to connect different types of health and lifestyle information in the context of the same day.** The unified daily timeline is what sets the app apart; it must not become a set of unrelated tracking screens.

The app is for personal tracking, organization and historical review by one person, on their own iPhone 16 Pro.

## 2. The problem

People who monitor glucose and track their lifestyle often use several tools: a continuous glucose monitoring app, a nutrition app, a fitness app, and other tools or notes for water, sleep, insulin and supplements. The information is fragmented, and reviewing a day as a whole is inconvenient. The app puts it in one interface.

## 3. Glucose: where the data comes from

The app does not monitor glucose itself. It reads history from an existing source:

**Dexcom G6 → Apple Health (HealthKit) → Integrated Health Tracker**

- This route was tested on the owner's iPhone and works ([`docs/spikes/SPIKE-01.md`](docs/spikes/SPIKE-01.md)).
- Dexcom shares readings to Apple Health with a delay of up to about three hours, so the app shows *history*, never the current value.
- The app must never provide real-time monitoring or replace the Dexcom app.

## 4. What the app must never do

These limits are intentional and guide every decision ([`SPEC.md`](SPEC.md) lists the full out-of-scope list):

- Replace the Dexcom app, monitor glucose in real time or send glucose alerts.
- Recommend or calculate insulin doses, or give treatment instructions.
- Diagnose conditions, give medical advice, predict glucose or interpret health values. Summaries describe what was recorded; they draw no conclusions.
- Grow into a complete health platform: no AI food recognition, barcode scanning, big food database, social features or multiple accounts in the MVP.

## 5. How it is built

All of this was decided between 2026-11-27 and 2026-12-13; details are in [`SPEC.md`](SPEC.md) §16 and [`DESIGN.md`](DESIGN.md).

- **Zero cost:** free tools only, a free Apple ID, no App Store and no TestFlight.
- **Flutter** (Dart), written and tested on a Windows PC. There is no Mac.
- **Local SQLite database** on the phone. No cloud, no account, no backup in the MVP.
- **Build:** GitHub Actions' free macOS runner. **Install:** Impactor from Windows; the app is reinstalled every 7 days.
- **AI-assisted development:** Claude Code, one small step at a time, through the `/implement` pipeline.

## 6. Data and privacy principles

The app handles personal health information. Development accounts for:

- Asking for permission only when needed, and reading Apple Health read-only.
- Reliable storage: a saved record is never silently lost.
- Consistent timestamps and correct handling of time zones.
- No duplicate imported readings.
- A clear difference between imported and manually entered information.
- Missing or delayed data shown openly.
- No real health data in the repository, tests or AI prompts.

## 7. Development principles

- **Keep the scope manageable.** Avoid features and complexity the MVP does not need.
- **Reuse existing technologies** instead of reinventing them.
- **Validate technical risks early.** This is why Apple Health, the build route and storage were tested before the features that depend on them.
- **Prioritize reliability.** Data persistence, correct timestamps and reliable records matter more than visual extras.
- **Build incrementally.** One logical piece at a time, each tested.
- **Keep the interface practical,** so daily logging and review are quick.
- **Avoid unnecessary architecture.** Use the simplest design that meets the real requirements.
- **Stay consistent.** Read the existing documents and code before changing anything, and never contradict the requirements without saying why.

## 8. Working with the owner

The owner is learning software development and AI-assisted development. So:

- Explain decisions in plain language, without assuming programming vocabulary.
- Work in small steps, and agree on the approach before large changes.
- Say clearly what was tested and what is only assumed. Never claim something works unless it was tested.
- Do not add features just because they seem useful, and make no irreversible or destructive change without the owner's approval.

## 9. The vision

A small, reliable and genuinely useful iPhone app that lets one person review glucose history and everyday activities together, without attempting to replace medical monitoring or make medical decisions.
