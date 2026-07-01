import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/constants/app_colors.dart';
import '../../core/utils/formatters.dart';
import '../../data/models/charging_session.dart';
import '../../data/services/battery_controller.dart';
import '../analytics/analytics_screen.dart';
import '../session_details/charging_session_details_screen.dart';

class ChargingHistoryScreen extends ConsumerStatefulWidget {
  const ChargingHistoryScreen({super.key});

  @override
  ConsumerState<ChargingHistoryScreen> createState() =>
      _ChargingHistoryScreenState();
}

class _ChargingHistoryScreenState extends ConsumerState<ChargingHistoryScreen> {
  String _speed = 'All';
  bool _oldestFirst = false;

  @override
  Widget build(BuildContext context) {
    final controller = ref.watch(batteryControllerProvider);
    var sessions = controller.history;
    if (_speed != 'All') {
      sessions = sessions.where((s) => s.speedCategory == _speed).toList();
    }
    if (_oldestFirst) {
      sessions = sessions.reversed.toList();
    }
    return Scaffold(
      appBar: AppBar(
        title: const Text('Charging History'),
        actions: [
          IconButton(
            tooltip: 'Daily analytics',
            icon: const Icon(Icons.calendar_month),
            onPressed: () => Navigator.of(
              context,
            ).push(MaterialPageRoute(builder: (_) => const AnalyticsScreen())),
          ),
        ],
      ),
      body: Column(
        children: [
          SizedBox(
            height: 52,
            child: ListView(
              scrollDirection: Axis.horizontal,
              padding: const EdgeInsets.symmetric(horizontal: 12),
              children: [
                _choice('All'),
                _choice('Very Slow'),
                _choice('Slow'),
                _choice('Standard'),
                _choice('Fast'),
                _choice('Super Fast'),
                _choice('Ultra Fast'),
                _choice('Extreme Fast'),
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 4),
                  child: ChoiceChip(
                    label: Text(_oldestFirst ? 'Oldest first' : 'Newest first'),
                    selected: _oldestFirst,
                    onSelected: (_) =>
                        setState(() => _oldestFirst = !_oldestFirst),
                  ),
                ),
              ],
            ),
          ),
          Expanded(
            child: sessions.isEmpty
                ? const Center(
                    child: Text(
                      'No charging sessions yet',
                      style: TextStyle(color: AppColors.mutedText),
                    ),
                  )
                : ListView.builder(
                    padding: const EdgeInsets.all(16),
                    itemCount: sessions.length,
                    itemBuilder: (context, index) =>
                        _SessionTile(session: sessions[index]),
                  ),
          ),
        ],
      ),
    );
  }

  Widget _choice(String label) => Padding(
    padding: const EdgeInsets.symmetric(horizontal: 4),
    child: ChoiceChip(
      label: Text(label),
      selected: _speed == label,
      onSelected: (_) => setState(() => _speed = label),
    ),
  );
}

class _SessionTile extends StatelessWidget {
  const _SessionTile({required this.session});
  final ChargingSession session;

  @override
  Widget build(BuildContext context) {
    return Card(
      child: ListTile(
        title: Text(
          '${dateTimeLabel(session.startTime)}  ${session.startLevel ?? '--'}% -> ${session.endLevel ?? '--'}%',
        ),
        subtitle: Text(
          '${durationLabel(session.pluggedDurationSeconds)}  ${session.plugType}  Avg ${fixed(session.avgPowerW, 1, 'W')}',
        ),
        trailing: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          crossAxisAlignment: CrossAxisAlignment.end,
          children: [
            Text(
              '+${session.gainedPercent ?? 0}%',
              style: const TextStyle(
                color: AppColors.green,
                fontWeight: FontWeight.w900,
              ),
            ),
            Text(
              session.speedCategory,
              style: const TextStyle(color: AppColors.mutedText, fontSize: 12),
            ),
          ],
        ),
        onTap: () => Navigator.of(context).push(
          MaterialPageRoute(
            builder: (_) => ChargingSessionDetailsScreen(session: session),
          ),
        ),
      ),
    );
  }
}
