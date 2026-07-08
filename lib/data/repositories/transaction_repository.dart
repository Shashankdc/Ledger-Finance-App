import 'package:drift/drift.dart';

import '../local/database.dart';
import '../models/category.dart';
import '../models/transaction_entry.dart';

/// Contract the UI depends on. A future Firestore-backed implementation can
/// replace [DriftTransactionRepository] without touching any widget code.
abstract interface class TransactionRepository {
  /// All transactions, newest first, reactively updated.
  Stream<List<TransactionEntry>> watchAll();

  /// Transactions within [from, to) — used for monthly summaries.
  Stream<List<TransactionEntry>> watchRange(DateTime from, DateTime to);

  Future<void> add({
    required String merchant,
    required TxCategory category,
    required int amountMinor,
    required bool isIncome,
    required DateTime date,
    String? note,
  });

  Future<void> delete(int id);
}

class DriftTransactionRepository implements TransactionRepository {
  DriftTransactionRepository(this._db);

  final LedgerDatabase _db;

  @override
  Stream<List<TransactionEntry>> watchAll() {
    final query = _db.select(_db.transactions)
      ..orderBy([(t) => OrderingTerm.desc(t.date)]);
    return query.watch().map((rows) => rows.map(_toModel).toList());
  }

  @override
  Stream<List<TransactionEntry>> watchRange(DateTime from, DateTime to) {
    final query = _db.select(_db.transactions)
      ..where((t) => t.date.isBiggerOrEqualValue(from) & t.date.isSmallerThanValue(to))
      ..orderBy([(t) => OrderingTerm.desc(t.date)]);
    return query.watch().map((rows) => rows.map(_toModel).toList());
  }

  @override
  Future<void> add({
    required String merchant,
    required TxCategory category,
    required int amountMinor,
    required bool isIncome,
    required DateTime date,
    String? note,
  }) {
    return _db.into(_db.transactions).insert(TransactionsCompanion.insert(
          merchant: merchant,
          category: category,
          amountMinor: amountMinor,
          isIncome: Value(isIncome),
          date: date,
          note: Value(note),
        ));
  }

  @override
  Future<void> delete(int id) =>
      (_db.delete(_db.transactions)..where((t) => t.id.equals(id))).go();

  TransactionEntry _toModel(TransactionRow row) => TransactionEntry(
        id: row.id,
        merchant: row.merchant,
        category: row.category,
        amountMinor: row.amountMinor,
        isIncome: row.isIncome,
        date: row.date,
        note: row.note,
      );
}
