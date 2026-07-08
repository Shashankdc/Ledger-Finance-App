import 'package:flutter/material.dart';

import '../theme/app_colors.dart';

/// Rounded linear progress bar with an animated fill.
/// Turns [overColor] when [value] >= 1 (e.g. budget blown).
class LedgerProgressBar extends StatelessWidget {
  const LedgerProgressBar({
    super.key,
    required this.value,
    this.color = AppColors.accent,
    this.overColor = AppColors.expense,
    this.height = 8,
  });

  /// Uncapped fraction; rendering clamps to 1.0.
  final double value;
  final Color color;
  final Color overColor;
  final double height;

  @override
  Widget build(BuildContext context) {
    final fillColor = value >= 1 ? overColor : color;

    return ClipRRect(
      borderRadius: BorderRadius.circular(height / 2),
      child: SizedBox(
        height: height,
        child: Stack(
          children: [
            Container(color: AppColors.surfaceRaised),
            AnimatedFractionallySizedBox(
              duration: const Duration(milliseconds: 500),
              curve: Curves.easeOutCubic,
              alignment: Alignment.centerLeft,
              widthFactor: value.clamp(0.0, 1.0),
              child: Container(
                decoration: BoxDecoration(
                  color: fillColor,
                  borderRadius: BorderRadius.circular(height / 2),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
