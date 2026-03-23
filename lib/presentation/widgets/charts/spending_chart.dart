import 'package:flutter/material.dart';
import 'package:fl_chart/fl_chart.dart';
import '../../../core/utils/currency_utils.dart';

class SpendingChart extends StatelessWidget {
  final Map<String, double> spendingByCategory;
  final String currency;

  const SpendingChart({
    super.key,
    required this.spendingByCategory,
    this.currency = 'USD',
  });

  @override
  Widget build(BuildContext context) {
    if (spendingByCategory.isEmpty) {
      return const SizedBox.shrink();
    }

    final total = spendingByCategory.values.fold(0.0, (a, b) => a + b);
    final colors = [
      Colors.blue,
      Colors.green,
      Colors.orange,
      Colors.purple,
      Colors.red,
      Colors.teal,
      Colors.pink,
      Colors.amber,
    ];

    return SizedBox(
      height: 200,
      child: Row(
        children: [
          Expanded(
            flex: 2,
            child: PieChart(
              PieChartData(
                sections: _buildSections(colors),
                sectionsSpace: 2,
                centerSpaceRadius: 40,
              ),
            ),
          ),
          Expanded(
            flex: 3,
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: _buildLegend(colors, total),
            ),
          ),
        ],
      ),
    );
  }

  List<PieChartSectionData> _buildSections(List<Color> colors) {
    final total = spendingByCategory.values.fold(0.0, (a, b) => a + b);
    final entries = spendingByCategory.entries.toList();
    final sections = <PieChartSectionData>[];

    for (int i = 0; i < entries.length && i < colors.length; i++) {
      final entry = entries[i];
      final percentage = (entry.value / total) * 100;
      sections.add(
        PieChartSectionData(
          value: entry.value,
          title: '${percentage.toStringAsFixed(1)}%',
          color: colors[i],
          radius: 60,
          titleStyle: const TextStyle(
            fontSize: 12,
            fontWeight: FontWeight.bold,
            color: Colors.white,
          ),
        ),
      );
    }

    return sections;
  }

  List<Widget> _buildLegend(List<Color> colors, double total) {
    final entries = spendingByCategory.entries.toList();
    final widgets = <Widget>[];

    for (int i = 0; i < entries.length && i < colors.length; i++) {
      final entry = entries[i];
      final percentage = (entry.value / total) * 100;
      widgets.add(
        Padding(
          padding: const EdgeInsets.symmetric(vertical: 4),
          child: Row(
            children: [
              Container(
                width: 16,
                height: 16,
                decoration: BoxDecoration(
                  color: colors[i],
                  shape: BoxShape.circle,
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  entry.key,
                  style: const TextStyle(fontSize: 12),
                  overflow: TextOverflow.ellipsis,
                ),
              ),
              Text(
                CurrencyUtils.formatCurrency(entry.value, currency),
                style: const TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ],
          ),
        ),
      );
    }

    return widgets;
  }
}
