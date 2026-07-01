import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/legacy.dart';

import '../../core/utils/formatters.dart';
import '../models/battery_info.dart';
import '../models/battery_snapshot.dart';
import '../models/charging_session.dart';
import '../repositories/battery_repository.dart';
import 'battery_platform_service.dart';
import 'notification_service.dart';
import 'settings_service.dart';

final batteryControllerProvider = ChangeNotifierProvider<BatteryController>((
  ref,
) {
  final controller = BatteryController(
    BatteryPlatformService(),
    BatteryRepository(),
    SettingsService(),
  );
  controller.start();
  ref.onDispose(controller.dispose);
  return controller;
});

class BatteryController extends ChangeNotifier {
  BatteryController(this.platform, this.repository, this.settings);

  final BatteryPlatformService platform;
  final BatteryRepository repository;
  final SettingsService settings;

  BatteryInfo current = BatteryInfo.empty();
  List<BatterySnapshot> recent = [];
  List<ChargingSession> history = [];
  bool loading = true;
  int samplingSeconds = 30;
  Timer? _timer;
  StreamSubscription<BatteryInfo>? _events;
  bool _lastCharging = false;
  int? _activeSessionId;
  final Set<String> _sentSessionAlerts = {};

  Future<void> start() async {
    await NotificationService.instance.init();
    samplingSeconds = await settings.samplingSeconds();
    await platform.startBatteryMonitoring();
    _events = platform.batteryEvents().listen(_handleInfo, onError: (_) {});
    await sample();
    _timer = Timer.periodic(
      Duration(seconds: samplingSeconds),
      (_) => sample(),
    );
  }

  Future<void> sample() async {
    final info = await platform.getBatteryInfo();
    await _handleInfo(info);
  }

  Future<void> updateSampling(int seconds) async {
    samplingSeconds = seconds;
    await settings.setSamplingSeconds(seconds);
    _timer?.cancel();
    _timer = Timer.periodic(
      Duration(seconds: samplingSeconds),
      (_) => sample(),
    );
    notifyListeners();
  }

  Future<void> _handleInfo(BatteryInfo info) async {
    current = info;
    final open = await repository.openSession();
    _activeSessionId = open?.id;
    if (info.isCharging && open == null) {
      _sentSessionAlerts.clear();
      _activeSessionId = await repository.createSession(info);
      if (await settings.notificationEnabled('charging_started')) {
        await NotificationService.instance.show(
          'Charging started',
          'VoltVault started a new local charging session.',
          id: 100,
        );
      }
    } else if (!info.isCharging && open != null) {
      await repository.closeOpenSession(info);
      if (await settings.notificationEnabled('charging_stopped')) {
        await NotificationService.instance.show(
          'Charging stopped',
          'Charging history was saved locally.',
          id: 101,
        );
      }
      _sentSessionAlerts.clear();
    } else if (info.isCharging && open?.id != null) {
      await repository.addSnapshot(info, sessionId: open!.id);
      await repository.refreshOpenSession(open.id!, info);
      await _thresholdNotifications(open.id!, info);
    } else if (!info.isCharging && await settings.dischargeMonitor()) {
      await repository.addSnapshot(info);
    }
    _lastCharging = info.isCharging;
    recent = await repository.recentSnapshots();
    history = await repository.sessions();
    loading = false;
    notifyListeners();
  }

  Future<void> _thresholdNotifications(int sessionId, BatteryInfo info) async {
    final level = info.percent ?? 0;
    final power = info.powerW ?? 0;
    if (level >= 80) {
      await _showSessionAlertOnce(
        sessionId: sessionId,
        alertKey: 'battery_80',
        'Battery reached 80%',
        'Current accepted power: ${fixed(power, 1, 'W')}.',
      );
    }
    if (level >= 90) {
      await _showSessionAlertOnce(
        sessionId: sessionId,
        alertKey: 'battery_90',
        'Battery reached 90%',
        'VoltVault is still tracking this session.',
      );
    }
    if (level >= 100) {
      await _showSessionAlertOnce(
        sessionId: sessionId,
        alertKey: 'battery_100',
        'Battery full',
        'Unplug when convenient to reduce time plugged after full.',
      );
    }
    if ((info.temperatureC ?? 0) > 40) {
      await _showSessionAlertOnce(
        sessionId: sessionId,
        alertKey: 'temperature',
        'Battery temperature high',
        'Temperature is ${fixed(info.temperatureC, 1, 'C')}.',
      );
    }
    if (_lastCharging && power < 5) {
      await _showSessionAlertOnce(
        sessionId: sessionId,
        alertKey: 'slow',
        'Slow charging detected',
        'Accepted power is below 5W.',
      );
    }
    if (_lastCharging && power >= 18) {
      await _showSessionAlertOnce(
        sessionId: sessionId,
        alertKey: 'fast',
        'Fast charging detected',
        'Accepted power category: ${speedCategory(power)}.',
      );
    }
  }

  Future<void> _showSessionAlertOnce(
    String title,
    String body, {
    required int sessionId,
    required String alertKey,
  }) async {
    final key = '$sessionId:$alertKey';
    if (_sentSessionAlerts.contains(key)) return;
    _sentSessionAlerts.add(key);

    if (!await settings.notificationEnabled(alertKey)) return;

    await NotificationService.instance.show(
      title,
      body,
      id: _notificationId(sessionId, alertKey),
    );
  }

  int _notificationId(int sessionId, String alertKey) {
    const offsets = {
      'battery_80': 80,
      'battery_90': 90,
      'battery_100': 100,
      'temperature': 140,
      'slow': 150,
      'fast': 180,
    };
    return 1000 + ((sessionId % 10000) * 10) + (offsets[alertKey] ?? 0);
  }

  int? get activeSessionId => _activeSessionId;

  @override
  void dispose() {
    _timer?.cancel();
    _events?.cancel();
    platform.stopBatteryMonitoring();
    super.dispose();
  }
}
