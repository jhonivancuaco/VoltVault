import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/constants/app_colors.dart';
import '../../core/utils/formatters.dart';
import '../../data/services/battery_controller.dart';
import '../../widgets/metric_card.dart';
import '../../widgets/snapshot_chart.dart';

class AnalyticsScreen extends ConsumerWidget {
  const AnalyticsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final controller = ref.watch(batteryControllerProvider);
    final sessions = controller.history;
    final totalCharged = sessions.fold<int>(
      0,
      (a, s) => a + (s.gainedPercent ?? 0),
    );
    final totalSeconds = sessions.fold<int>(
      0,
      (a, s) => a + (s.pluggedDurationSeconds ?? 0),
    );
    final peakPower = sessions
        .map((s) => s.peakPowerW ?? 0)
        .fold<double>(0, (a, b) => a > b ? a : b);
    final peakTemp = sessions
        .map((s) => s.peakTempC ?? 0)
        .fold<double>(0, (a, b) => a > b ? a : b);
    final avgBefore = sessions.isEmpty
        ? null
        : sessions.map((s) => s.startLevel ?? 0).reduce((a, b) => a + b) /
              sessions.length;
    final avgAfter = sessions.isEmpty
        ? null
        : sessions
                  .map((s) => s.endLevel ?? s.startLevel ?? 0)
                  .reduce((a, b) => a + b) /
              sessions.length;
    return Scaffold(
      appBar: AppBar(title: const Text('Daily Analytics')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          CalendarDatePicker(
            initialDate: DateTime.now(),
            firstDate: DateTime(2020),
            lastDate: DateTime.now().add(const Duration(days: 1)),
            onDateChanged: (_) {},
          ),
          GridView.count(
            crossAxisCount: 2,
            childAspectRatio: 1.35,
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            children: [
              MetricCard(
                label: 'Total charged',
                value: '$totalCharged%',
                icon: Icons.battery_charging_full,
              ),
              MetricCard(
                label: 'Sessions',
                value: '${sessions.length}',
                icon: Icons.history,
              ),
              MetricCard(
                label: 'Highest power',
                value: fixed(peakPower, 1, ' W'),
                icon: Icons.bolt,
              ),
              MetricCard(
                label: 'Highest temp',
                value: fixed(peakTemp, 1, ' C'),
                icon: Icons.device_thermostat,
                color: AppColors.orange,
              ),
              MetricCard(
                label: 'Total charging time',
                value: durationLabel(totalSeconds),
                icon: Icons.schedule,
              ),
              MetricCard(
                label: 'Average before',
                value: fixed(avgBefore, 0, '%'),
                icon: Icons.battery_2_bar,
              ),
            ],
          ),
          SnapshotChart(
            title: 'Battery graph',
            snapshots: controller.recent,
            valueFor: (s) => s.batteryLevel?.toDouble(),
            color: AppColors.green,
            unit: '%',
          ),
          Card(
            child: Padding(
              padding: const EdgeInsets.all(14),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Smart Insights',
                    style: Theme.of(context).textTheme.titleMedium?.copyWith(
                      fontWeight: FontWeight.w900,
                    ),
                  ),
                  const SizedBox(height: 8),
                  _insight(
                    'Your average battery before charging is ${fixed(avgBefore, 0, '%')}.',
                  ),
                  _insight(
                    'Your average battery after charging is ${fixed(avgAfter, 0, '%')}.',
                  ),
                  _insight(
                    'Your peak accepted charging power is ${fixed(peakPower, 1, 'W')}.',
                  ),
                  _insight(
                    'VoltVault labels charger capability from accepted phone power, not exact wall adapter wattage.',
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _insight(String text) => Padding(
    padding: const EdgeInsets.symmetric(vertical: 4),
    child: Text(text, style: const TextStyle(color: AppColors.mutedText)),
  );
}
