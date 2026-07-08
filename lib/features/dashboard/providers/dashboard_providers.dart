import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../data/models/category.dart';
import '../../../data/models/transaction_entry.dart';
import '../../transactions/providers/transaction_providers.dart';

/// Income / spending / net for the current calendar month.
typedef MonthlySummary = ({int incomeMinor, int spendingMinor, int netMinor});

/// One bar in the spending-over-time chart.
typedef MonthSpend = ({DateTime month, int spentMinor});

/// One donut segment in the category breakdown.
typedef CategorySpend = ({TxCategory category, int spentMinor, double share});

List<TransactionEntry> _entries(Ref ref) =>
    ref.watch(allTransactionsProvider).valueOrNull ?? const [];

bool _inMonth(DateTime date, DateTime month) =>
    date.year == month.year && date.month == month.month;

/// Running balance across all history (income minus expenses).
final totalBalanceProvider = Provider<int>((ref) {
  return _entries(ref).fold(0, (sum, e) => sum + e.signedMinor);
});

final monthlySummaryProvider = Provider<MonthlySummary>((ref) {
  final now = DateTime.now();
  var income = 0;
  var spending = 0;
  for (final entry in _entries(ref)) {
    if (!_inMonth(entry.date, now)) continue;
    if (entry.isIncome) {
      income += entry.amountMinor;
    } else {
      spending += entry.amountMinor;
    }
  }
  return (
    incomeMinor: income,
    spendingMinor: spending,
    netMinor: income - spending,
  );
});

/// Total spent in each of the last [monthsBack] months (oldest first),
/// including the current month.
final spendingByMonthProvider = Provider<List<MonthSpend>>((ref) {
  const monthsBack = 6;
  final now = DateTime.now();
  final entries = _entries(ref);

  return [
    for (var i = monthsBack - 1; i >= 0; i--)
      () {
        final month = DateTime(now.year, now.month - i, 1);
        final spent = entries
            .where((e) => !e.isIncome && _inMonth(e.date, month))
            .fold(0, (sum, e) => sum + e.amountMinor);
        return (month: month, spentMinor: spent);
      }(),
  ];
});

/// Current-month expenses per category, largest first, with share of total.
final categoryBreakdownProvider = Provider<List<CategorySpend>>((ref) {
  final now = DateTime.now();
  final totals = <TxCategory, int>{};

  for (final entry in _entries(ref)) {
    if (entry.isIncome || !_inMonth(entry.date, now)) continue;
    totals.update(
      entry.category,
      (v) => v + entry.amountMinor,
      ifAbsent: () => entry.amountMinor,
    );
  }

  final grandTotal = totals.values.fold(0, (a, b) => a + b);
  final breakdown = [
    for (final e in totals.entries)
      (
        category: e.key,
        spentMinor: e.value,
        share: grandTotal == 0 ? 0.0 : e.value / grandTotal,
      ),
  ]..sort((a, b) => b.spentMinor.compareTo(a.spentMinor));
  return breakdown;
});

/// The 4 newest transactions for the dashboard preview.
final recentTransactionsProvider = Provider<List<TransactionEntry>>(
  (ref) => _entries(ref).take(4).toList(),
);
