import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/utils/formatters.dart';
import '../../providers/dashboard_providers.dart';

/// Donut of this month's spending by category, with a legend that shows
/// amount + share per category.
class CategoryDonut extends StatelessWidget {
  const CategoryDonut({super.key, required this.data});

  final List<CategorySpend> data;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final total = data.fold(0, (sum, e) => sum + e.spentMinor);

    return Row(
      children: [
        SizedBox(
          width: 130,
          height: 130,
          child: Stack(
            alignment: Alignment.center,
            children: [
              PieChart(
                PieChartData(
                  sectionsSpace: 3,
                  centerSpaceRadius: 42,
                  startDegreeOffset: -90,
                  sections: [
                    for (final item in data)
                      PieChartSectionData(
                        value: item.spentMinor.toDouble(),
                        color: item.category.color,
                        radius: 18,
                        showTitle: false,
                      ),
                  ],
                ),
              ),
              Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    'Spent',
                    style: textTheme.labelSmall!
                        .copyWith(color: AppColors.textTertiary),
                  ),
                  Text(
                    Formatters.moneyCompact(total),
                    style: textTheme.titleMedium,
                  ),
                ],
              ),
            ],
          ),
        ),
        const SizedBox(width: AppSpacing.xl),
        Expanded(
          child: Column(
            children: [
              // Show the top few; the budget tab has the full picture.
              for (final item in data.take(5)) _LegendRow(item: item),
            ],
          ),
        ),
      ],
    );
  }
}

class _LegendRow extends StatelessWidget {
  const _LegendRow({required this.item});

  final CategorySpend item;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;

    return Padding(
      padding: const EdgeInsets.symmetric(vertical: AppSpacing.xs),
      child: Row(
        children: [
          Container(
            width: 10,
            height: 10,
            decoration: BoxDecoration(
              color: item.category.color,
              borderRadius: BorderRadius.circular(3),
            ),
          ),
          const SizedBox(width: AppSpacing.sm),
          Expanded(
            child: Text(
              item.category.label,
              style: textTheme.labelMedium,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
          ),
          Text(
            '${(item.share * 100).round()}%',
            style: textTheme.labelMedium!
                .copyWith(color: AppColors.textSecondary),
          ),
        ],
      ),
    );
  }
}
