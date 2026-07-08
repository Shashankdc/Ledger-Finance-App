# Ledger

A personal finance app for iOS and Android. Dark, minimal, offline-first.

![Flutter](https://img.shields.io/badge/Flutter-3.44-blue) ![Dart](https://img.shields.io/badge/Dart-3.12-blue)

## Features

- **Dashboard** — total balance, monthly income / spending / net, a 6-month
  spending chart, category donut breakdown, and recent activity.
- **Transactions** — searchable history grouped by day, filter chips
  (All / Income / Expense / category), and a full-screen add form.
- **Budget** — monthly overview ring plus per-category budget cards with
  progress bars that turn red when over budget. Tap a card to edit.
- **Goals** — savings goals with progress bars, target dates, a detail view
  with a big progress ring, one-tap contributions, and history.

The app seeds itself with four months of realistic data on first launch, so
every screen is populated out of the box.

## Tech stack

| Concern            | Choice                                        |
| ------------------ | --------------------------------------------- |
| State management   | Riverpod (`flutter_riverpod`)                 |
| Navigation         | `go_router` (4-tab `StatefulShellRoute`)      |
| Local database     | Drift (SQLite), fully offline-first           |
| Settings storage   | `shared_preferences`                          |
| Charts             | `fl_chart`                                    |
| Models             | `freezed` + `json_serializable`               |
| Icons              | `lucide_icons_flutter`                        |
| Typography         | Inter via `google_fonts`                      |
| Formatting         | `intl` (all money stored as integer cents)    |

## Architecture

Feature-first, with a repository layer between UI and data sources:

```
lib/
├── app.dart                  # MaterialApp.router + theme
├── main.dart
├── core/
│   ├── router/               # go_router config, route names
│   ├── theme/                # design tokens (colors/spacing/radii) + ThemeData
│   ├── utils/                # currency & date formatters
│   └── widgets/              # AppCard, SummaryCard, TransactionTile,
│                             # ProgressRing, LedgerProgressBar, …
├── data/
│   ├── local/                # Drift schema + first-launch seed data
│   ├── models/               # freezed domain models
│   ├── repositories/         # abstract contracts + Drift implementations
│   │   └── cloud/            # Firebase sync stub (intentionally unwired)
│   └── providers.dart        # composition root (DB + repositories)
└── features/
    ├── dashboard/
    ├── transactions/
    ├── budget/
    ├── goals/
    └── shell/                # bottom-tab scaffold
```

The UI only ever depends on the abstract repository interfaces
(`TransactionRepository`, `BudgetRepository`, `GoalRepository`), so swapping
Drift for Cloud Firestore later means implementing three classes and changing
three provider bindings — no widget changes. See
`lib/data/repositories/cloud/cloud_sync_service.dart` for the plan.

## Getting started

```sh
flutter pub get
dart run build_runner build --delete-conflicting-outputs   # drift + freezed codegen
flutter run
```

To reset to freshly-seeded data, uninstall the app (drops the SQLite file)
and run again.

## Tests

```sh
flutter test
```

Covers currency/date formatting and the budget/goal progress math.
