import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

import '../../../core/theme/app_colors.dart';
import '../../../core/utils/formatters.dart';
import '../../../data/models/category.dart';
import '../../../data/models/transaction_entry.dart';
import '../../../data/providers.dart';

/// Full-screen form: amount, income/expense toggle, category grid,
/// merchant, optional note, date.
///
/// Pass [existing] to edit an entry (e.g. recategorizing an SMS-imported
/// transaction) instead of creating a new one.
class AddTransactionScreen extends ConsumerStatefulWidget {
  const AddTransactionScreen({super.key, this.existing});

  final TransactionEntry? existing;

  @override
  ConsumerState<AddTransactionScreen> createState() =>
      _AddTransactionScreenState();
}

class _AddTransactionScreenState extends ConsumerState<AddTransactionScreen> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _amountController;
  late final TextEditingController _merchantController;
  late final TextEditingController _noteController;

  late bool _isIncome;
  late TxCategory _category;
  late DateTime _date;
  bool _saving = false;

  bool get _isEditing => widget.existing != null;

  @override
  void initState() {
    super.initState();
    final existing = widget.existing;
    _amountController = TextEditingController(
      text: existing == null
          ? ''
          : (existing.amountMinor / 100).toStringAsFixed(2),
    );
    _merchantController =
        TextEditingController(text: existing?.merchant ?? '');
    _noteController = TextEditingController(text: existing?.note ?? '');
    _isIncome = existing?.isIncome ?? false;
    _category = existing?.category ?? TxCategory.food;
    _date = existing?.date ?? DateTime.now();
  }

  @override
  void dispose() {
    _amountController.dispose();
    _merchantController.dispose();
    _noteController.dispose();
    super.dispose();
  }

  List<TxCategory> get _categories =>
      _isIncome ? TxCategory.incomeCategories : TxCategory.expenseCategories;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;

    return Scaffold(
      appBar: AppBar(
        title: Text(_isEditing ? 'Edit transaction' : 'New transaction'),
        leading: IconButton(
          icon: const Icon(LucideIcons.x),
          onPressed: () => context.pop(),
        ),
      ),
      body: Form(
        key: _formKey,
        child: ListView(
          padding: const EdgeInsets.all(AppSpacing.lg),
          children: [
            _typeToggle(),
            const SizedBox(height: AppSpacing.xxl),

            // Amount — the hero field.
            TextFormField(
              controller: _amountController,
              autofocus: !_isEditing,
              keyboardType: const TextInputType.numberWithOptions(decimal: true),
              inputFormatters: [
                FilteringTextInputFormatter.allow(RegExp(r'^\d{0,7}\.?\d{0,2}')),
              ],
              textAlign: TextAlign.center,
              style: textTheme.displayMedium!.copyWith(
                color: _isIncome ? AppColors.accent : AppColors.textPrimary,
              ),
              decoration: InputDecoration(
                hintText: '₹0.00',
                hintStyle: textTheme.displayMedium!
                    .copyWith(color: AppColors.textTertiary),
                filled: false,
                border: InputBorder.none,
                enabledBorder: InputBorder.none,
                focusedBorder: InputBorder.none,
                errorBorder: InputBorder.none,
                focusedErrorBorder: InputBorder.none,
              ),
              validator: (value) {
                final parsed = double.tryParse(value ?? '');
                if (parsed == null || parsed <= 0) {
                  return 'Enter an amount greater than zero';
                }
                return null;
              },
            ),
            const SizedBox(height: AppSpacing.xxl),

            Text('Category', style: textTheme.titleSmall),
            const SizedBox(height: AppSpacing.md),
            Wrap(
              spacing: AppSpacing.sm,
              runSpacing: AppSpacing.sm,
              children: [
                for (final category in _categories)
                  ChoiceChip(
                    label: Text(category.label),
                    avatar: Icon(
                      category.icon,
                      size: 16,
                      color: _category == category
                          ? category.color
                          : AppColors.textTertiary,
                    ),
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
            const SizedBox(height: AppSpacing.xxl),

            TextFormField(
              controller: _merchantController,
              textCapitalization: TextCapitalization.words,
              decoration: InputDecoration(
                labelText: _isIncome ? 'Source' : 'Merchant',
                hintText: _isIncome ? 'e.g. Acme Corp' : 'e.g. Swiggy',
              ),
              validator: (value) => (value == null || value.trim().isEmpty)
                  ? 'Required'
                  : null,
            ),
            const SizedBox(height: AppSpacing.lg),

            TextFormField(
              controller: _noteController,
              decoration: const InputDecoration(
                labelText: 'Note (optional)',
              ),
            ),
            const SizedBox(height: AppSpacing.lg),

            // Date picker row.
            InkWell(
              onTap: _pickDate,
              borderRadius: AppRadius.cardRadius,
              child: InputDecorator(
                decoration: const InputDecoration(
                  labelText: 'Date',
                  suffixIcon: Icon(
                    LucideIcons.calendar,
                    size: 18,
                    color: AppColors.textTertiary,
                  ),
                ),
                child: Text(Formatters.shortDate(_date)),
              ),
            ),
            const SizedBox(height: AppSpacing.xxxl),

            FilledButton(
              onPressed: _saving ? null : _save,
              child: Text(
                _isEditing
                    ? 'Save changes'
                    : (_isIncome ? 'Add income' : 'Add expense'),
              ),
            ),
          ],
        ),
      ),
    );
  }

  /// Segmented expense/income switch.
  Widget _typeToggle() {
    return Container(
      padding: const EdgeInsets.all(AppSpacing.xs),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: AppRadius.cardRadius,
        border: Border.all(color: AppColors.border),
      ),
      child: Row(
        children: [
          _toggleOption('Expense', !_isIncome, AppColors.expense,
              () => _setType(isIncome: false)),
          _toggleOption('Income', _isIncome, AppColors.accent,
              () => _setType(isIncome: true)),
        ],
      ),
    );
  }

  Widget _toggleOption(
    String label,
    bool selected,
    Color color,
    VoidCallback onTap,
  ) {
    return Expanded(
      child: GestureDetector(
        onTap: onTap,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 200),
          padding: const EdgeInsets.symmetric(vertical: AppSpacing.md),
          decoration: BoxDecoration(
            color: selected ? color.withValues(alpha: 0.15) : Colors.transparent,
            borderRadius: AppRadius.chipRadius,
          ),
          child: Text(
            label,
            textAlign: TextAlign.center,
            style: Theme.of(context).textTheme.titleSmall!.copyWith(
                  color: selected ? color : AppColors.textSecondary,
                ),
          ),
        ),
      ),
    );
  }

  void _setType({required bool isIncome}) {
    setState(() {
      _isIncome = isIncome;
      if (!_categories.contains(_category)) {
        _category = _categories.first;
      }
    });
  }

  Future<void> _pickDate() async {
    final picked = await showDatePicker(
      context: context,
      initialDate: _date,
      firstDate: DateTime(2020),
      lastDate: DateTime.now(),
    );
    if (picked != null) {
      final now = DateTime.now();
      setState(() {
        // Keep a realistic time of day on the picked date.
        _date = DateTime(
          picked.year, picked.month, picked.day, now.hour, now.minute);
      });
    }
  }

  Future<void> _save() async {
    if (!_formKey.currentState!.validate()) return;
    setState(() => _saving = true);

    final amountMinor = (double.parse(_amountController.text) * 100).round();
    final note = _noteController.text.trim();
    final repo = ref.read(transactionRepositoryProvider);

    if (_isEditing) {
      await repo.update(widget.existing!.copyWith(
        merchant: _merchantController.text.trim(),
        category: _category,
        amountMinor: amountMinor,
        isIncome: _isIncome,
        date: _date,
        note: note.isEmpty ? null : note,
      ));
    } else {
      await repo.add(
        merchant: _merchantController.text.trim(),
        category: _category,
        amountMinor: amountMinor,
        isIncome: _isIncome,
        date: _date,
        note: note.isEmpty ? null : note,
      );
    }

    if (mounted) context.pop();
  }
}
