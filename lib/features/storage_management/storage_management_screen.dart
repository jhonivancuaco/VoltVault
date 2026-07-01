import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/constants/app_colors.dart';
import '../../core/utils/formatters.dart';
import '../../data/services/battery_controller.dart';

class StorageManagementScreen extends ConsumerWidget {
  const StorageManagementScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final repo = ref.read(batteryControllerProvider).repository;
    return Scaffold(
      appBar: AppBar(title: const Text('Storage Management')),
      body: FutureBuilder<Map<String, Object?>>(
        future: repo.storageSummary(),
        builder: (context, snapshot) {
          final data = snapshot.data ?? {};
          return ListView(
            padding: const EdgeInsets.all(16),
            children: [
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(14),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      _row(
                        'Database size',
                        '${((data['databaseSize'] as int? ?? 0) / 1024).toStringAsFixed(1)} KB',
                      ),
                      _row('Charging sessions', '${data['sessionCount'] ?? 0}'),
                      _row('Snapshots', '${data['snapshotCount'] ?? 0}'),
                      _row('Daily statistics', '${data['dailyCount'] ?? 0}'),
                      _row(
                        'Oldest record',
                        dateTimeLabel(data['oldest'] as String?),
                      ),
                      _row(
                        'Newest record',
                        dateTimeLabel(data['newest'] as String?),
                      ),
                    ],
                  ),
                ),
              ),
              _action(
                context,
                'Delete everything',
                'Sessions, snapshots, and daily statistics',
                () => repo.clearAll(),
              ),
              _action(
                context,
                'Delete snapshots only',
                'Keep charging session summaries',
                () => repo.deleteSnapshotsOnly(),
              ),
              _action(
                context,
                'Delete daily statistics only',
                'Keep sessions and snapshots',
                () => repo.deleteDailyOnly(),
              ),
              const Card(
                child: Padding(
                  padding: EdgeInsets.all(14),
                  child: Text(
                    'Month, year, custom range, keep-last-month, and auto-cleanup options are represented in the UI plan. This scaffold includes safe destructive actions with confirmation and can be extended with date-range queries in the repository.',
                    style: TextStyle(color: AppColors.mutedText),
                  ),
                ),
              ),
            ],
          );
        },
      ),
    );
  }

  Widget _row(String label, String value) => Padding(
    padding: const EdgeInsets.symmetric(vertical: 6),
    child: Row(
      children: [
        Expanded(
          child: Text(
            label,
            style: const TextStyle(color: AppColors.mutedText),
          ),
        ),
        Text(value, style: const TextStyle(fontWeight: FontWeight.w800)),
      ],
    ),
  );

  Widget _action(
    BuildContext context,
    String title,
    String subtitle,
    Future<void> Function() run,
  ) => Card(
    child: ListTile(
      leading: const Icon(Icons.delete_outline, color: AppColors.red),
      title: Text(title),
      subtitle: Text(subtitle),
      onTap: () async {
        final ok = await showDialog<bool>(
          context: context,
          builder: (context) => AlertDialog(
            title: Text(title),
            content: Text(
              'Preview: matching local records will be deleted. This cannot restore data after app restart.',
            ),
            actions: [
              TextButton(
                onPressed: () => Navigator.pop(context, false),
                child: const Text('Cancel'),
              ),
              FilledButton(
                onPressed: () => Navigator.pop(context, true),
                child: const Text('Delete'),
              ),
            ],
          ),
        );
        if (ok == true && context.mounted) {
          await run();
          if (!context.mounted) return;
          ScaffoldMessenger.of(
            context,
          ).showSnackBar(const SnackBar(content: Text('Local data deleted')));
        }
      },
    ),
  );
}
