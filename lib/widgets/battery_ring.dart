import 'package:flutter/material.dart';

import '../core/constants/app_colors.dart';

class BatteryRing extends StatelessWidget {
  const BatteryRing({
    super.key,
    required this.percent,
    required this.isCharging,
  });

  final int? percent;
  final bool isCharging;

  @override
  Widget build(BuildContext context) {
    final p = (percent ?? 0).clamp(0, 100) / 100;
    return SizedBox(
      width: 210,
      height: 210,
      child: Stack(
        alignment: Alignment.center,
        children: [
          SizedBox.expand(
            child: CircularProgressIndicator(
              value: p,
              strokeWidth: 13,
              backgroundColor: AppColors.border,
              color: isCharging ? AppColors.green : AppColors.cyan,
              strokeCap: StrokeCap.round,
            ),
          ),
          Container(
            width: 150,
            height: 150,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              boxShadow: [
                BoxShadow(
                  color: AppColors.cyan.withValues(alpha: .22),
                  blurRadius: 40,
                ),
              ],
              border: Border.all(color: AppColors.border),
            ),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(
                  isCharging ? Icons.bolt : Icons.battery_5_bar,
                  color: isCharging ? AppColors.green : AppColors.cyan,
                  size: 30,
                ),
                const SizedBox(height: 8),
                Text(
                  percent == null ? '--' : '$percent%',
                  style: Theme.of(context).textTheme.displaySmall?.copyWith(
                    fontWeight: FontWeight.w900,
                  ),
                ),
                Text(
                  isCharging ? 'Charging' : 'Discharging',
                  style: const TextStyle(color: AppColors.mutedText),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
