import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

import '../../../core/theme/app_colors.dart';
import '../../../core/utils/formatters.dart';
import '../../../core/widgets/app_card.dart';
import '../../../core/widgets/category_icon.dart';
import '../../../core/widgets/empty_state.dart';
import '../../../core/widgets/ledger_progress_bar.dart';
import '../../../core/widgets/progress_ring.dart';
import '../../../core/widgets/section_header.dart';
import '../../../data/models/budget.dart';
import '../providers/budget_providers.dart';
import 'edit_budget_sheet.dart';

/// Monthly budget tab: total ring up top, per-category cards below.
class BudgetScreen extends ConsumerWidget {
  const BudgetScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final progress = ref.watch(budgetProgressProvider).valueOrNull ?? const [];
    final totals = ref.watch(budgetTotalsProvider);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Budget'),
        actions: [
          IconButton(
            tooltip: 'Add budget',
            icon: const Icon(LucideIcons.plus),
            onPressed: () => showEditBudgetSheet(context),
          ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(
          AppSpacing.lg,
          AppSpacing.sm,
          AppSpacing.lg,
          AppSpacing.xxxl,
        ),
        children: [
          _OverviewCard(totals: totals),
          const SectionHeader(title: 'Category budgets'),
          if (progress.isEmpty)
            const AppCard(
              child: EmptyState(
                icon: LucideIcons.pieChart,
                title: 'No budgets yet',
                subtitle: 'Add a monthly limit per category with the + button.',
              ),
            )
          else
            for (final item in progress)
              Padding(
                padding: const EdgeInsets.only(bottom: AppSpacing.md),
                child: _BudgetCard(item: item),
              ),
        ],
      ),
    );
  }
}

/// Ring + totals for the whole month.
class _OverviewCard extends StatelessWidget {
  const _OverviewCard({required this.totals});

  final BudgetTotals totals;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final ratio = totals.limitMinor == 0
        ? 0.0
        : totals.spentMinor / totals.limitMinor;
    final remaining = totals.limitMinor - totals.spentMinor;

    return AppCard(
      padding: const EdgeInsets.all(AppSpacing.xl),
      child: Row(
        children: [
          ProgressRing(
            value: ratio,
            size: 120,
            strokeWidth: 11,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  '${(ratio * 100).round()}%',
                  style: textTheme.headlineMedium!.copyWith(
                    color: ratio >= 1 ? AppColors.expense : AppColors.accent,
                  ),
                ),
                Text(
                  'used',
                  style: textTheme.labelSmall!
                      .copyWith(color: AppColors.textTertiary),
                ),
              ],
            ),
          ),
          const SizedBox(width: AppSpacing.xl),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  Formatters.monthYear(DateTime.now()),
                  style: textTheme.labelSmall!
                      .copyWith(color: AppColors.textTertiary),
                ),
                const SizedBox(height: AppSpacing.sm),
                _statLine(context, 'Budgeted', Formatters.money(totals.limitMinor)),
                _statLine(context, 'Spent', Formatters.money(totals.spentMinor)),
                const Divider(height: AppSpacing.lg),
                _statLine(
                  context,
                  remaining >= 0 ? 'Remaining' : 'Over by',
                  Formatters.money(remaining.abs()),
                  valueColor:
                      remaining >= 0 ? AppColors.accent : AppColors.expense,
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _statLine(
    BuildContext context,
    String label,
    String value, {
    Color? valueColor,
  }) {
    final textTheme = Theme.of(context).textTheme;
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 2),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            label,
            style:
                textTheme.bodySmall!.copyWith(color: AppColors.textSecondary),
          ),
          Text(
            value,
            style: textTheme.titleSmall!.copyWith(
              color: valueColor ?? AppColors.textPrimary,
              fontFeatures: const [FontFeature.tabularFigures()],
            ),
          ),
        ],
      ),
    );
  }
}

/// One category's budget: icon, spent/limit bar, remaining. Tap to edit.
class _BudgetCard extends StatelessWidget {
  const _BudgetCard({required this.item});

  final BudgetProgress item;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final category = item.budget.category;

    return AppCard(
      onTap: () => showEditBudgetSheet(context, existing: item.budget),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              CategoryIcon(category, size: 36),
              const SizedBox(width: AppSpacing.md),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(category.label, style: textTheme.titleSmall),
                    const SizedBox(height: 2),
                    Text(
                      '${Formatters.money(item.spentMinor)} of '
                      '${Formatters.money(item.budget.limitMinor)}',
                      style: textTheme.bodySmall,
                    ),
                  ],
                ),
              ),
              Text(
                item.isOver
                    ? '${Formatters.money(item.remainingMinor.abs())} over'
                    : '${Formatters.money(item.remainingMinor)} left',
                style: textTheme.labelMedium!.copyWith(
                  color: item.isOver ? AppColors.expense : AppColors.accent,
                ),
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.md),
          LedgerProgressBar(value: item.ratio, color: category.color),
        ],
      ),
    );
  }
}
