import 'package:drift/drift.dart';

import '../local/database.dart';
import '../models/budget.dart';
import '../models/category.dart';

/// Budgets contract — see [TransactionRepository] for the swap-to-cloud idea.
abstract interface class BudgetRepository {
  /// Every budget joined with the amount spent in the month containing
  /// [month] (any DateTime inside the month works).
  Stream<List<BudgetProgress>> watchProgress(DateTime month);

  /// Insert or update the limit for [category].
  Future<void> setLimit(TxCategory category, int limitMinor);

  Future<void> remove(int id);
}

class DriftBudgetRepository implements BudgetRepository {
  DriftBudgetRepository(this._db);

  final LedgerDatabase _db;

  @override
  Stream<List<BudgetProgress>> watchProgress(DateTime month) {
    final from = DateTime(month.year, month.month, 1);
    final to = DateTime(month.year, month.month + 1, 1);

    // Watching a custom join keeps this reactive to both tables: any change
    // to budgets *or* this month's transactions re-emits.
    final spentSum = _db.transactions.amountMinor.sum();
    final query = _db.select(_db.budgets).join([
      leftOuterJoin(
        _db.transactions,
        _db.transactions.category.equalsExp(_db.budgets.category) &
            _db.transactions.isIncome.equals(false) &
            _db.transactions.date.isBiggerOrEqualValue(from) &
            _db.transactions.date.isSmallerThanValue(to),
        useColumns: false,
      ),
    ])
      ..addColumns([spentSum])
      ..groupBy([_db.budgets.id]);

    return query.watch().map((rows) {
      final progress = rows.map((row) {
        final budget = row.readTable(_db.budgets);
        return BudgetProgress(
          budget: Budget(
            id: budget.id,
            category: budget.category,
            limitMinor: budget.limitMinor,
          ),
          spentMinor: row.read(spentSum) ?? 0,
        );
      }).toList()
        ..sort((a, b) =>
            a.budget.category.index.compareTo(b.budget.category.index));
      return progress;
    });
  }

  @override
  Future<void> setLimit(TxCategory category, int limitMinor) {
    return _db.into(_db.budgets).insert(
          BudgetsCompanion.insert(category: category, limitMinor: limitMinor),
          onConflict: DoUpdate(
            (_) => BudgetsCompanion(limitMinor: Value(limitMinor)),
            target: [_db.budgets.category],
          ),
        );
  }

  @override
  Future<void> remove(int id) =>
      (_db.delete(_db.budgets)..where((b) => b.id.equals(id))).go();
}
