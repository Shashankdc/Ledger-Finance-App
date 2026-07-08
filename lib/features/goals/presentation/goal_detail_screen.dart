import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

import '../../../core/theme/app_colors.dart';
import '../../../core/utils/formatters.dart';
import '../../../core/widgets/app_card.dart';
import '../../../core/widgets/progress_ring.dart';
import '../../../core/widgets/section_header.dart';
import '../../../data/models/goal.dart';
import '../../../data/providers.dart';
import '../providers/goal_providers.dart';

/// Goal detail: big progress ring, quick stats, contribute button,
/// and the full contribution history.
class GoalDetailScreen extends ConsumerWidget {
  const GoalDetailScreen({super.key, required this.goalId});

  final int goalId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final item = ref.watch(goalDetailProvider(goalId)).valueOrNull;

    if (item == null) {
      // Deleted (or still loading on first frame).
      return Scaffold(appBar: AppBar(), body: const SizedBox.shrink());
    }

    final textTheme = Theme.of(context).textTheme;
    final goal = item.goal;

    return Scaffold(
      appBar: AppBar(
        title: Text(goal.name),
        actions: [
          IconButton(
            tooltip: 'Delete goal',
            icon: const Icon(LucideIcons.trash2, size: 20),
            onPressed: () => _confirmDelete(context, ref, goal),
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
          AppCard(
            padding: const EdgeInsets.all(AppSpacing.xxl),
            child: Column(
              children: [
                ProgressRing(
                  value: item.fraction,
                  size: 160,
                  strokeWidth: 14,
                  overColor: AppColors.accent,
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(
                        '${(item.fraction * 100).round()}%',
                        style: textTheme.displayMedium!
                            .copyWith(color: AppColors.accent),
                      ),
                      Text(
                        'saved',
                        style: textTheme.labelSmall!
                            .copyWith(color: AppColors.textTertiary),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: AppSpacing.xl),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                  children: [
                    _stat(context, 'Saved', Formatters.money(item.savedMinor),
                        AppColors.accent),
                    _stat(context, 'Target',
                        Formatters.money(goal.targetMinor), null),
                    _stat(context, 'To go',
                        Formatters.money(item.remainingMinor), null),
                  ],
                ),
                const SizedBox(height: AppSpacing.lg),
                Text(
                  'Target date · ${Formatters.shortDate(goal.targetDate)}',
                  style: textTheme.bodySmall,
                ),
                const SizedBox(height: AppSpacing.xl),
                FilledButton.icon(
                  onPressed: item.isComplete
                      ? null
                      : () => _showContributeSheet(context, ref, item),
                  icon: const Icon(LucideIcons.piggyBank, size: 18),
                  label: Text(
                    item.isComplete ? 'Goal reached 🎉' : 'Contribute',
                  ),
                ),
              ],
            ),
          ),
          const SectionHeader(title: 'History'),
          AppCard(
            padding: const EdgeInsets.symmetric(vertical: AppSpacing.sm),
            child: item.contributions.isEmpty
                ? Padding(
                    padding: const EdgeInsets.all(AppSpacing.lg),
                    child: Text(
                      'No contributions yet.',
                      style: textTheme.bodySmall,
                      textAlign: TextAlign.center,
                    ),
                  )
                : Column(
                    children: [
                      for (final contribution in item.contributions)
                        ListTile(
                          dense: true,
                          leading: Container(
                            width: 34,
                            height: 34,
                            decoration: BoxDecoration(
                              color: AppColors.accentDim,
                              borderRadius: BorderRadius.circular(10),
                            ),
                            child: const Icon(
                              LucideIcons.arrowUpRight,
                              size: 16,
                              color: AppColors.accent,
                            ),
                          ),
                          title: Text(
                            'Contribution',
                            style: textTheme.titleSmall,
                          ),
                          subtitle: Text(
                            Formatters.shortDate(contribution.date),
                            style: textTheme.bodySmall,
                          ),
                          trailing: Text(
                            '+${Formatters.money(contribution.amountMinor)}',
                            style: textTheme.titleSmall!
                                .copyWith(color: AppColors.accent),
                          ),
                        ),
                    ],
                  ),
          ),
        ],
      ),
    );
  }

  Widget _stat(
    BuildContext context,
    String label,
    String value,
    Color? color,
  ) {
    final textTheme = Theme.of(context).textTheme;
    return Column(
      children: [
        Text(
          value,
          style: textTheme.titleSmall!.copyWith(
            color: color ?? AppColors.textPrimary,
            fontFeatures: const [FontFeature.tabularFigures()],
          ),
        ),
        const SizedBox(height: 2),
        Text(label,
            style:
                textTheme.labelSmall!.copyWith(color: AppColors.textTertiary)),
      ],
    );
  }

  void _showContributeSheet(
    BuildContext context,
    WidgetRef ref,
    GoalWithProgress item,
  ) {
    final controller = TextEditingController();

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      builder: (sheetContext) => Padding(
        padding: EdgeInsets.fromLTRB(
          AppSpacing.lg,
          0,
          AppSpacing.lg,
          MediaQuery.viewInsetsOf(sheetContext).bottom + AppSpacing.xxl,
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Contribute to ${item.goal.name}',
              style: Theme.of(sheetContext).textTheme.titleLarge,
            ),
            const SizedBox(height: AppSpacing.xs),
            Text(
              '${Formatters.money(item.remainingMinor)} to go',
              style: Theme.of(sheetContext).textTheme.bodySmall,
            ),
            const SizedBox(height: AppSpacing.xl),
            TextField(
              controller: controller,
              autofocus: true,
              keyboardType:
                  const TextInputType.numberWithOptions(decimal: true),
              inputFormatters: [
                FilteringTextInputFormatter.allow(
                    RegExp(r'^\d{0,7}\.?\d{0,2}')),
              ],
              decoration: const InputDecoration(
                labelText: 'Amount',
                prefixText: r'$ ',
              ),
            ),
            const SizedBox(height: AppSpacing.xl),
            FilledButton(
              onPressed: () async {
                final value = double.tryParse(controller.text);
                if (value == null || value <= 0) return;
                await ref
                    .read(goalRepositoryProvider)
                    .contribute(item.goal.id, (value * 100).round(),
                        DateTime.now());
                if (sheetContext.mounted) Navigator.pop(sheetContext);
              },
              child: const Text('Add contribution'),
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _confirmDelete(
    BuildContext context,
    WidgetRef ref,
    Goal goal,
  ) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Delete goal?'),
        content: Text(
          '"${goal.name}" and its contribution history will be removed.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext, false),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(dialogContext, true),
            child: const Text(
              'Delete',
              style: TextStyle(color: AppColors.expense),
            ),
          ),
        ],
      ),
    );
    if (confirmed == true) {
      await ref.read(goalRepositoryProvider).deleteGoal(goal.id);
      if (context.mounted) context.pop();
    }
  }
}
