# VoltVault

VoltVault is an Android-only Flutter app for offline battery monitoring, live charging metrics, and local charging history. It tracks charging sessions, records battery snapshots, shows power and temperature charts, and stores all data on the phone using SQLite.

## Highlights

- Offline-first battery monitoring app
- No backend, no login, no Firebase, no API, and no internet permission
- Local SQLite storage for charging sessions, snapshots, daily statistics, and settings
- Native Kotlin Android battery integration through Flutter platform channels
- Material 3 interface with a premium dark cyber battery theme
- Live dashboard for battery percentage, charging status, current, voltage, power, temperature, plug type, health, technology, device model, and Android version
- Real-time charts for battery level, current, voltage, power, and temperature
- Charging history with session details, speed category, average/peak accepted power, peak temperature, duration, and overcharge duration
- Battery health and analytics screens with clearly labeled estimated values
- Local notifications for charging events and battery thresholds
- CSV export for charging session history
- Storage management for clearing local records

## Tech Stack

- Flutter and Dart
- Android Kotlin platform channels
- `sqflite` for SQLite
- `flutter_riverpod` for state management
- `fl_chart` for charts
- `flutter_local_notifications` for local notifications
- `shared_preferences` for app settings
- Material 3

## Android Battery Data

VoltVault reads Android battery data using `BatteryManager`, `ACTION_BATTERY_CHANGED`, and power connection broadcasts. Some values depend on device and OEM support:

- Current mA
- Average current mA
- Charge counter
- Battery capacity
- Battery health details

Unsupported values are shown as `--`, `Not supported`, or labeled as estimated. VoltVault does not claim exact physical charger wattage. Power values are calculated as actual power accepted by the phone:

```text
powerW = voltageV * abs(currentMa) / 1000
```

## Offline and Privacy

VoltVault is designed to work fully offline. The Android manifests do not request `INTERNET`, and all records stay on the device in the local SQLite database unless the user exports a CSV file.

## Background Tracking

Charging tracking is best-effort on Android. VoltVault uses native battery events and a lightweight foreground service path where supported, but OEM battery optimization and Android force-stop behavior can still block background work. If the app is force-stopped, tracking cannot continue until the app is opened again.

## Run Locally

```bash
flutter pub get
flutter run
```

To run on a specific Android device:

```bash
flutter devices
flutter run -d <device-id>
```

## Build APK

```bash
flutter build apk --release
```

The release APK is generated at:

```text
build/app/outputs/flutter-apk/app-release.apk
```

## Package

```text
com.voltvault.app
```

## Project Structure

```text
lib/
  core/
  data/
    database/
    models/
    repositories/
    services/
  features/
    analytics/
    dashboard/
    health/
    history/
    live_monitor/
    session_details/
    settings/
    splash/
    storage_management/
  widgets/

android/app/src/main/kotlin/com/voltvault/app/
  BatteryPlugin.kt
  BatteryMonitorService.kt
  MainActivity.kt
```
