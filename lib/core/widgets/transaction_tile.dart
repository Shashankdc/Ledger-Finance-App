import 'package:flutter/material.dart';

import '../../data/models/transaction_entry.dart';
import '../theme/app_colors.dart';
import '../utils/formatters.dart';
import 'amount_text.dart';
import 'category_icon.dart';

/// One transaction row: category glyph, merchant + category label,
/// signed colored amount + time. Used on the dashboard preview and the
/// full transactions list.
class TransactionTile extends StatelessWidget {
  const TransactionTile({super.key, required this.entry, this.onLongPress});

  final TransactionEntry entry;
  final VoidCallback? onLongPress;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;

    return InkWell(
      onLongPress: onLongPress,
      borderRadius: AppRadius.chipRadius,
      child: Padding(
        padding: const EdgeInsets.symmetric(
          horizontal: AppSpacing.lg,
          vertical: AppSpacing.md,
        ),
        child: Row(
          children: [
            CategoryIcon(entry.category),
            const SizedBox(width: AppSpacing.md),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    entry.merchant,
                    style: textTheme.titleSmall,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                  const SizedBox(height: 2),
                  Text(entry.category.label, style: textTheme.bodySmall),
                ],
              ),
            ),
            const SizedBox(width: AppSpacing.md),
            Column(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                AmountText(
                  entry.amountMinor,
                  isIncome: entry.isIncome,
                  signed: true,
                ),
                const SizedBox(height: 2),
                Text(Formatters.time(entry.date), style: textTheme.bodySmall),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
