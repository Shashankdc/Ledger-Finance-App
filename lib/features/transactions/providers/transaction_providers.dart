import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../data/models/category.dart';
import '../../../data/models/transaction_entry.dart';
import '../../../data/providers.dart';

/// Every transaction, newest first. Single source the list, dashboard and
/// summaries all derive from — Drift keeps it live.
final allTransactionsProvider = StreamProvider<List<TransactionEntry>>(
  (ref) => ref.watch(transactionRepositoryProvider).watchAll(),
);

/// Type filter driven by the chip row.
enum TxTypeFilter { all, income, expense }

/// Search + filter state for the transactions screen.
class TxFilter {
  const TxFilter({
    this.query = '',
    this.type = TxTypeFilter.all,
    this.category,
  });

  final String query;
  final TxTypeFilter type;

  /// null = all categories.
  final TxCategory? category;

  TxFilter copyWith({
    String? query,
    TxTypeFilter? type,
    TxCategory? Function()? category,
  }) {
    return TxFilter(
      query: query ?? this.query,
      type: type ?? this.type,
      category: category != null ? category() : this.category,
    );
  }

  bool matches(TransactionEntry entry) {
    final typeOk = switch (type) {
      TxTypeFilter.all => true,
      TxTypeFilter.income => entry.isIncome,
      TxTypeFilter.expense => !entry.isIncome,
    };
    if (!typeOk) return false;

    if (category != null && entry.category != category) return false;

    if (query.isEmpty) return true;
    final q = query.toLowerCase();
    return entry.merchant.toLowerCase().contains(q) ||
        entry.category.label.toLowerCase().contains(q) ||
        (entry.note?.toLowerCase().contains(q) ?? false);
  }
}

class TxFilterNotifier extends Notifier<TxFilter> {
  @override
  TxFilter build() => const TxFilter();

  void setQuery(String query) => state = state.copyWith(query: query);
  void setType(TxTypeFilter type) => state = state.copyWith(type: type);
  void setCategory(TxCategory? category) =>
      state = state.copyWith(category: () => category);
}

final txFilterProvider =
    NotifierProvider<TxFilterNotifier, TxFilter>(TxFilterNotifier.new);

/// The list after search + chips are applied.
final filteredTransactionsProvider = Provider<List<TransactionEntry>>((ref) {
  final entries = ref.watch(allTransactionsProvider).valueOrNull ?? [];
  final filter = ref.watch(txFilterProvider);
  return entries.where(filter.matches).toList();
});
