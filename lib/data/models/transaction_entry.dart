import 'package:freezed_annotation/freezed_annotation.dart';

import 'category.dart';

part 'transaction_entry.freezed.dart';
part 'transaction_entry.g.dart';

/// A single ledger entry — income or expense.
///
/// [amountMinor] is always a positive number of minor units (cents);
/// [isIncome] carries the sign.
@freezed
class TransactionEntry with _$TransactionEntry {
  const factory TransactionEntry({
    required int id,
    required String merchant,
    required TxCategory category,
    required int amountMinor,
    required bool isIncome,
    required DateTime date,
    String? note,
  }) = _TransactionEntry;

  factory TransactionEntry.fromJson(Map<String, dynamic> json) =>
      _$TransactionEntryFromJson(json);

  const TransactionEntry._();

  /// Signed amount: positive for income, negative for expense.
  int get signedMinor => isIncome ? amountMinor : -amountMinor;
}
