class BatteryInfo {
  const BatteryInfo({
    required this.level,
    required this.percent,
    required this.status,
    required this.isCharging,
    required this.plugType,
    required this.health,
    required this.temperatureC,
    required this.voltageV,
    required this.currentNowMa,
    required this.currentAverageMa,
    required this.chargeCounterMah,
    required this.capacityMah,
    required this.technology,
    required this.deviceModel,
    required this.androidVersion,
  });

  final int? level;
  final int? percent;
  final String status;
  final bool isCharging;
  final String plugType;
  final String health;
  final double? temperatureC;
  final double? voltageV;
  final double? currentNowMa;
  final double? currentAverageMa;
  final double? chargeCounterMah;
  final double? capacityMah;
  final String technology;
  final String deviceModel;
  final String androidVersion;

  double? get powerW {
    final v = voltageV;
    final ma = currentNowMa;
    if (v == null || ma == null) return null;
    return v * ma.abs() / 1000;
  }

  factory BatteryInfo.empty() => const BatteryInfo(
    level: null,
    percent: null,
    status: 'Unknown',
    isCharging: false,
    plugType: 'Unknown',
    health: 'Not supported',
    temperatureC: null,
    voltageV: null,
    currentNowMa: null,
    currentAverageMa: null,
    chargeCounterMah: null,
    capacityMah: null,
    technology: 'Not supported',
    deviceModel: 'Unknown device',
    androidVersion: 'Unknown',
  );

  factory BatteryInfo.fromMap(Map<dynamic, dynamic> map) {
    double? asDouble(dynamic v) {
      if (v == null) return null;
      if (v is num) return v.toDouble();
      return double.tryParse('$v');
    }

    int? asInt(dynamic v) {
      if (v == null) return null;
      if (v is num) return v.round();
      return int.tryParse('$v');
    }

    return BatteryInfo(
      level: asInt(map['level']),
      percent: asInt(map['percent']),
      status: '${map['status'] ?? 'Unknown'}',
      isCharging: map['isCharging'] == true,
      plugType: '${map['plugType'] ?? 'Unknown'}',
      health: '${map['health'] ?? 'Not supported'}',
      temperatureC: asDouble(map['temperatureC']),
      voltageV: asDouble(map['voltageV']),
      currentNowMa: asDouble(map['currentNowMa']),
      currentAverageMa: asDouble(map['currentAverageMa']),
      chargeCounterMah: asDouble(map['chargeCounterMah']),
      capacityMah: asDouble(map['capacityMah']),
      technology: '${map['technology'] ?? 'Not supported'}',
      deviceModel: '${map['deviceModel'] ?? 'Unknown device'}',
      androidVersion: '${map['androidVersion'] ?? 'Unknown'}',
    );
  }
}
