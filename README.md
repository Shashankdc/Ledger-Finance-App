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
- **SMS auto-capture (Android)** — reads bank/UPI debit-credit SMS (HDFC,
  SBI, ICICI, Axis, Kotak, generic UPI), auto-categorizes by merchant, and
  logs them as transactions. Enable it in Settings (gear icon on the
  Dashboard); it backfills the last 6 months on first scan, rescans on every
  launch, and captures live while the app is open. Duplicates are prevented
  with a per-message dedup key. Long-press any transaction to edit or delete
  it (e.g. to fix a category).
- **Settings** — SMS capture toggle + manual scan, display name, and
  "Clear all data".

Amounts are formatted as INR (`₹1,23,456.78`, Indian digit grouping). The app
starts empty — your data comes from SMS capture and manual entry, and it all
stays on-device.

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
│   ├── local/                # Drift schema (v2) + migrations
│   ├── models/               # freezed domain models
│   ├── repositories/         # abstract contracts + Drift implementations
│   │   └── cloud/            # Firebase sync stub (intentionally unwired)
│   └── providers.dart        # composition root (DB + repositories)
└── features/
    ├── dashboard/
    ├── transactions/
    ├── budget/
    ├── goals/
    ├── sms_capture/          # SMS parser + categorizer (pure Dart) + service
    ├── settings/             # settings sheet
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

SMS capture needs the `READ_SMS` / `RECEIVE_SMS` permissions (declared in the
Android manifest, requested at runtime when you flip the toggle). Note that
Google Play heavily restricts apps that request SMS permissions — this feature
is intended for personal / sideloaded use.

## Tests

```sh
flutter test
```

Covers currency/date formatting, budget/goal progress math, and the SMS
parser/categorizer against real-world Indian bank message formats (including
OTP/promo/reminder rejection).
