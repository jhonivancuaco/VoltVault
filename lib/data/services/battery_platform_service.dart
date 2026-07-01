import 'dart:async';

import 'package:flutter/services.dart';

import '../models/battery_info.dart';

class BatteryPlatformService {
  static const _method = MethodChannel('voltvault/battery');
  static const _events = EventChannel('voltvault/battery_events');

  Stream<BatteryInfo>? _stream;

  Future<BatteryInfo> getBatteryInfo() async {
    try {
      final result = await _method.invokeMapMethod<dynamic, dynamic>(
        'getBatteryInfo',
      );
      return BatteryInfo.fromMap(result ?? {});
    } on PlatformException {
      return BatteryInfo.empty();
    }
  }

  Stream<BatteryInfo> batteryEvents() {
    _stream ??= _events.receiveBroadcastStream().map((event) {
      if (event is Map) return BatteryInfo.fromMap(event);
      return BatteryInfo.empty();
    });
    return _stream!;
  }

  Future<void> startBatteryMonitoring() async {
    try {
      await _method.invokeMethod('startBatteryMonitoring');
    } on PlatformException {
      // Native monitoring is best-effort. The app keeps manual polling active.
    }
  }

  Future<void> stopBatteryMonitoring() async {
    try {
      await _method.invokeMethod('stopBatteryMonitoring');
    } on PlatformException {
      // Ignore unsupported native monitor shutdowns.
    }
  }

  Future<void> requestIgnoreBatteryOptimizations() async {
    try {
      await _method.invokeMethod('requestIgnoreBatteryOptimizations');
    } on PlatformException {
      // Some devices do not expose this intent.
    }
  }
}
