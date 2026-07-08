import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/utils/formatters.dart';
import '../../providers/dashboard_providers.dart';

/// Spending over the last six months. The current month is highlighted
/// in the accent color; past months are muted.
class SpendingBarChart extends StatelessWidget {
  const SpendingBarChart({super.key, required this.data});

  final List<MonthSpend> data;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final maxSpend = data.fold(0, (m, e) => e.spentMinor > m ? e.spentMinor : m);

    return SizedBox(
      height: 180,
      child: BarChart(
        BarChartData(
          maxY: maxSpend == 0 ? 100 : maxSpend * 1.2 / 100,
          alignment: BarChartAlignment.spaceAround,
          gridData: FlGridData(
            drawVerticalLine: false,
            horizontalInterval: maxSpend == 0 ? null : maxSpend / 300,
            getDrawingHorizontalLine: (value) => const FlLine(
              color: AppColors.border,
              strokeWidth: 1,
              dashArray: [4, 4],
            ),
          ),
          borderData: FlBorderData(show: false),
          barTouchData: BarTouchData(
            touchTooltipData: BarTouchTooltipData(
              getTooltipColor: (_) => AppColors.surfaceRaised,
              tooltipRoundedRadius: 10,
              getTooltipItem: (group, groupIndex, rod, rodIndex) =>
                  BarTooltipItem(
                Formatters.money((rod.toY * 100).round()),
                textTheme.labelMedium!
                    .copyWith(color: AppColors.textPrimary),
              ),
            ),
          ),
          titlesData: FlTitlesData(
            topTitles: const AxisTitles(),
            rightTitles: const AxisTitles(),
            leftTitles: const AxisTitles(),
            bottomTitles: AxisTitles(
              sideTitles: SideTitles(
                showTitles: true,
                reservedSize: 28,
                getTitlesWidget: (value, meta) {
                  final index = value.toInt();
                  if (index < 0 || index >= data.length) {
                    return const SizedBox.shrink();
                  }
                  return Padding(
                    padding: const EdgeInsets.only(top: AppSpacing.sm),
                    child: Text(
                      Formatters.monthShort(data[index].month),
                      style: textTheme.labelSmall!
                          .copyWith(color: AppColors.textTertiary),
                    ),
                  );
                },
              ),
            ),
          ),
          barGroups: [
            for (var i = 0; i < data.length; i++)
              BarChartGroupData(
                x: i,
                barRods: [
                  BarChartRodData(
                    toY: data[i].spentMinor / 100,
                    width: 20,
                    borderRadius: BorderRadius.circular(6),
                    color: i == data.length - 1
                        ? AppColors.accent
                        : AppColors.surfaceRaised,
                  ),
                ],
              ),
          ],
        ),
      ),
    );
  }
}
