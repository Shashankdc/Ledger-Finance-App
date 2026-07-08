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

  /// Inserts one entry. When [smsRef] is set (SMS auto-capture) the insert
  /// silently no-ops if that ref was already imported. Returns true if a
  /// row was actually inserted.
  Future<bool> add({
    required String merchant,
    required TxCategory category,
    required int amountMinor,
    required bool isIncome,
    required DateTime date,
    String? note,
    String? smsRef,
  });

  /// Rewrites the editable fields of an existing entry (keeps its smsRef).
  Future<void> update(TransactionEntry entry);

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
  Future<bool> add({
    required String merchant,
    required TxCategory category,
    required int amountMinor,
    required bool isIncome,
    required DateTime date,
    String? note,
    String? smsRef,
  }) async {
    if (smsRef != null) {
      final existing = await (_db.select(_db.transactions)
            ..where((t) => t.smsRef.equals(smsRef))
            ..limit(1))
          .getSingleOrNull();
      if (existing != null) return false;
    }
    await _db.into(_db.transactions).insert(
          TransactionsCompanion.insert(
            merchant: merchant,
            category: category,
            amountMinor: amountMinor,
            isIncome: Value(isIncome),
            date: date,
            note: Value(note),
            smsRef: Value(smsRef),
          ),
          // Belt and braces: the unique smsRef column makes a racing
          // duplicate import a no-op instead of a crash.
          mode: InsertMode.insertOrIgnore,
        );
    return true;
  }

  @override
  Future<void> update(TransactionEntry entry) {
    return (_db.update(_db.transactions)
          ..where((t) => t.id.equals(entry.id)))
        .write(TransactionsCompanion(
      merchant: Value(entry.merchant),
      category: Value(entry.category),
      amountMinor: Value(entry.amountMinor),
      isIncome: Value(entry.isIncome),
      date: Value(entry.date),
      note: Value(entry.note),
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
