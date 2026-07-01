import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/constants/app_colors.dart';
import '../../core/utils/formatters.dart';
import '../../data/services/battery_controller.dart';
import '../../widgets/battery_ring.dart';
import '../../widgets/metric_card.dart';

class DashboardScreen extends ConsumerWidget {
  const DashboardScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final controller = ref.watch(batteryControllerProvider);
    final info = controller.current;
    final power = info.powerW;
    return Scaffold(
      appBar: AppBar(
        title: const Text('VoltVault'),
        actions: [
          IconButton(
            onPressed: controller.sample,
            icon: const Icon(Icons.refresh),
          ),
        ],
      ),
      body: RefreshIndicator(
        onRefresh: controller.sample,
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            Center(
              child: BatteryRing(
                percent: info.percent,
                isCharging: info.isCharging,
              ),
            ),
            const SizedBox(height: 18),
            Text(
              'Actual power accepted by phone',
              textAlign: TextAlign.center,
              style: Theme.of(
                context,
              ).textTheme.labelLarge?.copyWith(color: AppColors.mutedText),
            ),
            Text(
              fixed(power, 2, ' W'),
              textAlign: TextAlign.center,
              style: Theme.of(context).textTheme.headlineMedium?.copyWith(
                color: AppColors.cyan,
                fontWeight: FontWeight.w900,
              ),
            ),
            const SizedBox(height: 16),
            GridView.count(
              crossAxisCount: 2,
              childAspectRatio: 1.35,
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              children: [
                MetricCard(
                  label: 'Current',
                  value: fixed(info.currentNowMa, 0, ' mA'),
                  icon: Icons.electric_meter,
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
                  label: 'Health',
                  value: info.health,
                  icon: Icons.favorite,
                  color: AppColors.green,
                ),
                MetricCard(
                  label: 'Technology',
                  value: info.technology,
                  icon: Icons.memory,
                ),
                MetricCard(
                  label: 'Plug type',
                  value: info.plugType,
                  icon: Icons.power,
                ),
                MetricCard(
                  label: info.isCharging
                      ? 'ETA until full'
                      : 'Estimated remaining',
                  value: etaToFull(
                    info.percent,
                    power,
                    info.capacityMah,
                    info.voltageV,
                  ),
                  icon: Icons.schedule,
                ),
                MetricCard(
                  label: 'Capacity',
                  value: fixed(info.capacityMah, 0, ' mAh'),
                  icon: Icons.battery_full,
                ),
                MetricCard(
                  label: 'Charge cycles',
                  value:
                      'Estimated ${integer((controller.history.fold<int>(0, (a, s) => a + (s.gainedPercent ?? 0)) / 100).floor())}',
                  icon: Icons.loop,
                ),
                MetricCard(
                  label: 'Device',
                  value: info.deviceModel,
                  icon: Icons.phone_android,
                ),
              ],
            ),
            const SizedBox(height: 12),
            Text(
              'Android ${info.androidVersion}',
              textAlign: TextAlign.center,
              style: const TextStyle(color: AppColors.mutedText),
            ),
          ],
        ),
      ),
    );
  }
}
