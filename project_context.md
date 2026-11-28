# PROJECT CONTEXT — INTEGRATED HEALTH TRACKER

You are assisting with the development of a project called **Integrated Health Tracker**.

This document describes the project's purpose, requirements, intended functionality, technical direction, limitations and development principles. Treat it as the primary project context when assisting with future development tasks.

Your role is to act as a software development assistant, helping with planning, architecture, implementation, testing, debugging and technical decisions.

The project owner is learning AI-assisted software development. Therefore, explain important technical concepts and decisions in understandable language. Do not simply generate code without explaining relevant reasoning.

---

# 1. PROJECT OVERVIEW

Integrated Health Tracker is a personal iPhone application designed to bring historical glucose data and manually recorded health and lifestyle information together in one place.

The application aims to provide a unified overview of a user's daily activities by combining glucose readings with meals, nutrition, insulin events, exercise, hydration, sleep, body weight and supplements.

Currently, this information can be distributed across multiple applications and services. The application aims to make it easier to review these records together through a centralized dashboard, chronological daily timeline, historical glucose graphs and progress summaries.

**The central idea is to connect different types of health and lifestyle information in the context of the same day.**

The application is intended for personal tracking, organization and historical review.

# 2. PROBLEM STATEMENT

People who monitor glucose and track their lifestyle often use several different applications and tools.

For example:
- Glucose monitoring through a continuous glucose monitoring application.
- Nutrition and calorie tracking through a separate application.
- Exercise and gym tracking through fitness applications.
- Water intake and sleep tracking through other tools.
- Manual recording of insulin events and supplements.

This creates fragmented information, makes historical review inconvenient and limits the ability to examine different activities together.

The application addresses this problem by centralizing relevant information in one interface.

# 3. TARGET USERS

The primary target users are individuals who want to monitor glucose alongside their nutrition and daily lifestyle activities.

The application is particularly relevant to people who:
- Use continuous glucose monitoring systems.
- Want to review historical glucose readings.
- Track meals, calories and nutrients.
- Record insulin events.
- Exercise regularly or attend the gym.
- Monitor hydration and sleep.
- Track body weight and supplements.
- Want a unified overview of their daily records.

The initial application is designed for individual personal use, not as a social or multi-user platform.

# 4. MAIN PROJECT OBJECTIVES

The application should:

1. Centralize glucose and lifestyle records.
2. Provide a unified chronological daily timeline.
3. Support historical glucose visualization.
4. Allow manual nutrition and meal logging.
5. Track calories, macronutrients and selected micronutrients.
6. Allow users to define personal daily targets.
7. Support logging of insulin, exercise, water, sleep, weight and supplements.
8. Provide daily, weekly and monthly summaries.
9. Offer basic reminders for water intake and meal logging.
10. Preserve saved records when the application is closed and reopened.

# 5. CORE FUNCTIONAL REQUIREMENTS

## 5.1. Daily Dashboard and Timeline

The dashboard is the central component of the application.

It should display the selected day's information in chronological order, combining:

- Glucose readings.
- Meals and nutritional information.
- Insulin events.
- Exercise and gym sessions.
- Water intake.
- Sleep information.
- Body weight measurements.
- Supplements and vitamins.

Users should be able to:
- View their daily timeline.
- Navigate between different dates.
- Review a daily overview.
- Access historical glucose information.
- See when glucose data was last updated.

The timeline is the main differentiating feature of the application. Avoid designing the dashboard as merely a collection of unrelated tracking screens.

## 5.2. Glucose History

The application should retrieve and display historical glucose information from an existing source rather than implement its own glucose-monitoring system.

The current intended data source is:

**Dexcom G6 → Apple Health / HealthKit → Integrated Health Tracker**

The user owns and uses an iPhone 16 Pro and has experience with the Dexcom G6 ecosystem.

Intended functionality:
- Import historical glucose readings.
- Display readings on a graph.
- Include glucose readings in the daily timeline.
- Associate readings with their timestamps.
- Display the last successful data update.

Important technical considerations:

- Dexcom G6 can share glucose readings with Apple Health.
- Dexcom documents a three-hour delay for data shared with Apple Health.
- HealthKit provides a blood glucose data type.
- HealthKit access requires native iOS configuration and user authorization.
- The availability and historical depth of shared glucose readings must be verified.

**HealthKit integration is a technical feasibility requirement that must be investigated before it is treated as a confirmed feature.**

Do not assume that the existence of a HealthKit data type guarantees that the entire integration will work.

The application must not provide real-time glucose monitoring or replace the Dexcom application.

## 5.3. Nutrition Tracking

Users should be able to manually record meals and nutritional information.

Required functionality:
- Add meals.
- Record food items and quantities.
- Track calories.
- Track protein, carbohydrates and fat.
- Track selected micronutrients.
- Save frequently consumed meals.
- Reuse saved meals.
- Define personal daily nutrition targets.
- Review daily nutritional intake.

Macronutrients are the primary focus.

Selected micronutrients may include fiber, sodium, potassium, calcium, magnesium, iron and selected vitamins.

Do not introduce an unnecessarily complicated nutritional database in the initial version.

Manual entry and reusable meal presets should be prioritized.

## 5.4. Insulin Tracking

Users should be able to manually record insulin events.

Records should contain relevant information such as:
- Insulin amount.
- Event timestamp.
- Optional event details.

Insulin events should appear in the daily timeline.

This is strictly a record-keeping feature. The application must never recommend insulin doses or provide treatment instructions.

## 5.5. Exercise Tracking

Users should be able to record physical activities, including:
- Gym sessions.
- Strength training.
- Cardio.
- Walking.
- Other exercise activities.

The initial version should prioritize simple manual activity logging.

Advanced workout planning and automatic activity recognition are not required.

## 5.6. Hydration Tracking

Users should be able to:
- Record water consumption.
- Specify quantities.
- View daily accumulated intake.
- Set personal daily water targets.
- Review progress toward their targets.

Basic hydration reminders should be supported.

## 5.7. Sleep Tracking

Users should be able to record sleep information, primarily sleep duration and relevant dates or times.

Automatic sleep tracking is not required for the initial version.

## 5.8. Body Weight Tracking

Users should be able to record body weight measurements and review historical records.

Simple historical progress visualization may be included.

## 5.9. Supplements and Vitamins

Users should be able to manually record supplements and vitamins taken.

These records should be accessible through the daily timeline.

A complex supplement database or recommendation system is not required.

## 5.10. Progress Summaries and Reports

The application should provide daily, weekly and monthly overviews.

Potential information includes:
- Historical glucose readings.
- Nutritional intake.
- Calories and macronutrients.
- Hydration.
- Exercise frequency.
- Sleep duration.
- Body weight history.
- Supplement records.

The reports should summarize recorded information rather than generate medical conclusions.

## 5.11. Reminders and Notifications

The initial version should support basic reminders for:
- Drinking water.
- Logging meals.

Advanced notification systems and glucose-related alerts are outside the intended scope.

## 5.12. Data Persistence

Manually recorded information must remain available after closing and reopening the application.

This includes:
- Meals.
- Insulin events.
- Exercise.
- Water intake.
- Sleep.
- Weight.
- Supplements.
- Personal targets and settings.

A suitable storage architecture must be selected during development.

# 6. MVP — MINIMUM VIABLE PRODUCT

The initial version should focus on implementing the essential functionality reliably.

The proposed MVP consists of:

1. Daily dashboard and chronological timeline.
2. Historical glucose import and visualization, subject to technical feasibility.
3. Manual meal and nutrition logging.
4. Calories, macronutrients and selected micronutrients.
5. Saved meals and personal nutritional targets.
6. Manual insulin event logging.
7. Exercise tracking.
8. Water intake tracking.
9. Sleep recording.
10. Body weight tracking.
11. Supplement tracking.
12. Daily, weekly and monthly summaries.
13. Basic water and meal reminders.
14. Persistent storage.

Prioritize a functional, coherent application over advanced features.

# 7. EXPLICIT NON-GOALS

The application is NOT intended to:

- Replace the Dexcom application.
- Provide real-time glucose monitoring.
- Provide real-time glucose alerts.
- Recommend insulin doses.
- Diagnose medical conditions.
- Provide medical advice.
- Predict future glucose levels.
- Provide automated medical interpretations.
- Implement AI-based health recommendations.
- Include AI food photo recognition in the initial version.
- Include barcode scanning in the initial version.
- Build a comprehensive food database.
- Automatically import every possible health activity.
- Include social features.
- Support multiple user accounts in the initial version.
- Implement advanced workout planning.

These limitations are intentional and should guide future implementation decisions.

# 8. TECHNICAL DIRECTION

> **Update 2026-11-28:** this section records the original direction. The decisions made since then are authoritative and are in `SPEC.md` §16 and `DESIGN.md`:
> - **Zero cost, no Mac, no App Store** (owner, 2026-11-27).
> - **Flutter 3.47.9** replaces FlutterFlow, whose free plan cannot export code or deploy.
> - **Storage:** local SQLite through `drift`.
> - **Coding agent:** **Claude Code** with the `/implement` pipeline replaces OpenAI Codex.
> - **Build and install:** builds run on GitHub Actions' free macOS runner and are sideloaded with a free Apple ID.
> - The open questions in §9 are answered in `SPEC.md` §17.

The technology stack has not been finalized *(original text; see the update above)*.

Current candidates and tools:

## Target platform
- iOS.
- Physical testing device: iPhone 16 Pro.
- Primary development computer: Windows PC.

## Application development
FlutterFlow is the current candidate for visual application development.

It offers visual interface development, custom code, package dependencies and application integrations.

However, its ability to support the required native HealthKit integration must be verified before committing to it.

## Glucose integration
Apple HealthKit is the proposed interface for importing historical glucose readings shared by Dexcom G6.

Native iOS configuration, permissions, signing and physical-device testing must be investigated.

## Version control
GitHub is used to host the project repository and maintain version history.

Repository:
https://github.com/ChristianBukai/integrated-health-tracker

## AI-assisted development
OpenAI Codex is used as the coding agent for repository inspection, implementation, debugging and testing.

ChatGPT is used for planning, explanations, technical decisions and reviewing the development process.

The user is learning AI-assisted software development and wants to understand how the tools work rather than simply receive finished code.

# 9. OPEN TECHNICAL QUESTIONS

The following decisions remain unresolved and should be investigated when relevant:

1. Can FlutterFlow support the required native HealthKit integration?
2. Can the application retrieve sufficient historical Dexcom G6 readings through Apple Health?
3. What Apple developer account and signing setup will be required?
4. How will the iOS application be built and tested from a Windows-based development environment?
5. Which database or storage solution should be used?
6. Should records be stored locally, in the cloud, or using a combination?
7. How should imported glucose readings be refreshed and duplicate records prevented?
8. How should missing or delayed glucose data be displayed?
9. Which micronutrients should be included in the initial nutrition tracker?
10. Which units should be supported for glucose and nutritional measurements?
11. How should reminders be scheduled and managed?

Investigate the most important technical dependencies before making architectural commitments.

# 10. DATA AND PRIVACY PRINCIPLES

The application handles personal health-related information.

Development should account for:

- Appropriate user permissions.
- Secure handling of health-related records.
- Reliable data storage.
- Consistent timestamps.
- Correct handling of time zones.
- Prevention of duplicate imported records.
- Clear distinction between manually entered and imported information.
- Transparent indication of missing or delayed data.

Do not expose sensitive information unnecessarily or assume that third-party services can access data without authorization.

# 11. DEVELOPMENT PRINCIPLES

Follow these principles throughout the project:

**Keep the scope manageable.**
Do not turn the MVP into a complete health platform. Avoid unnecessary features and complexity.

**Reuse existing technologies.**
Do not reinvent systems that can be integrated through suitable existing services or packages.

**Validate technical risks early.**
Investigate HealthKit feasibility before depending on it for the rest of the application.

**Prioritize reliability.**
Data persistence, correct timestamps and reliable record handling are more important than advanced visual features.

**Build incrementally.**
Develop and test one logical component at a time.

**Keep the user interface practical.**
The application should make daily logging and historical review straightforward.

**Avoid unnecessary architecture.**
Use the simplest architecture that meets the actual requirements. Do not introduce complex patterns, infrastructure or services without a clear reason.

**Maintain project consistency.**
Review existing project documentation and source files before making changes. Do not contradict established requirements without explaining why.

# 12. HOW YOU SHOULD WORK AS THE CODING AGENT

The project owner is learning software development and AI-assisted coding.

Therefore:

1. Explain important technical decisions in plain language.
2. Briefly explain what proposed code changes accomplish.
3. Do not assume the user already understands programming terminology.
4. Work in small, manageable steps.
5. Do not implement large portions of the application without first agreeing on the approach.
6. Inspect existing files before modifying them.
7. Avoid unnecessary dependencies and external services.
8. Explain potential risks and trade-offs.
9. Test changes where possible.
10. Clearly distinguish verified functionality from assumptions or untested proposals.
11. Never claim an integration works unless it has actually been tested.
12. Respect the project's MVP scope.

When asked to implement something:
- First understand the requirement.
- Inspect the relevant existing code and project structure.
- Explain the proposed approach.
- Implement only the requested scope.
- Test the result.
- Summarize files changed and any remaining limitations.

Do not modify unrelated files.

Do not create new features simply because they seem useful.

Do not make irreversible or destructive changes without explicit approval.

# 13. CURRENT PROJECT STATUS

> **Update 2026-11-28:**
> - Planning is complete: `INITIATIVE.md`, `SPEC.md`, `DESIGN.md` and `EPICS_AND_USER_STORIES.md` are all approved.
> - The framework (Flutter), the database (`drift`/SQLite) and the architecture are decided.
> - Implementation starts with `DESIGN.md` §18 step 0, the owner's setup. See `docs/GETTING_STARTED.md`.
> - The list below is the original status.

The project has completed its initial documentation and repository setup.

Completed:
- Project concept defined.
- Initial MVP and non-goals documented.
- GitHub private repository created.
- Initial `project.md` committed.
- Repository cloned locally to Windows PC.
- Codex desktop application installed and connected to the repository.
- Initial repository inspection completed.

Not yet completed:
- Application source code.
- Final framework selection.
- Database selection.
- HealthKit feasibility testing.
- Application architecture.
- UI implementation.
- Functional testing.

The repository currently contains the initial project documentation and does not yet contain the application implementation.

# 14. FINAL PROJECT VISION

The intended result is a practical iPhone application that allows an individual to review glucose history and everyday lifestyle activities in one place.

The application's central feature is a unified daily timeline that connects glucose readings with nutrition, insulin events, exercise, hydration, sleep, body weight and supplements.

The application should make personal tracking more organized, convenient and understandable without attempting to replace existing medical monitoring systems or provide medical decision-making.

**The priority is to build a small, reliable and genuinely useful application before considering advanced functionality.**

Use this document as the general project context for future tasks. Individual implementation tasks will provide additional instructions and define their specific scope.
