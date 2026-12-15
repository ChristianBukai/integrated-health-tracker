# Integrated Health and Lifestyle Tracker

> The project brief. First written on 2026-10-11; updated on 2026-12-15 to match the decisions and test results since then (the October version is in git history). The detailed plans are [`INITIATIVE.md`](INITIATIVE.md) (why), [`SPEC.md`](SPEC.md) (what) and [`DESIGN.md`](DESIGN.md) (how); the current status is in [`README.md`](README.md).

## Problem

People who track glucose, nutrition, exercise, and daily habits often use separate applications, making it difficult to review these activities together and understand their daily patterns.

## Target Users

The primary user is an individual who wants to combine historical glucose records with nutrition, exercise, hydration, sleep, and other daily health habits in one mobile application.

## MVP (Minimum Viable Product)

The MVP is an iPhone application that combines historical glucose data with manually logged health and lifestyle information in a unified daily timeline.

It includes:

- **Daily dashboard:** A chronological view of glucose readings, meals, insulin events, exercise, and other logged activities.
- **Glucose history:** A graph of historical Dexcom G6 glucose readings imported from Apple Health, with the time of the newest reading clearly shown.
- **Nutrition tracking:** Manual meal entry with calories, macronutrients and selected micronutrients, saved meals, and personal daily targets.
- **Lifestyle tracking:** Logging of insulin events, exercise, water intake, sleep duration, body weight, and supplements.
- **Daily review:** Progress toward personal targets and daily, weekly, and monthly summaries.
- **Reminders:** Simple configurable reminders for water intake and meal logging.

Glucose import through Apple Health (HealthKit) was tested first, on the owner's iPhone, and works ([`docs/spikes/SPIKE-01.md`](docs/spikes/SPIKE-01.md)). Dexcom shares readings to Apple Health with a delay of up to about three hours, so the app shows glucose *history*, never the current value.

## Non-Goals

The first version will not:

- Replace the Dexcom G6 application or provide real-time glucose monitoring and alerts.
- Recommend insulin doses or make treatment decisions.
- Predict glucose levels or provide automated medical advice.
- Include AI-based food recognition, barcode scanning, or a comprehensive food database.
- Integrate automatically with every fitness, sleep, or health platform.
- Support multiple user accounts or social features.
- Include advanced AI-generated health recommendations.

These exclusions keep the MVP focused on reliable logging, data integration, visualization, and personal review.

## Technologies

Chosen after the technical feasibility checks, at **zero cost**:

- **Target platform:** iOS app for the owner's iPhone 16 Pro, installed directly (no App Store, no TestFlight).
- **Mobile development:** Flutter (Dart), written and tested on a Windows PC. FlutterFlow, the first candidate, was ruled out because its free plan cannot download code or deploy an app.
- **Health data integration:** Apple HealthKit, read-only, for blood glucose.
- **Data storage:** A local SQLite database on the phone. No cloud and no account; there is no backup in the MVP.
- **Build and install:** GitHub Actions' free macOS runner builds the app (there is no Mac); Impactor installs it from Windows with a free Apple ID. A free Apple ID means the app must be reinstalled every 7 days.
- **AI-assisted development:** Claude Code plans, writes, tests and reviews the app one small step at a time.
- **Version control:** Git and GitHub for source control, documentation, and project history.

## Success Criteria

The MVP will be considered successful when:

1. The main dashboard displays a chronological daily timeline.
2. Meals, insulin events, and lifestyle activities can be logged and reviewed.
3. Nutrition totals and progress toward personal targets are calculated correctly.
4. Historical glucose readings can be imported and displayed.
5. Historical records remain available after closing and reopening the application.
6. Basic reminders work as configured.
7. The application can be demonstrated on an iPhone.

## Future Extensions

Potential extensions include food database integration, automatic activity and sleep imports, data export and backup, and more advanced historical analysis. These features are outside the initial MVP.
