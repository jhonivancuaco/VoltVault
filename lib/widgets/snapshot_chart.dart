import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';

import '../core/constants/app_colors.dart';
import '../data/models/battery_snapshot.dart';

class SnapshotChart extends StatelessWidget {
  const SnapshotChart({
    super.key,
    required this.title,
    required this.snapshots,
    required this.valueFor,
    required this.color,
    this.unit = '',
  });

  final String title;
  final List<BatterySnapshot> snapshots;
  final double? Function(BatterySnapshot snapshot) valueFor;
  final Color color;
  final String unit;

  @override
  Widget build(BuildContext context) {
    final spots = <FlSpot>[];
    for (var i = 0; i < snapshots.length; i++) {
      final value = valueFor(snapshots[i]);
      if (value != null && value.isFinite) {
        spots.add(FlSpot(i.toDouble(), value));
      }
    }
    final minY = spots.map((e) => e.y).reduceOrNull((a, b) => a < b ? a : b);
    final maxY = spots.map((e) => e.y).reduceOrNull((a, b) => a > b ? a : b);
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(14),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Expanded(
                  child: Text(
                    title,
                    style: Theme.of(context).textTheme.titleMedium?.copyWith(
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                ),
                if (unit.isNotEmpty)
                  Text(
                    unit,
                    style: const TextStyle(
                      color: AppColors.mutedText,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
              ],
            ),
            const SizedBox(height: 12),
            SizedBox(
              height: 210,
              child: spots.length < 2
                  ? const Center(
                      child: Text(
                        'Not enough samples yet',
                        style: TextStyle(color: AppColors.mutedText),
                      ),
                    )
                  : LineChart(
                      LineChartData(
                        minY: minY == maxY ? (minY ?? 0) - 1 : null,
                        maxY: minY == maxY ? (maxY ?? 0) + 1 : null,
                        borderData: FlBorderData(
                          show: true,
                          border: const Border(
                            left: BorderSide(color: AppColors.border),
                            bottom: BorderSide(color: AppColors.border),
                          ),
                        ),
                        gridData: FlGridData(
                          getDrawingHorizontalLine: (_) => const FlLine(
                            color: AppColors.border,
                            strokeWidth: 1,
                          ),
                          drawVerticalLine: false,
                        ),
                        titlesData: FlTitlesData(
                          topTitles: const AxisTitles(
                            sideTitles: SideTitles(showTitles: false),
                          ),
                          rightTitles: const AxisTitles(
                            sideTitles: SideTitles(showTitles: false),
                          ),
                          leftTitles: AxisTitles(
                            sideTitles: SideTitles(
                              showTitles: true,
                              reservedSize: 44,
                              getTitlesWidget: (value, meta) => _AxisLabel(
                                _formatAxisValue(value),
                                alignRight: true,
                              ),
                            ),
                          ),
                          bottomTitles: AxisTitles(
                            sideTitles: SideTitles(
                              showTitles: true,
                              reservedSize: 28,
                              interval: (spots.length / 2).clamp(1, 999),
                              getTitlesWidget: (value, meta) {
                                if (value.round() == 0) {
                                  return const _AxisLabel('Start');
                                }
                                if (value.round() == spots.length - 1) {
                                  return const _AxisLabel('Now');
                                }
                                if ((value - ((spots.length - 1) / 2)).abs() <
                                    1) {
                                  return const _AxisLabel('Mid');
                                }
                                return const SizedBox.shrink();
                              },
                            ),
                          ),
                        ),
                        lineBarsData: [
                          LineChartBarData(
                            spots: spots,
                            isCurved: true,
                            color: color,
                            barWidth: 3,
                            dotData: const FlDotData(show: false),
                            belowBarData: BarAreaData(
                              show: true,
                              color: color.withValues(alpha: .12),
                            ),
                          ),
                        ],
                      ),
                    ),
            ),
          ],
        ),
      ),
    );
  }

  String _formatAxisValue(double value) {
    final abs = value.abs();
    if (abs >= 1000) return value.toStringAsFixed(0);
    if (abs >= 100) return value.toStringAsFixed(0);
    if (abs >= 10) return value.toStringAsFixed(1);
    return value.toStringAsFixed(2);
  }
}

class _AxisLabel extends StatelessWidget {
  const _AxisLabel(this.text, {this.alignRight = false});

  final String text;
  final bool alignRight;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.only(right: alignRight ? 8 : 0, top: 4),
      child: Text(
        text,
        textAlign: alignRight ? TextAlign.right : TextAlign.center,
        style: const TextStyle(color: AppColors.mutedText, fontSize: 10),
      ),
    );
  }
}

extension _IterableReduceOrNull<T> on Iterable<T> {
  T? reduceOrNull(T Function(T a, T b) combine) {
    final iterator = this.iterator;
    if (!iterator.moveNext()) return null;
    var value = iterator.current;
    while (iterator.moveNext()) {
      value = combine(value, iterator.current);
    }
    return value;
  }
}
