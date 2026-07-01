class ChargingSession {
  ChargingSession({
    this.id,
    required this.startTime,
    this.endTime,
    this.startLevel,
    this.endLevel,
    this.gainedPercent,
    this.gainedMah,
    required this.plugType,
    required this.speedCategory,
    required this.chargerClass,
    this.actualPeakAcceptedPowerW,
    this.actualAvgAcceptedPowerW,
    this.startCurrentMa,
    this.endCurrentMa,
    this.minCurrentMa,
    this.maxCurrentMa,
    this.avgCurrentMa,
    this.startVoltageV,
    this.endVoltageV,
    this.minVoltageV,
    this.maxVoltageV,
    this.avgVoltageV,
    this.startTempC,
    this.endTempC,
    this.avgTempC,
    this.peakTempC,
    this.startPowerW,
    this.endPowerW,
    this.avgPowerW,
    this.peakPowerW,
    this.pluggedDurationSeconds,
    this.activeChargingDurationSeconds,
    this.pluggedAfterFullSeconds,
    this.reached80Time,
    this.reached90Time,
    this.fullReachedTime,
    this.endReason,
    required this.batteryHealth,
    required this.batteryTechnology,
    required this.createdAt,
  });

  final int? id;
  final String startTime;
  final String? endTime;
  final int? startLevel;
  final int? endLevel;
  final int? gainedPercent;
  final double? gainedMah;
  final String plugType;
  final String speedCategory;
  final String chargerClass;
  final double? actualPeakAcceptedPowerW;
  final double? actualAvgAcceptedPowerW;
  final double? startCurrentMa;
  final double? endCurrentMa;
  final double? minCurrentMa;
  final double? maxCurrentMa;
  final double? avgCurrentMa;
  final double? startVoltageV;
  final double? endVoltageV;
  final double? minVoltageV;
  final double? maxVoltageV;
  final double? avgVoltageV;
  final double? startTempC;
  final double? endTempC;
  final double? avgTempC;
  final double? peakTempC;
  final double? startPowerW;
  final double? endPowerW;
  final double? avgPowerW;
  final double? peakPowerW;
  final int? pluggedDurationSeconds;
  final int? activeChargingDurationSeconds;
  final int? pluggedAfterFullSeconds;
  final String? reached80Time;
  final String? reached90Time;
  final String? fullReachedTime;
  final String? endReason;
  final String batteryHealth;
  final String batteryTechnology;
  final String createdAt;

  bool get isOpen => endTime == null;

  Map<String, Object?> toMap() => {
    'id': id,
    'start_time': startTime,
    'end_time': endTime,
    'start_level': startLevel,
    'end_level': endLevel,
    'gained_percent': gainedPercent,
    'gained_mah': gainedMah,
    'plug_type': plugType,
    'speed_category': speedCategory,
    'charger_class': chargerClass,
    'actual_peak_accepted_power_w': actualPeakAcceptedPowerW,
    'actual_avg_accepted_power_w': actualAvgAcceptedPowerW,
    'start_current_ma': startCurrentMa,
    'end_current_ma': endCurrentMa,
    'min_current_ma': minCurrentMa,
    'max_current_ma': maxCurrentMa,
    'avg_current_ma': avgCurrentMa,
    'start_voltage_v': startVoltageV,
    'end_voltage_v': endVoltageV,
    'min_voltage_v': minVoltageV,
    'max_voltage_v': maxVoltageV,
    'avg_voltage_v': avgVoltageV,
    'start_temp_c': startTempC,
    'end_temp_c': endTempC,
    'avg_temp_c': avgTempC,
    'peak_temp_c': peakTempC,
    'start_power_w': startPowerW,
    'end_power_w': endPowerW,
    'avg_power_w': avgPowerW,
    'peak_power_w': peakPowerW,
    'plugged_duration_seconds': pluggedDurationSeconds,
    'active_charging_duration_seconds': activeChargingDurationSeconds,
    'plugged_after_full_seconds': pluggedAfterFullSeconds,
    'reached_80_time': reached80Time,
    'reached_90_time': reached90Time,
    'full_reached_time': fullReachedTime,
    'end_reason': endReason,
    'battery_health': batteryHealth,
    'battery_technology': batteryTechnology,
    'created_at': createdAt,
  };

  factory ChargingSession.fromMap(Map<String, Object?> map) => ChargingSession(
    id: map['id'] as int?,
    startTime: '${map['start_time']}',
    endTime: map['end_time'] as String?,
    startLevel: map['start_level'] as int?,
    endLevel: map['end_level'] as int?,
    gainedPercent: map['gained_percent'] as int?,
    gainedMah: (map['gained_mah'] as num?)?.toDouble(),
    plugType: '${map['plug_type'] ?? 'Unknown'}',
    speedCategory: '${map['speed_category'] ?? 'Unknown'}',
    chargerClass: '${map['charger_class'] ?? 'Estimated'}',
    actualPeakAcceptedPowerW: (map['actual_peak_accepted_power_w'] as num?)
        ?.toDouble(),
    actualAvgAcceptedPowerW: (map['actual_avg_accepted_power_w'] as num?)
        ?.toDouble(),
    startCurrentMa: (map['start_current_ma'] as num?)?.toDouble(),
    endCurrentMa: (map['end_current_ma'] as num?)?.toDouble(),
    minCurrentMa: (map['min_current_ma'] as num?)?.toDouble(),
    maxCurrentMa: (map['max_current_ma'] as num?)?.toDouble(),
    avgCurrentMa: (map['avg_current_ma'] as num?)?.toDouble(),
    startVoltageV: (map['start_voltage_v'] as num?)?.toDouble(),
    endVoltageV: (map['end_voltage_v'] as num?)?.toDouble(),
    minVoltageV: (map['min_voltage_v'] as num?)?.toDouble(),
    maxVoltageV: (map['max_voltage_v'] as num?)?.toDouble(),
    avgVoltageV: (map['avg_voltage_v'] as num?)?.toDouble(),
    startTempC: (map['start_temp_c'] as num?)?.toDouble(),
    endTempC: (map['end_temp_c'] as num?)?.toDouble(),
    avgTempC: (map['avg_temp_c'] as num?)?.toDouble(),
    peakTempC: (map['peak_temp_c'] as num?)?.toDouble(),
    startPowerW: (map['start_power_w'] as num?)?.toDouble(),
    endPowerW: (map['end_power_w'] as num?)?.toDouble(),
    avgPowerW: (map['avg_power_w'] as num?)?.toDouble(),
    peakPowerW: (map['peak_power_w'] as num?)?.toDouble(),
    pluggedDurationSeconds: map['plugged_duration_seconds'] as int?,
    activeChargingDurationSeconds:
        map['active_charging_duration_seconds'] as int?,
    pluggedAfterFullSeconds: map['plugged_after_full_seconds'] as int?,
    reached80Time: map['reached_80_time'] as String?,
    reached90Time: map['reached_90_time'] as String?,
    fullReachedTime: map['full_reached_time'] as String?,
    endReason: map['end_reason'] as String?,
    batteryHealth: '${map['battery_health'] ?? 'Not supported'}',
    batteryTechnology: '${map['battery_technology'] ?? 'Not supported'}',
    createdAt: '${map['created_at']}',
  );
}
