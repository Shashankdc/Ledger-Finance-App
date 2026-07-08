import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

import '../../../core/theme/app_colors.dart';
import '../../../core/utils/formatters.dart';
import '../../../data/providers.dart';

/// Bottom sheet for creating a savings goal (name, target, date).
Future<void> showAddGoalSheet(BuildContext context) {
  return showModalBottomSheet(
    context: context,
    isScrollControlled: true,
    builder: (context) => const _AddGoalSheet(),
  );
}

class _AddGoalSheet extends ConsumerStatefulWidget {
  const _AddGoalSheet();

  @override
  ConsumerState<_AddGoalSheet> createState() => _AddGoalSheetState();
}

class _AddGoalSheetState extends ConsumerState<_AddGoalSheet> {
  final _formKey = GlobalKey<FormState>();
  final _nameController = TextEditingController();
  final _targetController = TextEditingController();
  DateTime _targetDate = DateTime.now().add(const Duration(days: 180));

  @override
  void dispose() {
    _nameController.dispose();
    _targetController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.fromLTRB(
        AppSpacing.lg,
        0,
        AppSpacing.lg,
        MediaQuery.viewInsetsOf(context).bottom + AppSpacing.xxl,
      ),
      child: Form(
        key: _formKey,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('New goal', style: Theme.of(context).textTheme.titleLarge),
            const SizedBox(height: AppSpacing.xl),
            TextFormField(
              controller: _nameController,
              autofocus: true,
              textCapitalization: TextCapitalization.words,
              decoration: const InputDecoration(
                labelText: 'Goal name',
                hintText: 'e.g. Emergency Fund',
              ),
              validator: (value) => (value == null || value.trim().isEmpty)
                  ? 'Give your goal a name'
                  : null,
            ),
            const SizedBox(height: AppSpacing.lg),
            TextFormField(
              controller: _targetController,
              keyboardType:
                  const TextInputType.numberWithOptions(decimal: true),
              inputFormatters: [
                FilteringTextInputFormatter.allow(
                    RegExp(r'^\d{0,8}\.?\d{0,2}')),
              ],
              decoration: const InputDecoration(
                labelText: 'Target amount',
                prefixText: r'$ ',
              ),
              validator: (value) {
                final parsed = double.tryParse(value ?? '');
                if (parsed == null || parsed <= 0) {
                  return 'Enter a target greater than zero';
                }
                return null;
              },
            ),
            const SizedBox(height: AppSpacing.lg),
            InkWell(
              onTap: _pickDate,
              borderRadius: AppRadius.cardRadius,
              child: InputDecorator(
                decoration: const InputDecoration(
                  labelText: 'Target date',
                  suffixIcon: Icon(
                    LucideIcons.calendar,
                    size: 18,
                    color: AppColors.textTertiary,
                  ),
                ),
                child: Text(Formatters.shortDate(_targetDate)),
              ),
            ),
            const SizedBox(height: AppSpacing.xl),
            FilledButton(onPressed: _save, child: const Text('Create goal')),
          ],
        ),
      ),
    );
  }

  Future<void> _pickDate() async {
    final picked = await showDatePicker(
      context: context,
      initialDate: _targetDate,
      firstDate: DateTime.now(),
      lastDate: DateTime.now().add(const Duration(days: 365 * 10)),
    );
    if (picked != null) setState(() => _targetDate = picked);
  }

  Future<void> _save() async {
    if (!_formKey.currentState!.validate()) return;
    await ref.read(goalRepositoryProvider).addGoal(
          name: _nameController.text.trim(),
          targetMinor:
              (double.parse(_targetController.text) * 100).round(),
          targetDate: _targetDate,
        );
    if (mounted) Navigator.pop(context);
  }
}
