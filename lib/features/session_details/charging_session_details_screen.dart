import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/constants/app_colors.dart';
import '../../core/utils/formatters.dart';
import '../../data/models/charging_session.dart';
import '../../data/services/battery_controller.dart';
import '../../widgets/metric_card.dart';
import '../../widgets/snapshot_chart.dart';

class ChargingSessionDetailsScreen extends ConsumerWidget {
  const ChargingSessionDetailsScreen({super.key, required this.session});

  final ChargingSession session;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final repo = ref.read(batteryControllerProvider).repository;
    return Scaffold(
      appBar: AppBar(title: const Text('Session Details')),
      body: FutureBuilder(
        future: repo.snapshotsForSession(session.id ?? -1),
        builder: (context, snapshot) {
          final samples = snapshot.data ?? const [];
          return ListView(
            padding: const EdgeInsets.all(16),
            children: [
              Text(
                dateTimeLabel(session.startTime),
                style: Theme.of(
                  context,
                ).textTheme.titleLarge?.copyWith(fontWeight: FontWeight.w900),
              ),
              Text(
                '${timeLabel(session.startTime)} - ${timeLabel(session.endTime)}  ${session.startLevel ?? '--'}% -> ${session.endLevel ?? '--'}%',
                style: const TextStyle(color: AppColors.mutedText),
              ),
              const SizedBox(height: 12),
              _grid([
                MetricCard(
                  label: 'Charging type',
                  value: session.plugType,
                  icon: Icons.power,
                ),
                MetricCard(
                  label: 'Speed category',
                  value: session.speedCategory,
                  icon: Icons.speed,
                ),
                MetricCard(
                  label: 'Peak power',
                  value: fixed(session.peakPowerW, 1, ' W'),
                  icon: Icons.bolt,
                ),
                MetricCard(
                  label: 'Peak temp',
                  value: fixed(session.peakTempC, 1, ' C'),
                  icon: Icons.device_thermostat,
                  color: AppColors.orange,
                ),
                MetricCard(
                  label: 'End reason',
                  value:
                      session.endReason ?? (session.isOpen ? 'Active' : '--'),
                  icon: Icons.flag,
                ),
                MetricCard(
                  label: 'Plugged after full',
                  value: durationLabel(session.pluggedAfterFullSeconds),
                  icon: Icons.battery_alert,
                ),
              ]),
              _section('Overview', [
                'Plugged duration: ${durationLabel(session.pluggedDurationSeconds)}',
                'Active charging duration: ${durationLabel(session.activeChargingDurationSeconds)}',
                'Battery gained: ${session.gainedPercent ?? 0}%',
                'Estimated gained: ${fixed(session.gainedMah, 0, ' mAh')}',
              ]),
              _section('Electric current', [
                'Start: ${fixed(session.startCurrentMa, 0, ' mA')}',
                'End: ${fixed(session.endCurrentMa, 0, ' mA')}',
                'Lowest: ${fixed(session.minCurrentMa, 0, ' mA')}',
                'Highest: ${fixed(session.maxCurrentMa, 0, ' mA')}',
                'Average: ${fixed(session.avgCurrentMa, 0, ' mA')}',
              ]),
              _section('Voltage', [
                'Start: ${fixed(session.startVoltageV, 2, ' V')}',
                'End: ${fixed(session.endVoltageV, 2, ' V')}',
                'Lowest: ${fixed(session.minVoltageV, 2, ' V')}',
                'Highest: ${fixed(session.maxVoltageV, 2, ' V')}',
                'Average: ${fixed(session.avgVoltageV, 2, ' V')}',
              ]),
              _section('Power', [
                'Start: ${fixed(session.startPowerW, 1, ' W')}',
                'End: ${fixed(session.endPowerW, 1, ' W')}',
                'Average accepted: ${fixed(session.avgPowerW, 1, ' W')}',
                'Peak accepted: ${fixed(session.peakPowerW, 1, ' W')}',
              ]),
              _section('Temperature', [
                'Start: ${fixed(session.startTempC, 1, ' C')}',
                'End: ${fixed(session.endTempC, 1, ' C')}',
                'Average: ${fixed(session.avgTempC, 1, ' C')}',
                'Peak: ${fixed(session.peakTempC, 1, ' C')}',
              ]),
              SnapshotChart(
                title: 'Battery %',
                snapshots: samples,
                valueFor: (s) => s.batteryLevel?.toDouble(),
                color: AppColors.green,
                unit: '%',
              ),
              SnapshotChart(
                title: 'Current',
                snapshots: samples,
                valueFor: (s) => s.currentMa,
                color: AppColors.cyan,
                unit: 'mA',
              ),
              SnapshotChart(
                title: 'Voltage',
                snapshots: samples,
                valueFor: (s) => s.voltageV,
                color: AppColors.orange,
                unit: 'V',
              ),
              SnapshotChart(
                title: 'Power',
                snapshots: samples,
                valueFor: (s) => s.powerW,
                color: AppColors.green,
                unit: 'W',
              ),
              SnapshotChart(
                title: 'Temperature',
                snapshots: samples,
                valueFor: (s) => s.temperatureC,
                color: AppColors.red,
                unit: 'C',
              ),
            ],
          );
        },
      ),
    );
  }

  Widget _grid(List<Widget> children) => GridView.count(
    crossAxisCount: 2,
    childAspectRatio: 1.35,
    shrinkWrap: true,
    physics: const NeverScrollableScrollPhysics(),
    children: children,
  );

  Widget _section(String title, List<String> lines) => Card(
    child: Padding(
      padding: const EdgeInsets.all(14),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            title,
            style: const TextStyle(fontWeight: FontWeight.w900, fontSize: 16),
          ),
          const SizedBox(height: 8),
          for (final line in lines)
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 3),
              child: Text(
                line,
                style: const TextStyle(color: AppColors.mutedText),
              ),
            ),
        ],
      ),
    ),
  );
}
