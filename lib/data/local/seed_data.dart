import 'dart:math';

import 'package:drift/drift.dart';

import '../models/category.dart';
import 'database.dart';

/// Populates a freshly-created database with ~4 months of believable
/// activity: salary + daily spending, five category budgets, and three
/// savings goals with contribution histories.
///
/// Uses a fixed random seed so every fresh install looks the same, and
/// generates dates relative to `DateTime.now()` so "this month" always has
/// data.
Future<void> seedDatabase(LedgerDatabase db) async {
  final rng = Random(42);
  final now = DateTime.now();

  // -- Merchants per category ------------------------------------------------
  const merchants = <TxCategory, List<String>>{
    TxCategory.food: [
      'Blue Bottle Coffee',
      'Whole Foods Market',
      'Chipotle',
      'Sweetgreen',
      'Trader Joe\'s',
      'DoorDash',
    ],
    TxCategory.transport: [
      'Uber',
      'Shell',
      'Metro Transit',
      'Lyft',
      'City Parking',
    ],
    TxCategory.bills: [
      'Con Edison',
      'Verizon Wireless',
      'Netflix',
      'Spotify',
      'State Farm',
      'Comcast Internet',
    ],
    TxCategory.shopping: [
      'Amazon',
      'Target',
      'Uniqlo',
      'Best Buy',
      'IKEA',
    ],
    TxCategory.entertainment: [
      'AMC Theatres',
      'Steam',
      'Ticketmaster',
      'Barnes & Noble',
    ],
    TxCategory.health: [
      'CVS Pharmacy',
      'Equinox Gym',
      'City Dental',
    ],
  };

  // Typical spend range (in cents) per category.
  const ranges = <TxCategory, (int, int)>{
    TxCategory.food: (600, 6500),
    TxCategory.transport: (400, 4500),
    TxCategory.bills: (1500, 14000),
    TxCategory.shopping: (1200, 18000),
    TxCategory.entertainment: (900, 7500),
    TxCategory.health: (1000, 9000),
  };

  // Roughly how many purchases per month in each category.
  const frequency = <TxCategory, int>{
    TxCategory.food: 14,
    TxCategory.transport: 8,
    TxCategory.bills: 5,
    TxCategory.shopping: 5,
    TxCategory.entertainment: 3,
    TxCategory.health: 2,
  };

  final txRows = <TransactionsCompanion>[];

  // -- 4 months of history (current month included) ---------------------------
  for (var monthsBack = 3; monthsBack >= 0; monthsBack--) {
    final monthStart = DateTime(now.year, now.month - monthsBack, 1);
    final daysInMonth = DateTime(monthStart.year, monthStart.month + 1, 0).day;
    // For the current month only generate activity up to today.
    final lastDay = monthsBack == 0 ? now.day : daysInMonth;

    // Salary lands on the 1st.
    txRows.add(TransactionsCompanion.insert(
      merchant: 'Acme Corp — Payroll',
      category: TxCategory.salary,
      amountMinor: 520000, // $5,200.00
      isIncome: const Value(true),
      date: DateTime(monthStart.year, monthStart.month, 1, 9, 0),
      note: const Value('Monthly salary'),
    ));

    // Occasional side income.
    if (rng.nextDouble() < 0.6) {
      txRows.add(TransactionsCompanion.insert(
        merchant: 'Freelance — Invoice',
        category: TxCategory.other,
        amountMinor: 30000 + rng.nextInt(60000),
        isIncome: const Value(true),
        date: DateTime(
          monthStart.year,
          monthStart.month,
          1 + rng.nextInt(max(1, lastDay)),
          14,
          30,
        ),
      ));
    }

    // Expenses spread across the month.
    for (final entry in frequency.entries) {
      final category = entry.key;
      // Scale purchase count for a partial (current) month.
      final count = (entry.value * lastDay / daysInMonth).round();
      final names = merchants[category]!;
      final (lo, hi) = ranges[category]!;

      for (var i = 0; i < count; i++) {
        final day = 1 + rng.nextInt(lastDay);
        txRows.add(TransactionsCompanion.insert(
          merchant: names[rng.nextInt(names.length)],
          category: category,
          amountMinor: lo + rng.nextInt(hi - lo),
          date: DateTime(
            monthStart.year,
            monthStart.month,
            day,
            8 + rng.nextInt(13),
            rng.nextInt(60),
          ),
        ));
      }
    }
  }

  // -- Budgets -----------------------------------------------------------------
  const budgets = <TxCategory, int>{
    TxCategory.food: 60000, // $600
    TxCategory.transport: 25000, // $250
    TxCategory.bills: 45000, // $450
    TxCategory.shopping: 40000, // $400
    TxCategory.entertainment: 15000, // $150
  };

  // -- Goals + contribution history ---------------------------------------------
  final goals = [
    (
      name: 'Emergency Fund',
      target: 1000000, // $10,000
      targetDate: DateTime(now.year + 1, 6, 1),
      contributions: 8,
      typical: 90000,
    ),
    (
      name: 'Japan Vacation',
      target: 450000, // $4,500
      targetDate: DateTime(now.year, now.month + 5, 15),
      contributions: 6,
      typical: 40000,
    ),
    (
      name: 'New MacBook',
      target: 250000, // $2,500
      targetDate: DateTime(now.year, now.month + 3, 1),
      contributions: 4,
      typical: 30000,
    ),
  ];

  await db.batch((batch) {
    batch.insertAll(db.transactions, txRows);
    batch.insertAll(db.budgets, [
      for (final entry in budgets.entries)
        BudgetsCompanion.insert(
          category: entry.key,
          limitMinor: entry.value,
        ),
    ]);
  });

  for (final g in goals) {
    final createdAt = DateTime(now.year, now.month - 3, 1 + rng.nextInt(20));
    final goalId = await db.into(db.goals).insert(GoalsCompanion.insert(
          name: g.name,
          targetMinor: g.target,
          targetDate: g.targetDate,
          createdAt: createdAt,
        ));

    // Contributions spaced every ~2 weeks since the goal was created.
    for (var i = 0; i < g.contributions; i++) {
      final date = createdAt.add(Duration(days: 13 * i + rng.nextInt(6)));
      if (date.isAfter(now)) break;
      await db.into(db.goalContributions).insert(
            GoalContributionsCompanion.insert(
              goalId: goalId,
              amountMinor:
                  (g.typical * (0.6 + rng.nextDouble() * 0.9)).round(),
              date: date,
            ),
          );
    }
  }
}
