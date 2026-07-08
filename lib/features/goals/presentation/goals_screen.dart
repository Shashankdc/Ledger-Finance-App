import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

import '../../../core/router/app_router.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/utils/formatters.dart';
import '../../../core/widgets/app_card.dart';
import '../../../core/widgets/empty_state.dart';
import '../../../core/widgets/ledger_progress_bar.dart';
import '../../../data/models/goal.dart';
import '../providers/goal_providers.dart';
import 'add_goal_sheet.dart';

/// Savings goals tab.
class GoalsScreen extends ConsumerWidget {
  const GoalsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final goals = ref.watch(goalsProvider).valueOrNull ?? const [];

    return Scaffold(
      appBar: AppBar(title: const Text('Goals')),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => showAddGoalSheet(context),
        icon: const Icon(LucideIcons.plus),
        label: const Text('Add goal'),
      ),
      body: goals.isEmpty
          ? const EmptyState(
              icon: LucideIcons.target,
              title: 'No goals yet',
              subtitle: 'Create a savings goal to start tracking progress.',
            )
          : ListView.separated(
              padding: const EdgeInsets.fromLTRB(
                AppSpacing.lg,
                AppSpacing.sm,
                AppSpacing.lg,
                96,
              ),
              itemCount: goals.length,
              separatorBuilder: (_, __) =>
                  const SizedBox(height: AppSpacing.md),
              itemBuilder: (context, index) => _GoalCard(item: goals[index]),
            ),
    );
  }
}

class _GoalCard extends StatelessWidget {
  const _GoalCard({required this.item});

  final GoalWithProgress item;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final goal = item.goal;

    return AppCard(
      onTap: () => context.push(Routes.goalDetail(goal.id)),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(child: Text(goal.name, style: textTheme.titleMedium)),
              if (item.isComplete)
                const Icon(LucideIcons.checkCircle2,
                    color: AppColors.accent, size: 20)
              else
                Text(
                  '${(item.fraction * 100).round()}%',
                  style: textTheme.titleSmall!
                      .copyWith(color: AppColors.accent),
                ),
            ],
          ),
          const SizedBox(height: AppSpacing.sm),
          Row(
            children: [
              Text(
                Formatters.money(item.savedMinor),
                style: textTheme.titleSmall!
                    .copyWith(color: AppColors.accent),
              ),
              Text(
                ' of ${Formatters.money(goal.targetMinor)}',
                style: textTheme.bodySmall,
              ),
              const Spacer(),
              const Icon(LucideIcons.calendar,
                  size: 12, color: AppColors.textTertiary),
              const SizedBox(width: AppSpacing.xs),
              Text(
                Formatters.shortDate(goal.targetDate),
                style: textTheme.bodySmall,
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.md),
          LedgerProgressBar(
            value: item.fraction,
            // Goal progress hitting 100% is a win, not an overrun.
            overColor: AppColors.accent,
          ),
        ],
      ),
    );
  }
}
