import 'package:shared_preferences/shared_preferences.dart';

class SettingsService {
  Future<int> samplingSeconds() async =>
      (await SharedPreferences.getInstance()).getInt('samplingSeconds') ?? 30;
  Future<void> setSamplingSeconds(int seconds) async =>
      (await SharedPreferences.getInstance()).setInt(
        'samplingSeconds',
        seconds,
      );

  Future<bool> dischargeMonitor() async =>
      (await SharedPreferences.getInstance()).getBool('dischargeMonitor') ??
      false;
  Future<void> setDischargeMonitor(bool value) async =>
      (await SharedPreferences.getInstance()).setBool(
        'dischargeMonitor',
        value,
      );

  Future<bool> notificationEnabled(String key) async =>
      (await SharedPreferences.getInstance()).getBool('notify_$key') ?? true;
  Future<void> setNotificationEnabled(String key, bool value) async =>
      (await SharedPreferences.getInstance()).setBool('notify_$key', value);

  Future<String> themeMode() async =>
      (await SharedPreferences.getInstance()).getString('themeMode') ?? 'Dark';
  Future<void> setThemeMode(String value) async =>
      (await SharedPreferences.getInstance()).setString('themeMode', value);

  Future<String> temperatureUnit() async =>
      (await SharedPreferences.getInstance()).getString('temperatureUnit') ??
      'Celsius';
  Future<void> setTemperatureUnit(String value) async =>
      (await SharedPreferences.getInstance()).setString(
        'temperatureUnit',
        value,
      );
}
