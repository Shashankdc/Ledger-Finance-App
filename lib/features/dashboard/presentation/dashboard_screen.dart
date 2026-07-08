import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

import '../../../core/router/app_router.dart';
import '../../../core/settings/settings_providers.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/utils/formatters.dart';
import '../../../core/widgets/app_card.dart';
import '../../../core/widgets/empty_state.dart';
import '../../../core/widgets/section_header.dart';
import '../../../core/widgets/summary_card.dart';
import '../../../core/widgets/transaction_tile.dart';
import '../providers/dashboard_providers.dart';
import 'widgets/category_donut.dart';
import 'widgets/spending_bar_chart.dart';

/// Home tab: balance hero, monthly summary row, spending trend,
/// category breakdown, and a recent-activity preview.
class DashboardScreen extends ConsumerWidget {
  const DashboardScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final balance = ref.watch(totalBalanceProvider);
    final summary = ref.watch(monthlySummaryProvider);
    final trend = ref.watch(spendingByMonthProvider);
    final breakdown = ref.watch(categoryBreakdownProvider);
    final recent = ref.watch(recentTransactionsProvider);
    final userName = ref.watch(userNameProvider);

    final textTheme = Theme.of(context).textTheme;

    return Scaffold(
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.fromLTRB(
            AppSpacing.lg,
            AppSpacing.lg,
            AppSpacing.lg,
            AppSpacing.xxxl,
          ),
          children: [
            // -- Greeting + balance hero --------------------------------
            // Tap the greeting to set your name (persisted in prefs).
            GestureDetector(
              onTap: () => _editName(context, ref, userName),
              child: Text(
                _greeting(userName),
                style: textTheme.bodyMedium!
                    .copyWith(color: AppColors.textSecondary),
              ),
            ),
            const SizedBox(height: AppSpacing.xs),
            Text('Total balance', style: textTheme.titleSmall),
            const SizedBox(height: AppSpacing.xs),
            Text(
              Formatters.money(balance),
              style: textTheme.displayLarge!.copyWith(
                color: balance >= 0
                    ? AppColors.textPrimary
                    : AppColors.expense,
                fontFeatures: const [FontFeature.tabularFigures()],
              ),
            ),
            const SizedBox(height: AppSpacing.xl),

            // -- This month at a glance ----------------------------------
            Row(
              children: [
                Expanded(
                  child: SummaryCard(
                    label: 'Income',
                    minorUnits: summary.incomeMinor,
                    icon: LucideIcons.arrowDownLeft,
                    color: AppColors.accent,
                  ),
                ),
                const SizedBox(width: AppSpacing.md),
                Expanded(
                  child: SummaryCard(
                    label: 'Spending',
                    minorUnits: summary.spendingMinor,
                    icon: LucideIcons.arrowUpRight,
                    color: AppColors.expense,
                    iconColor: AppColors.expense,
                  ),
                ),
                const SizedBox(width: AppSpacing.md),
                Expanded(
                  child: SummaryCard(
                    label: 'Net',
                    minorUnits: summary.netMinor,
                    icon: LucideIcons.scale,
                    color: summary.netMinor >= 0
                        ? AppColors.accent
                        : AppColors.expense,
                    iconColor: AppColors.textSecondary,
                  ),
                ),
              ],
            ),

            // -- Spending trend ------------------------------------------
            const SectionHeader(title: 'Spending'),
            AppCard(child: SpendingTrendCardBody(trend: trend)),

            // -- Category breakdown ---------------------------------------
            SectionHeader(
              title: 'Categories',
              actionLabel: 'Budgets',
              onAction: () => context.go(Routes.budget),
            ),
            AppCard(
              child: breakdown.isEmpty
                  ? const EmptyState(
                      icon: LucideIcons.pieChart,
                      title: 'Nothing spent yet this month',
                    )
                  : CategoryDonut(data: breakdown),
            ),

            // -- Recent activity -------------------------------------------
            SectionHeader(
              title: 'Recent transactions',
              actionLabel: 'See all',
              onAction: () => context.go(Routes.transactions),
            ),
            AppCard(
              padding: const EdgeInsets.symmetric(vertical: AppSpacing.xs),
              child: Column(
                children: [
                  for (final entry in recent) TransactionTile(entry: entry),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  String _greeting(String userName) {
    final hour = DateTime.now().hour;
    final salutation = switch (hour) {
      < 12 => 'Good morning',
      < 17 => 'Good afternoon',
      _ => 'Good evening',
    };
    return userName.isEmpty ? '$salutation 👋' : '$salutation, $userName 👋';
  }

  Future<void> _editName(
    BuildContext context,
    WidgetRef ref,
    String current,
  ) async {
    final controller = TextEditingController(text: current);
    final name = await showDialog<String>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Your name'),
        content: TextField(
          controller: controller,
          autofocus: true,
          textCapitalization: TextCapitalization.words,
          decoration: const InputDecoration(hintText: 'e.g. Alex'),
          onSubmitted: (value) => Navigator.pop(dialogContext, value),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(dialogContext, controller.text),
            child: const Text('Save'),
          ),
        ],
      ),
    );
    if (name != null) {
      await ref.read(userNameProvider.notifier).setName(name);
    }
  }
}

/// Thin wrappers so the chart widgets stay import-light in this file.
class SpendingTrendCardBody extends StatelessWidget {
  const SpendingTrendCardBody({super.key, required this.trend});

  final List<MonthSpend> trend;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Last 6 months',
          style: Theme.of(context)
              .textTheme
              .labelSmall!
              .copyWith(color: AppColors.textTertiary),
        ),
        const SizedBox(height: AppSpacing.lg),
        SpendingBarChart(data: trend),
      ],
    );
  }
}
