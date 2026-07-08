import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../data/models/budget.dart';
import '../../../data/providers.dart';

/// Live per-category budget progress for the current month.
final budgetProgressProvider = StreamProvider<List<BudgetProgress>>(
  (ref) => ref.watch(budgetRepositoryProvider).watchProgress(DateTime.now()),
);

/// Totals across all budgets for the overview ring.
typedef BudgetTotals = ({int limitMinor, int spentMinor});

final budgetTotalsProvider = Provider<BudgetTotals>((ref) {
  final items = ref.watch(budgetProgressProvider).valueOrNull ?? const [];
  var limit = 0;
  var spent = 0;
  for (final item in items) {
    limit += item.budget.limitMinor;
    spent += item.spentMinor;
  }
  return (limitMinor: limit, spentMinor: spent);
});
