import 'package:drift/drift.dart';
import 'package:drift_flutter/drift_flutter.dart';

import '../models/category.dart';

part 'database.g.dart';

// ---------------------------------------------------------------------------
// Tables
// ---------------------------------------------------------------------------

/// Ledger entries. Amounts are integer minor units (cents), always positive;
/// [isIncome] carries the sign.
@DataClassName('TransactionRow')
class Transactions extends Table {
  IntColumn get id => integer().autoIncrement()();
  TextColumn get merchant => text().withLength(min: 1, max: 80)();
  TextColumn get note => text().nullable()();
  TextColumn get category => textEnum<TxCategory>()();
  IntColumn get amountMinor => integer()();
  BoolColumn get isIncome => boolean().withDefault(const Constant(false))();
  DateTimeColumn get date => dateTime()();

  /// Dedup key for SMS-imported transactions (hash of sender+body+timestamp).
  /// Null for manually entered ones.
  TextColumn get smsRef => text().nullable().unique()();
}

/// One monthly limit per category.
@DataClassName('BudgetRow')
class Budgets extends Table {
  IntColumn get id => integer().autoIncrement()();
  TextColumn get category => textEnum<TxCategory>().unique()();
  IntColumn get limitMinor => integer()();
}

@DataClassName('GoalRow')
class Goals extends Table {
  IntColumn get id => integer().autoIncrement()();
  TextColumn get name => text().withLength(min: 1, max: 80)();
  IntColumn get targetMinor => integer()();
  DateTimeColumn get targetDate => dateTime()();
  DateTimeColumn get createdAt => dateTime()();
}

@DataClassName('GoalContributionRow')
class GoalContributions extends Table {
  IntColumn get id => integer().autoIncrement()();
  IntColumn get goalId =>
      integer().references(Goals, #id, onDelete: KeyAction.cascade)();
  IntColumn get amountMinor => integer()();
  DateTimeColumn get date => dateTime()();
}

// ---------------------------------------------------------------------------
// Database
// ---------------------------------------------------------------------------

@DriftDatabase(tables: [Transactions, Budgets, Goals, GoalContributions])
class LedgerDatabase extends _$LedgerDatabase {
  LedgerDatabase() : super(driftDatabase(name: 'ledger'));

  /// In-memory constructor for widget/unit tests.
  LedgerDatabase.forTesting(super.executor);

  @override
  int get schemaVersion => 2;

  @override
  MigrationStrategy get migration => MigrationStrategy(
        onCreate: (m) async {
          await m.createAll();
        },
        onUpgrade: (m, from, to) async {
          if (from < 2) {
            // v2: SMS auto-capture dedup key.
            await m.addColumn(transactions, transactions.smsRef);
          }
        },
        beforeOpen: (details) async {
          await customStatement('PRAGMA foreign_keys = ON');
        },
      );

  /// Wipes every table — used by "Clear all data" in settings (e.g. to drop
  /// the demo data that pre-v2 installs were seeded with).
  Future<void> clearAllData() {
    return transaction(() async {
      await delete(goalContributions).go();
      await delete(goals).go();
      await delete(budgets).go();
      await delete(transactions).go();
    });
  }
}
