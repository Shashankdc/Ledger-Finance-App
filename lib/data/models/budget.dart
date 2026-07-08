import 'package:freezed_annotation/freezed_annotation.dart';

import 'category.dart';

part 'budget.freezed.dart';
part 'budget.g.dart';

/// A monthly spending limit for one category.
@freezed
class Budget with _$Budget {
  const factory Budget({
    required int id,
    required TxCategory category,
    required int limitMinor,
  }) = _Budget;

  factory Budget.fromJson(Map<String, dynamic> json) => _$BudgetFromJson(json);
}

/// A budget joined with what has actually been spent this month.
/// Computed in the repository layer; never persisted.
@freezed
class BudgetProgress with _$BudgetProgress {
  const factory BudgetProgress({
    required Budget budget,
    required int spentMinor,
  }) = _BudgetProgress;

  const BudgetProgress._();

  int get remainingMinor => budget.limitMinor - spentMinor;
  bool get isOver => spentMinor > budget.limitMinor;

  /// 0..1 for progress bars (uncapped ratio available via [ratio]).
  double get fraction =>
      budget.limitMinor == 0 ? 0 : (spentMinor / budget.limitMinor).clamp(0, 1);
  double get ratio =>
      budget.limitMinor == 0 ? 0 : spentMinor / budget.limitMinor;
}
