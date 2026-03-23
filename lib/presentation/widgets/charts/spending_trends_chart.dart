import 'package:flutter/material.dart';
import 'package:fl_chart/fl_chart.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/theme/theme_extensions.dart';
import '../../../core/utils/currency_utils.dart';
import '../../../domain/entities/subscription.dart';

class SpendingTrendsChart extends StatelessWidget {
  final List<Subscription> subscriptions;

  const SpendingTrendsChart({super.key, required this.subscriptions});

  @override
  Widget build(BuildContext context) {
    final monthlyData = _calculateMonthlySpending();
    if (monthlyData.isEmpty) return const SizedBox.shrink();

    final maxY = monthlyData.map((e) => e.value).reduce((a, b) => a > b ? a : b);
    final minY = monthlyData.map((e) => e.value).reduce((a, b) => a < b ? a : b);
    final padding = (maxY - minY) * 0.2;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'SPENDING TREND',
          style: TextStyle(
            fontSize: 10,
            fontWeight: FontWeight.w700,
            letterSpacing: 1.2,
            color: context.colors.onSurfaceVariant,
          ),
        ),
        const SizedBox(height: 16),
        Container(
          height: 200,
          padding: const EdgeInsets.fromLTRB(0, 16, 16, 0),
          decoration: BoxDecoration(
            color: context.colors.surfaceContainerLowest,
            borderRadius: BorderRadius.circular(20),
            boxShadow: AppShadows.cardShadow,
          ),
          child: LineChart(
            LineChartData(
              gridData: FlGridData(
                show: true,
                drawVerticalLine: false,
                horizontalInterval: _calcInterval(maxY),
                getDrawingHorizontalLine: (value) => FlLine(
                  color: context.colors.surfaceContainerHigh,
                  strokeWidth: 1,
                ),
              ),
              titlesData: FlTitlesData(
                leftTitles: AxisTitles(
                  sideTitles: SideTitles(
                    showTitles: true,
                    reservedSize: 50,
                    getTitlesWidget: (value, meta) {
                      if (value == meta.min || value == meta.max) {
                        return const SizedBox.shrink();
                      }
                      return Padding(
                        padding: const EdgeInsets.only(right: 8),
                        child: Text(
                          '\$${value.toInt()}',
                          style: TextStyle(
                            fontSize: 10,
                            color: context.colors.onSurfaceVariant,
                          ),
                        ),
                      );
                    },
                  ),
                ),
                bottomTitles: AxisTitles(
                  sideTitles: SideTitles(
                    showTitles: true,
                    reservedSize: 30,
                    getTitlesWidget: (value, meta) {
                      final idx = value.toInt();
                      if (idx < 0 || idx >= monthlyData.length) {
                        return const SizedBox.shrink();
                      }
                      return Padding(
                        padding: const EdgeInsets.only(top: 8),
                        child: Text(
                          monthlyData[idx].label,
                          style: TextStyle(
                            fontSize: 10,
                            color: context.colors.onSurfaceVariant,
                          ),
                        ),
                      );
                    },
                  ),
                ),
                topTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
                rightTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
              ),
              borderData: FlBorderData(show: false),
              minX: 0,
              maxX: (monthlyData.length - 1).toDouble(),
              minY: (minY - padding).clamp(0, double.infinity),
              maxY: maxY + padding,
              lineBarsData: [
                LineChartBarData(
                  spots: monthlyData.asMap().entries.map((e) {
                    return FlSpot(e.key.toDouble(), e.value.value);
                  }).toList(),
                  isCurved: true,
                  curveSmoothness: 0.3,
                  color: context.colors.primary,
                  barWidth: 3,
                  isStrokeCapRound: true,
                  dotData: FlDotData(
                    show: true,
                    getDotPainter: (spot, percent, bar, index) {
                      return FlDotCirclePainter(
                        radius: index == monthlyData.length - 1 ? 5 : 3,
                        color: context.colors.primary,
                        strokeWidth: 2,
                        strokeColor: context.colors.surfaceContainerLowest,
                      );
                    },
                  ),
                  belowBarData: BarAreaData(
                    show: true,
                    gradient: LinearGradient(
                      begin: Alignment.topCenter,
                      end: Alignment.bottomCenter,
                      colors: [
                        context.colors.primary.withValues(alpha: 0.2),
                        context.colors.primary.withValues(alpha: 0.0),
                      ],
                    ),
                  ),
                ),
              ],
              lineTouchData: LineTouchData(
                touchTooltipData: LineTouchTooltipData(
                  getTooltipItems: (spots) {
                    return spots.map((spot) {
                      return LineTooltipItem(
                        CurrencyUtils.formatCurrency(spot.y, 'USD'),
                        const TextStyle(
                          color: Colors.white,
                          fontWeight: FontWeight.w600,
                          fontSize: 13,
                        ),
                      );
                    }).toList();
                  },
                ),
              ),
            ),
          ),
        ),
      ],
    );
  }

  double _calcInterval(double maxY) {
    if (maxY <= 50) return 10;
    if (maxY <= 200) return 50;
    if (maxY <= 500) return 100;
    return 200;
  }

  List<_MonthData> _calculateMonthlySpending() {
    final now = DateTime.now();
    final active = subscriptions.where((s) => s.isActive).toList();
    final months = <_MonthData>[];
    final monthNames = ['Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun', 'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec'];

    // Show last 6 months
    for (int i = 5; i >= 0; i--) {
      final month = DateTime(now.year, now.month - i, 1);
      double total = 0;

      for (final sub in active) {
        // Only count if subscription started before this month
        if (sub.startDate.isBefore(DateTime(month.year, month.month + 1, 1))) {
          total += sub.personalMonthlyCost;
        }
      }

      months.add(_MonthData(
        label: monthNames[month.month - 1],
        value: total,
      ));
    }

    return months;
  }
}

class _MonthData {
  final String label;
  final double value;

  _MonthData({required this.label, required this.value});
}
