import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/theme/app_colors.dart';
import '../../../core/utils/formatters.dart';
import '../../../data/models/budget.dart';
import '../../../data/models/category.dart';
import '../../../data/providers.dart';

/// Bottom sheet for setting / editing / removing one category's monthly limit.
///
/// Pass [existing] to edit; pass [category] to create for that category.
Future<void> showEditBudgetSheet(
  BuildContext context, {
  Budget? existing,
  TxCategory? category,
}) {
  return showModalBottomSheet(
    context: context,
    isScrollControlled: true,
    builder: (context) => _EditBudgetSheet(
      existing: existing,
      initialCategory: existing?.category ?? category,
    ),
  );
}

class _EditBudgetSheet extends ConsumerStatefulWidget {
  const _EditBudgetSheet({this.existing, this.initialCategory});

  final Budget? existing;
  final TxCategory? initialCategory;

  @override
  ConsumerState<_EditBudgetSheet> createState() => _EditBudgetSheetState();
}

class _EditBudgetSheetState extends ConsumerState<_EditBudgetSheet> {
  late final TextEditingController _limitController;
  late TxCategory _category;

  @override
  void initState() {
    super.initState();
    _category = widget.initialCategory ?? TxCategory.budgetable.first;
    _limitController = TextEditingController(
      text: widget.existing == null
          ? ''
          : (widget.existing!.limitMinor / 100).toStringAsFixed(2),
    );
  }

  @override
  void dispose() {
    _limitController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final isEditing = widget.existing != null;

    return Padding(
      padding: EdgeInsets.fromLTRB(
        AppSpacing.lg,
        0,
        AppSpacing.lg,
        MediaQuery.viewInsetsOf(context).bottom + AppSpacing.xxl,
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            isEditing
                ? 'Edit ${_category.label} budget'
                : 'New monthly budget',
            style: textTheme.titleLarge,
          ),
          const SizedBox(height: AppSpacing.xl),

          if (!isEditing) ...[
            Wrap(
              spacing: AppSpacing.sm,
              runSpacing: AppSpacing.sm,
              children: [
                for (final category in TxCategory.budgetable)
                  ChoiceChip(
                    label: Text(category.label),
                    selected: _category == category,
                    onSelected: (_) => setState(() => _category = category),
                    labelStyle: TextStyle(
                      color: _category == category
                          ? AppColors.textPrimary
                          : AppColors.textSecondary,
                    ),
                    side: BorderSide(
                      color: _category == category
                          ? category.color
                          : AppColors.border,
                    ),
                  ),
              ],
            ),
            const SizedBox(height: AppSpacing.xl),
          ],

          TextField(
            controller: _limitController,
            autofocus: true,
            keyboardType:
                const TextInputType.numberWithOptions(decimal: true),
            inputFormatters: [
              FilteringTextInputFormatter.allow(RegExp(r'^\d{0,7}\.?\d{0,2}')),
            ],
            decoration: const InputDecoration(
              labelText: 'Monthly limit',
              prefixText: r'$ ',
            ),
          ),
          const SizedBox(height: AppSpacing.xl),

          FilledButton(
            onPressed: _save,
            child: Text(isEditing ? 'Save budget' : 'Add budget'),
          ),
          if (isEditing)
            Padding(
              padding: const EdgeInsets.only(top: AppSpacing.sm),
              child: TextButton(
                onPressed: _remove,
                child: Text(
                  'Remove budget (${Formatters.money(widget.existing!.limitMinor)})',
                  style: const TextStyle(color: AppColors.expense),
                ),
              ),
            ),
        ],
      ),
    );
  }

  Future<void> _save() async {
    final value = double.tryParse(_limitController.text);
    if (value == null || value <= 0) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Enter a limit greater than zero')),
      );
      return;
    }
    await ref
        .read(budgetRepositoryProvider)
        .setLimit(_category, (value * 100).round());
    if (mounted) Navigator.pop(context);
  }

  Future<void> _remove() async {
    await ref.read(budgetRepositoryProvider).remove(widget.existing!.id);
    if (mounted) Navigator.pop(context);
  }
}
