import 'package:flutter/material.dart';

import '../theme/app_colors.dart';
import '../utils/formatters.dart';

/// Money rendered with semantic color: mint for income, muted red for
/// expenses, plain for neutral figures.
class AmountText extends StatelessWidget {
  const AmountText(
    this.minorUnits, {
    super.key,
    this.isIncome,
    this.signed = false,
    this.style,
  });

  /// Amount in minor units (cents).
  final int minorUnits;

  /// null = neutral (primary text color).
  final bool? isIncome;

  /// Prefix with +/- (only meaningful when [isIncome] is set).
  final bool signed;

  final TextStyle? style;

  @override
  Widget build(BuildContext context) {
    final color = switch (isIncome) {
      true => AppColors.accent,
      false => AppColors.expense,
      null => AppColors.textPrimary,
    };

    final text = signed && isIncome != null
        ? Formatters.signedMoney(minorUnits, isIncome: isIncome!)
        : Formatters.money(minorUnits);

    final base = style ?? Theme.of(context).textTheme.titleSmall!;
    return Text(
      text,
      style: base.copyWith(color: color, fontFeatures: const [
        FontFeature.tabularFigures(),
      ]),
    );
  }
}
