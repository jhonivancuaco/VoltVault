import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/constants/app_colors.dart';
import '../../data/services/battery_controller.dart';
import '../../data/services/settings_service.dart';
import '../storage_management/storage_management_screen.dart';

class SettingsScreen extends ConsumerStatefulWidget {
  const SettingsScreen({super.key});

  @override
  ConsumerState<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends ConsumerState<SettingsScreen> {
  final _settings = SettingsService();
  String _theme = 'Dark';
  String _unit = 'Celsius';
  bool _discharge = false;
  final _notifications = {
    'charging_started': true,
    'charging_stopped': true,
    'battery_80': true,
    'battery_90': true,
    'battery_100': true,
    'temperature': true,
    'slow': true,
    'fast': true,
    'battery_low': true,
    'full_too_long': true,
  };

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    _theme = await _settings.themeMode();
    _unit = await _settings.temperatureUnit();
    _discharge = await _settings.dischargeMonitor();
    for (final key in _notifications.keys) {
      _notifications[key] = await _settings.notificationEnabled(key);
    }
    if (mounted) setState(() {});
  }

  @override
  Widget build(BuildContext context) {
    final controller = ref.watch(batteryControllerProvider);
    return Scaffold(
      appBar: AppBar(title: const Text('Settings')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          _section('Display'),
          DropdownButtonFormField<String>(
            initialValue: _theme,
            decoration: const InputDecoration(labelText: 'Theme'),
            items: const [
              'Dark',
              'Light',
              'System',
            ].map((e) => DropdownMenuItem(value: e, child: Text(e))).toList(),
            onChanged: (v) async {
              if (v == null) return;
              await _settings.setThemeMode(v);
              setState(() => _theme = v);
            },
          ),
          DropdownButtonFormField<String>(
            initialValue: _unit,
            decoration: const InputDecoration(labelText: 'Temperature unit'),
            items: const [
              'Celsius',
              'Fahrenheit',
            ].map((e) => DropdownMenuItem(value: e, child: Text(e))).toList(),
            onChanged: (v) async {
              if (v == null) return;
              await _settings.setTemperatureUnit(v);
              setState(() => _unit = v);
            },
          ),
          _section('Monitoring'),
          SegmentedButton<int>(
            segments: const [
              ButtonSegment(value: 15, label: Text('15s')),
              ButtonSegment(value: 30, label: Text('30s')),
              ButtonSegment(value: 60, label: Text('60s')),
            ],
            selected: {controller.samplingSeconds},
            onSelectionChanged: (v) => controller.updateSampling(v.first),
          ),
          SwitchListTile(
            title: const Text('Enable discharge monitor'),
            subtitle: const Text('Save snapshots while not charging'),
            value: _discharge,
            onChanged: (v) async {
              await _settings.setDischargeMonitor(v);
              setState(() => _discharge = v);
            },
          ),
          ListTile(
            leading: const Icon(Icons.battery_saver),
            title: const Text('Disable battery optimization guide'),
            subtitle: const Text(
              'Opens Android settings when supported. Force-stopped apps cannot keep tracking.',
            ),
            onTap: controller.platform.requestIgnoreBatteryOptimizations,
          ),
          _section('Notifications'),
          for (final entry in _notifications.entries)
            SwitchListTile(
              title: Text(entry.key.replaceAll('_', ' ')),
              value: entry.value,
              onChanged: (v) async {
                await _settings.setNotificationEnabled(entry.key, v);
                setState(() => _notifications[entry.key] = v);
              },
            ),
          _section('Data'),
          ListTile(
            leading: const Icon(Icons.ios_share),
            title: const Text('Export CSV'),
            onTap: () => controller.repository.exportCsv(),
          ),
          ListTile(
            leading: const Icon(Icons.storage),
            title: const Text('Storage Management'),
            onTap: () => Navigator.of(context).push(
              MaterialPageRoute(
                builder: (_) => const StorageManagementScreen(),
              ),
            ),
          ),
          _section('About app'),
          const Card(
            child: Padding(
              padding: EdgeInsets.all(14),
              child: Text(
                'VoltVault stores all data locally in SQLite. It has no backend, no login, no Firebase, no API, and no internet permission. Exact charger wattage cannot be guaranteed; power values show actual accepted phone power when the device exposes current and voltage.',
                style: TextStyle(color: AppColors.mutedText),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _section(String text) => Padding(
    padding: const EdgeInsets.only(top: 18, bottom: 8),
    child: Text(
      text,
      style: const TextStyle(
        fontSize: 16,
        fontWeight: FontWeight.w900,
        color: AppColors.cyan,
      ),
    ),
  );
}
