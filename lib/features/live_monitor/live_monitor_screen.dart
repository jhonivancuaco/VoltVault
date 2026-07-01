import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/constants/app_colors.dart';
import '../../core/utils/formatters.dart';
import '../../data/models/battery_snapshot.dart';
import '../../data/services/battery_controller.dart';
import '../../widgets/metric_card.dart';
import '../../widgets/snapshot_chart.dart';

class LiveMonitorScreen extends ConsumerWidget {
  const LiveMonitorScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final controller = ref.watch(batteryControllerProvider);
    final info = controller.current;
    final power = info.powerW ?? 0;
    return Scaffold(
      appBar: AppBar(title: const Text('Live Monitor')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          GridView.count(
            crossAxisCount: 2,
            childAspectRatio: 1.35,
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            children: [
              MetricCard(
                label: 'Battery',
                value: info.percent == null ? '--' : '${info.percent}%',
                icon: Icons.battery_5_bar,
              ),
              MetricCard(
                label: 'Power',
                value: fixed(power, 2, ' W'),
                icon: Icons.bolt,
                color: AppColors.cyan,
              ),
              MetricCard(
                label: 'Current',
                value: fixed(info.currentNowMa, 0, ' mA'),
                icon: Icons.electrical_services,
              ),
              MetricCard(
                label: 'Voltage',
                value: fixed(info.voltageV, 2, ' V'),
                icon: Icons.flash_on,
              ),
              MetricCard(
                label: 'Temperature',
                value: fixed(info.temperatureC, 1, ' C'),
                icon: Icons.device_thermostat,
                color: AppColors.orange,
              ),
              MetricCard(
                label: 'Speed',
                value: speedCategory(power),
                icon: Icons.speed,
                color: AppColors.green,
              ),
              MetricCard(
                label: 'Stable charging',
                value: controller.recent.length >= 3 ? 'Estimated' : '--',
                icon: Icons.timeline,
              ),
              MetricCard(
                label: 'ETA to full',
                value: etaToFull(
                  info.percent,
                  power,
                  info.capacityMah,
                  info.voltageV,
                ),
                icon: Icons.schedule,
              ),
            ],
          ),
          const SizedBox(height: 12),
          SnapshotChart(
            title: 'Battery level over time',
            snapshots: controller.recent,
            valueFor: (BatterySnapshot s) => s.batteryLevel?.toDouble(),
            color: AppColors.green,
            unit: '%',
          ),
          SnapshotChart(
            title: 'Current over time',
            snapshots: controller.recent,
            valueFor: (s) => s.currentMa,
            color: AppColors.cyan,
            unit: 'mA',
          ),
          SnapshotChart(
            title: 'Voltage over time',
            snapshots: controller.recent,
            valueFor: (s) => s.voltageV,
            color: AppColors.orange,
            unit: 'V',
          ),
          SnapshotChart(
            title: 'Power over time',
            snapshots: controller.recent,
            valueFor: (s) => s.powerW,
            color: AppColors.green,
            unit: 'W',
          ),
          SnapshotChart(
            title: 'Temperature over time',
            snapshots: controller.recent,
            valueFor: (s) => s.temperatureC,
            color: AppColors.red,
            unit: 'C',
          ),
        ],
      ),
    );
  }
}
