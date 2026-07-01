import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/constants/app_colors.dart';
import '../../core/utils/formatters.dart';
import '../../data/services/battery_controller.dart';
import '../../widgets/metric_card.dart';

class BatteryHealthScreen extends ConsumerWidget {
  const BatteryHealthScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final controller = ref.watch(batteryControllerProvider);
    final info = controller.current;
    final sessions = controller.history;
    final avgTemp =
        sessions
            .map((s) => s.avgTempC)
            .whereType<double>()
            .fold<double>(0, (a, b) => a + b) /
        (sessions.isEmpty ? 1 : sessions.length);
    final peakTemp = sessions
        .map((s) => s.peakTempC ?? 0)
        .fold<double>(0, (a, b) => a > b ? a : b);
    final fast = sessions.where((s) => (s.peakPowerW ?? 0) >= 18).length;
    final totalGain = sessions.fold<int>(
      0,
      (a, s) => a + (s.gainedPercent ?? 0),
    );
    final cycles = totalGain / 100;
    final score = (100 - cycles * .15 - (peakTemp > 40 ? 5 : 0)).clamp(50, 100);
    final label = score >= 95
        ? 'Excellent'
        : score >= 80
        ? 'Good'
        : score >= 60
        ? 'Fair'
        : 'Poor';
    return Scaffold(
      appBar: AppBar(title: const Text('Battery Health')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Card(
            child: Padding(
              padding: const EdgeInsets.all(18),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'Estimated health score',
                    style: TextStyle(color: AppColors.mutedText),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    '${score.round()}% $label',
                    style: Theme.of(context).textTheme.headlineMedium?.copyWith(
                      fontWeight: FontWeight.w900,
                      color: AppColors.cyan,
                    ),
                  ),
                  const SizedBox(height: 8),
                  const Text(
                    'Exact battery health is not exposed by many Android devices. Unsupported values are shown as estimates or Not supported.',
                    style: TextStyle(color: AppColors.mutedText),
                  ),
                ],
              ),
            ),
          ),
          GridView.count(
            crossAxisCount: 2,
            childAspectRatio: 1.35,
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            children: [
              MetricCard(
                label: 'Health status',
                value: info.health,
                icon: Icons.favorite,
                color: AppColors.green,
              ),
              MetricCard(
                label: 'Estimated capacity',
                value: fixed(info.capacityMah, 0, ' mAh'),
                icon: Icons.battery_full,
              ),
              const MetricCard(
                label: 'Design capacity',
                value: 'Not supported',
                icon: Icons.info_outline,
              ),
              MetricCard(
                label: 'Charge cycles',
                value: 'Estimated ${cycles.toStringAsFixed(1)}',
                icon: Icons.loop,
              ),
              MetricCard(
                label: 'Fast charging usage',
                value: sessions.isEmpty
                    ? '--'
                    : '${(fast / sessions.length * 100).round()}%',
                icon: Icons.speed,
              ),
              MetricCard(
                label: 'Average temp',
                value: fixed(avgTemp, 1, ' C'),
                icon: Icons.device_thermostat,
              ),
              MetricCard(
                label: 'Highest temp',
                value: fixed(peakTemp, 1, ' C'),
                icon: Icons.local_fire_department,
                color: AppColors.orange,
              ),
              MetricCard(
                label: 'Technology',
                value: info.technology,
                icon: Icons.memory,
              ),
            ],
          ),
        ],
      ),
    );
  }
}
