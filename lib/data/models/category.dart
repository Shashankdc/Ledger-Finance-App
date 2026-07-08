import 'package:flutter/material.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

import '../../core/theme/app_colors.dart';

/// Spending / income categories.
///
/// Kept as a plain enum (not a DB table) so icon + color mapping is
/// exhaustive at compile time. The enum name is what gets persisted in Drift.
enum TxCategory {
  food('Food & Dining', LucideIcons.utensils, AppColors.catFood),
  transport('Transport', LucideIcons.car, AppColors.catTransport),
  bills('Bills & Utilities', LucideIcons.receipt, AppColors.catBills),
  shopping('Shopping', LucideIcons.shoppingBag, AppColors.catShopping),
  entertainment('Entertainment', LucideIcons.clapperboard, AppColors.catEntertainment),
  health('Health', LucideIcons.heartPulse, AppColors.catHealth),
  salary('Salary', LucideIcons.wallet, AppColors.catSalary),
  other('Other', LucideIcons.shapes, AppColors.catOther);

  const TxCategory(this.label, this.icon, this.color);

  final String label;
  final IconData icon;
  final Color color;

  /// Categories that make sense as an expense budget.
  static List<TxCategory> get budgetable =>
      values.where((c) => c != TxCategory.salary).toList();

  /// Categories offered when logging an expense.
  static List<TxCategory> get expenseCategories => budgetable;

  /// Categories offered when logging income.
  static List<TxCategory> get incomeCategories =>
      const [TxCategory.salary, TxCategory.other];
}
