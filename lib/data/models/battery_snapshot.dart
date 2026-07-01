class BatterySnapshot {
  BatterySnapshot({
    this.id,
    this.sessionId,
    required this.timestamp,
    required this.batteryLevel,
    required this.status,
    required this.plugType,
    this.currentMa,
    this.voltageV,
    this.powerW,
    this.temperatureC,
    required this.health,
    required this.technology,
  });

  final int? id;
  final int? sessionId;
  final String timestamp;
  final int? batteryLevel;
  final String status;
  final String plugType;
  final double? currentMa;
  final double? voltageV;
  final double? powerW;
  final double? temperatureC;
  final String health;
  final String technology;

  Map<String, Object?> toMap() => {
    'id': id,
    'session_id': sessionId,
    'timestamp': timestamp,
    'battery_level': batteryLevel,
    'status': status,
    'plug_type': plugType,
    'current_ma': currentMa,
    'voltage_v': voltageV,
    'power_w': powerW,
    'temperature_c': temperatureC,
    'health': health,
    'technology': technology,
  };

  factory BatterySnapshot.fromMap(Map<String, Object?> map) => BatterySnapshot(
    id: map['id'] as int?,
    sessionId: map['session_id'] as int?,
    timestamp: '${map['timestamp']}',
    batteryLevel: map['battery_level'] as int?,
    status: '${map['status'] ?? 'Unknown'}',
    plugType: '${map['plug_type'] ?? 'Unknown'}',
    currentMa: (map['current_ma'] as num?)?.toDouble(),
    voltageV: (map['voltage_v'] as num?)?.toDouble(),
    powerW: (map['power_w'] as num?)?.toDouble(),
    temperatureC: (map['temperature_c'] as num?)?.toDouble(),
    health: '${map['health'] ?? 'Not supported'}',
    technology: '${map['technology'] ?? 'Not supported'}',
  );
}
