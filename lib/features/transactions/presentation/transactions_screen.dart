import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

import '../../../core/router/app_router.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/utils/formatters.dart';
import '../../../core/widgets/empty_state.dart';
import '../../../core/widgets/transaction_tile.dart';
import '../../../data/models/category.dart';
import '../../../data/models/transaction_entry.dart';
import '../../../data/providers.dart';
import '../providers/transaction_providers.dart';

/// Searchable, filterable transaction history grouped by day.
class TransactionsScreen extends ConsumerWidget {
  const TransactionsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final entries = ref.watch(filteredTransactionsProvider);
    final groups = _groupByDay(entries);

    return Scaffold(
      appBar: AppBar(title: const Text('Transactions')),
      floatingActionButton: FloatingActionButton(
        onPressed: () => context.push(Routes.addTransaction),
        child: const Icon(LucideIcons.plus),
      ),
      body: Column(
        children: [
          const Padding(
            padding: EdgeInsets.fromLTRB(
              AppSpacing.lg, 0, AppSpacing.lg, AppSpacing.md),
            child: _SearchField(),
          ),
          const _FilterChips(),
          const SizedBox(height: AppSpacing.sm),
          Expanded(
            child: groups.isEmpty
                ? const EmptyState(
                    icon: LucideIcons.searchX,
                    title: 'No transactions found',
                    subtitle: 'Try a different search or filter.',
                  )
                : ListView.builder(
                    padding: const EdgeInsets.only(bottom: 96),
                    itemCount: groups.length,
                    itemBuilder: (context, index) {
                      final group = groups[index];
                      return Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Padding(
                            padding: const EdgeInsets.fromLTRB(
                              AppSpacing.lg,
                              AppSpacing.lg,
                              AppSpacing.lg,
                              AppSpacing.xs,
                            ),
                            child: Text(
                              Formatters.dayHeader(group.day),
                              style: Theme.of(context)
                                  .textTheme
                                  .labelMedium!
                                  .copyWith(color: AppColors.textSecondary),
                            ),
                          ),
                          for (final entry in group.entries)
                            TransactionTile(
                              entry: entry,
                              onLongPress: () =>
                                  _showActions(context, ref, entry),
                            ),
                        ],
                      );
                    },
                  ),
          ),
        ],
      ),
    );
  }

  List<({DateTime day, List<TransactionEntry> entries})> _groupByDay(
    List<TransactionEntry> entries,
  ) {
    final groups = <DateTime, List<TransactionEntry>>{};
    for (final entry in entries) {
      final day = DateTime(entry.date.year, entry.date.month, entry.date.day);
      groups.putIfAbsent(day, () => []).add(entry);
    }
    return [
      for (final day in groups.keys)
        (day: day, entries: groups[day]!),
    ];
  }

  /// Long-press menu: edit (recategorize SMS imports, fix typos) or delete.
  Future<void> _showActions(
    BuildContext context,
    WidgetRef ref,
    TransactionEntry entry,
  ) async {
    await showModalBottomSheet<void>(
      context: context,
      builder: (sheetContext) => SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            ListTile(
              leading: const Icon(LucideIcons.pencil, size: 20),
              title: const Text('Edit'),
              subtitle: Text(
                entry.merchant,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
              onTap: () {
                Navigator.pop(sheetContext);
                context.push(Routes.editTransaction, extra: entry);
              },
            ),
            ListTile(
              leading: const Icon(LucideIcons.trash2,
                  size: 20, color: AppColors.expense),
              title: const Text(
                'Delete',
                style: TextStyle(color: AppColors.expense),
              ),
              onTap: () {
                Navigator.pop(sheetContext);
                _confirmDelete(context, ref, entry);
              },
            ),
            const SizedBox(height: AppSpacing.sm),
          ],
        ),
      ),
    );
  }

  Future<void> _confirmDelete(
    BuildContext context,
    WidgetRef ref,
    TransactionEntry entry,
  ) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Delete transaction?'),
        content: Text('${entry.merchant} · '
            '${Formatters.money(entry.amountMinor)}'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text(
              'Delete',
              style: TextStyle(color: AppColors.expense),
            ),
          ),
        ],
      ),
    );
    if (confirmed == true) {
      await ref.read(transactionRepositoryProvider).delete(entry.id);
    }
  }
}

class _SearchField extends ConsumerWidget {
  const _SearchField();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return TextField(
      onChanged: ref.read(txFilterProvider.notifier).setQuery,
      textInputAction: TextInputAction.search,
      decoration: const InputDecoration(
        hintText: 'Search merchants, categories, notes…',
        prefixIcon: Icon(
          LucideIcons.search,
          size: 18,
          color: AppColors.textTertiary,
        ),
        isDense: true,
      ),
    );
  }
}

/// All / Income / Expense + per-category chips in one scrollable row.
class _FilterChips extends ConsumerWidget {
  const _FilterChips();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final filter = ref.watch(txFilterProvider);
    final notifier = ref.read(txFilterProvider.notifier);

    return SizedBox(
      height: 40,
      child: ListView(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.symmetric(horizontal: AppSpacing.lg),
        children: [
          _chip(
            label: 'All',
            selected: filter.type == TxTypeFilter.all && filter.category == null,
            onTap: () {
              notifier.setType(TxTypeFilter.all);
              notifier.setCategory(null);
            },
          ),
          _chip(
            label: 'Income',
            selected: filter.type == TxTypeFilter.income,
            onTap: () => notifier.setType(TxTypeFilter.income),
          ),
          _chip(
            label: 'Expense',
            selected: filter.type == TxTypeFilter.expense,
            onTap: () => notifier.setType(TxTypeFilter.expense),
          ),
          for (final category in TxCategory.values)
            _chip(
              label: category.label,
              selected: filter.category == category,
              onTap: () => notifier.setCategory(
                filter.category == category ? null : category,
              ),
            ),
        ],
      ),
    );
  }

  Widget _chip({
    required String label,
    required bool selected,
    required VoidCallback onTap,
  }) {
    return Padding(
      padding: const EdgeInsets.only(right: AppSpacing.sm),
      child: FilterChip(
        label: Text(label),
        selected: selected,
        onSelected: (_) => onTap(),
        labelStyle: TextStyle(
          color: selected ? AppColors.accent : AppColors.textSecondary,
        ),
        side: BorderSide(
          color: selected ? AppColors.accent : AppColors.border,
        ),
      ),
    );
  }
}
