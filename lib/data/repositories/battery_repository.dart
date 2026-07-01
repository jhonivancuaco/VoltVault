import 'dart:io';

import 'package:csv/csv.dart';
import 'package:path_provider/path_provider.dart';
import 'package:share_plus/share_plus.dart';
import 'package:sqflite/sqflite.dart';

import '../../core/utils/formatters.dart';
import '../database/app_database.dart';
import '../models/battery_info.dart';
import '../models/battery_snapshot.dart';
import '../models/charging_session.dart';

class BatteryRepository {
  Future<Database> get _db => AppDatabase.instance.database;

  Future<int> createSession(BatteryInfo info) async {
    final now = DateTime.now().toIso8601String();
    final watts = info.powerW ?? 0;
    final session = ChargingSession(
      startTime: now,
      startLevel: info.percent,
      plugType: info.plugType,
      speedCategory: speedCategory(watts),
      chargerClass: 'Estimated from accepted power',
      startCurrentMa: info.currentNowMa,
      minCurrentMa: info.currentNowMa,
      maxCurrentMa: info.currentNowMa,
      avgCurrentMa: info.currentNowMa,
      startVoltageV: info.voltageV,
      minVoltageV: info.voltageV,
      maxVoltageV: info.voltageV,
      avgVoltageV: info.voltageV,
      startTempC: info.temperatureC,
      avgTempC: info.temperatureC,
      peakTempC: info.temperatureC,
      startPowerW: info.powerW,
      avgPowerW: info.powerW,
      peakPowerW: info.powerW,
      actualPeakAcceptedPowerW: info.powerW,
      actualAvgAcceptedPowerW: info.powerW,
      batteryHealth: info.health,
      batteryTechnology: info.technology,
      createdAt: now,
    );
    final id = await (await _db).insert('charging_sessions', session.toMap());
    await addSnapshot(info, sessionId: id);
    return id;
  }

  Future<void> addSnapshot(BatteryInfo info, {int? sessionId}) async {
    final snapshot = BatterySnapshot(
      sessionId: sessionId,
      timestamp: DateTime.now().toIso8601String(),
      batteryLevel: info.percent,
      status: info.status,
      plugType: info.plugType,
      currentMa: info.currentNowMa,
      voltageV: info.voltageV,
      powerW: info.powerW,
      temperatureC: info.temperatureC,
      health: info.health,
      technology: info.technology,
    );
    await (await _db).insert('battery_snapshots', snapshot.toMap());
    await _updateDaily(info);
  }

  Future<ChargingSession?> openSession() async {
    final rows = await (await _db).query(
      'charging_sessions',
      where: 'end_time IS NULL',
      orderBy: 'id DESC',
      limit: 1,
    );
    if (rows.isEmpty) return null;
    return ChargingSession.fromMap(rows.first);
  }

  Future<void> refreshOpenSession(int id, BatteryInfo info) async {
    final snapshots = await snapshotsForSession(id);
    final currents = [
      ...snapshots.map((e) => e.currentMa),
      info.currentNowMa,
    ].whereType<double>().toList();
    final voltages = [
      ...snapshots.map((e) => e.voltageV),
      info.voltageV,
    ].whereType<double>().toList();
    final temps = [
      ...snapshots.map((e) => e.temperatureC),
      info.temperatureC,
    ].whereType<double>().toList();
    final powers = [
      ...snapshots.map((e) => e.powerW),
      info.powerW,
    ].whereType<double>().toList();
    String? hit(int percent) {
      for (final s in snapshots) {
        final level = s.batteryLevel;
        if (level != null && level >= percent) return s.timestamp;
      }
      return info.percent != null && info.percent! >= percent
          ? DateTime.now().toIso8601String()
          : null;
    }

    await (await _db).update(
      'charging_sessions',
      {
        'min_current_ma': _min(currents),
        'max_current_ma': _max(currents),
        'avg_current_ma': _avg(currents),
        'min_voltage_v': _min(voltages),
        'max_voltage_v': _max(voltages),
        'avg_voltage_v': _avg(voltages),
        'avg_temp_c': _avg(temps),
        'peak_temp_c': _max(temps),
        'avg_power_w': _avg(powers),
        'peak_power_w': _max(powers),
        'actual_peak_accepted_power_w': _max(powers),
        'actual_avg_accepted_power_w': _avg(powers),
        'reached_80_time': hit(80),
        'reached_90_time': hit(90),
        'full_reached_time': hit(100),
        'speed_category': speedCategory(_max(powers) ?? 0),
      },
      where: 'id = ?',
      whereArgs: [id],
    );
  }

  Future<void> closeOpenSession(
    BatteryInfo info, {
    String reason = 'Unplugged',
  }) async {
    final session = await openSession();
    if (session == null || session.id == null) return;
    await addSnapshot(info, sessionId: session.id);
    final snapshots = await snapshotsForSession(session.id!);
    final end = DateTime.now();
    final start = DateTime.tryParse(session.startTime) ?? end;
    final full = session.fullReachedTime == null
        ? null
        : DateTime.tryParse(session.fullReachedTime!);
    final gained =
        (info.percent ?? session.startLevel ?? 0) - (session.startLevel ?? 0);
    final capacity = info.capacityMah;
    final gainedMah = capacity == null ? null : capacity * gained / 100;
    final currents = snapshots
        .map((e) => e.currentMa)
        .whereType<double>()
        .toList();
    final voltages = snapshots
        .map((e) => e.voltageV)
        .whereType<double>()
        .toList();
    final temps = snapshots
        .map((e) => e.temperatureC)
        .whereType<double>()
        .toList();
    final powers = snapshots.map((e) => e.powerW).whereType<double>().toList();
    await (await _db).update(
      'charging_sessions',
      {
        'end_time': end.toIso8601String(),
        'end_level': info.percent,
        'gained_percent': gained,
        'gained_mah': gainedMah,
        'end_current_ma': info.currentNowMa,
        'end_voltage_v': info.voltageV,
        'end_temp_c': info.temperatureC,
        'end_power_w': info.powerW,
        'min_current_ma': _min(currents),
        'max_current_ma': _max(currents),
        'avg_current_ma': _avg(currents),
        'min_voltage_v': _min(voltages),
        'max_voltage_v': _max(voltages),
        'avg_voltage_v': _avg(voltages),
        'avg_temp_c': _avg(temps),
        'peak_temp_c': _max(temps),
        'avg_power_w': _avg(powers),
        'peak_power_w': _max(powers),
        'actual_peak_accepted_power_w': _max(powers),
        'actual_avg_accepted_power_w': _avg(powers),
        'plugged_duration_seconds': end.difference(start).inSeconds,
        'active_charging_duration_seconds': (full ?? end)
            .difference(start)
            .inSeconds,
        'plugged_after_full_seconds': full == null
            ? 0
            : end.difference(full).inSeconds,
        'speed_category': speedCategory(_max(powers) ?? 0),
        'end_reason': reason,
      },
      where: 'id = ?',
      whereArgs: [session.id],
    );
  }

  Future<List<ChargingSession>> sessions({
    String? speed,
    bool oldestFirst = false,
  }) async {
    final where = speed == null || speed == 'All' ? null : 'speed_category = ?';
    final rows = await (await _db).query(
      'charging_sessions',
      where: where,
      whereArgs: where == null ? null : [speed],
      orderBy: 'start_time ${oldestFirst ? 'ASC' : 'DESC'}',
    );
    return rows.map(ChargingSession.fromMap).toList();
  }

  Future<List<BatterySnapshot>> snapshotsForSession(int sessionId) async {
    final rows = await (await _db).query(
      'battery_snapshots',
      where: 'session_id = ?',
      whereArgs: [sessionId],
      orderBy: 'timestamp ASC',
    );
    return rows.map(BatterySnapshot.fromMap).toList();
  }

  Future<List<BatterySnapshot>> recentSnapshots({int limit = 120}) async {
    final rows = await (await _db).query(
      'battery_snapshots',
      orderBy: 'timestamp DESC',
      limit: limit,
    );
    return rows.reversed.map(BatterySnapshot.fromMap).toList();
  }

  Future<Map<String, Object?>> storageSummary() async {
    final db = await _db;
    final path = await AppDatabase.instance.databasePath;
    final file = File(path);
    final sessionCount =
        Sqflite.firstIntValue(
          await db.rawQuery('SELECT COUNT(*) FROM charging_sessions'),
        ) ??
        0;
    final snapshotCount =
        Sqflite.firstIntValue(
          await db.rawQuery('SELECT COUNT(*) FROM battery_snapshots'),
        ) ??
        0;
    final dailyCount =
        Sqflite.firstIntValue(
          await db.rawQuery('SELECT COUNT(*) FROM daily_statistics'),
        ) ??
        0;
    final bounds = await db.rawQuery(
      'SELECT MIN(timestamp) AS oldest, MAX(timestamp) AS newest FROM battery_snapshots',
    );
    return {
      'databaseSize': await file.exists() ? await file.length() : 0,
      'sessionCount': sessionCount,
      'snapshotCount': snapshotCount,
      'dailyCount': dailyCount,
      'oldest': bounds.first['oldest'],
      'newest': bounds.first['newest'],
    };
  }

  Future<void> clearAll() async {
    final db = await _db;
    await db.delete('battery_snapshots');
    await db.delete('charging_sessions');
    await db.delete('daily_statistics');
  }

  Future<void> deleteSnapshotsOnly() async =>
      (await _db).delete('battery_snapshots');
  Future<void> deleteDailyOnly() async =>
      (await _db).delete('daily_statistics');

  Future<void> exportCsv() async {
    final rows = (await sessions(oldestFirst: true)).map(
      (s) => [
        s.id,
        s.startTime,
        s.endTime,
        s.startLevel,
        s.endLevel,
        s.gainedPercent,
        s.gainedMah,
        s.plugType,
        s.speedCategory,
        s.avgPowerW,
        s.peakPowerW,
        s.avgCurrentMa,
        s.maxCurrentMa,
        s.avgVoltageV,
        s.maxVoltageV,
        s.avgTempC,
        s.peakTempC,
        s.pluggedDurationSeconds,
        s.pluggedAfterFullSeconds,
        s.endReason,
      ],
    );
    final csv = const CsvEncoder().convert([
      [
        'session id',
        'start time',
        'end time',
        'start level',
        'end level',
        'gained %',
        'gained mAh',
        'plug type',
        'speed category',
        'avg power',
        'peak power',
        'avg current',
        'peak current',
        'avg voltage',
        'peak voltage',
        'avg temp',
        'peak temp',
        'duration',
        'plugged after full',
        'end reason',
      ],
      ...rows,
    ]);
    final dir = await getTemporaryDirectory();
    final file = File('${dir.path}/voltvault_sessions.csv');
    await file.writeAsString(csv);
    await SharePlus.instance.share(
      ShareParams(
        files: [XFile(file.path)],
        text: 'VoltVault charging history',
      ),
    );
  }

  Future<void> _updateDaily(BatteryInfo info) async {
    final db = await _db;
    final date = DateTime.now().toIso8601String().substring(0, 10);
    final existing = await db.query(
      'daily_statistics',
      where: 'date = ?',
      whereArgs: [date],
      limit: 1,
    );
    final power = info.powerW ?? 0;
    final temp = info.temperatureC ?? 0;
    if (existing.isEmpty) {
      await db.insert('daily_statistics', {
        'date': date,
        'total_charged_percent': 0,
        'total_discharged_percent': 0,
        'charging_session_count': 0,
        'total_charging_seconds': 0,
        'peak_power_w': power,
        'peak_temperature_c': temp,
        'avg_temperature_c': temp,
      });
    } else {
      final row = existing.first;
      await db.update(
        'daily_statistics',
        {
          'peak_power_w': [
            power,
            (row['peak_power_w'] as num?)?.toDouble() ?? 0,
          ].reduce((a, b) => a > b ? a : b),
          'peak_temperature_c': [
            temp,
            (row['peak_temperature_c'] as num?)?.toDouble() ?? 0,
          ].reduce((a, b) => a > b ? a : b),
          'avg_temperature_c': temp,
        },
        where: 'date = ?',
        whereArgs: [date],
      );
    }
  }

  double? _min(List<double> values) =>
      values.isEmpty ? null : values.reduce((a, b) => a < b ? a : b);
  double? _max(List<double> values) =>
      values.isEmpty ? null : values.reduce((a, b) => a > b ? a : b);
  double? _avg(List<double> values) =>
      values.isEmpty ? null : values.reduce((a, b) => a + b) / values.length;
}
