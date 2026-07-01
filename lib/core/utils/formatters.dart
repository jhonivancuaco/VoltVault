import 'package:intl/intl.dart';

String fixed(num? value, [int digits = 1, String suffix = '']) {
  if (value == null || value.isNaN || value.isInfinite) return '--';
  return '${value.toStringAsFixed(digits)}$suffix';
}

String integer(num? value, [String suffix = '']) {
  if (value == null || value.isNaN || value.isInfinite) return '--';
  return '${value.round()}$suffix';
}

String dateTimeLabel(String? iso) {
  if (iso == null || iso.isEmpty) return '--';
  final dt = DateTime.tryParse(iso);
  if (dt == null) return '--';
  return DateFormat('MMM d, yyyy h:mm a').format(dt.toLocal());
}

String timeLabel(String? iso) {
  if (iso == null || iso.isEmpty) return '--';
  final dt = DateTime.tryParse(iso);
  if (dt == null) return '--';
  return DateFormat('h:mm a').format(dt.toLocal());
}

String durationLabel(int? seconds) {
  if (seconds == null || seconds <= 0) return '0m';
  final d = Duration(seconds: seconds);
  final h = d.inHours;
  final m = d.inMinutes.remainder(60);
  if (h > 0) return '${h}h ${m}m';
  return '${m}m';
}

String speedCategory(double watts) {
  if (watts < 5) return 'Very Slow';
  if (watts < 10) return 'Slow';
  if (watts < 18) return 'Standard';
  if (watts < 30) return 'Fast';
  if (watts < 45) return 'Super Fast';
  if (watts < 65) return 'Ultra Fast';
  return 'Extreme Fast';
}

String etaToFull(
  int? level,
  double? avgPowerW,
  double? capacityMah,
  double? voltageV,
) {
  if (level == null ||
      avgPowerW == null ||
      capacityMah == null ||
      voltageV == null) {
    return '--';
  }
  if (level >= 100 || avgPowerW <= 0 || capacityMah <= 0 || voltageV <= 0) {
    return '--';
  }
  final remainingWh = ((100 - level) / 100) * capacityMah / 1000 * voltageV;
  final hours = remainingWh / avgPowerW;
  return durationLabel((hours * 3600).round());
}
