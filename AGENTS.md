Create a Flutter Android APK app named **VoltVault**.

App type:
Offline battery monitoring and charging history app.

Important:
- Android only
- No backend
- No API
- No Firebase
- No login
- No internet permission
- All data stored locally on phone using SQLite
- App must work 100% offline

Tech stack:
- Flutter latest stable
- Dart
- Kotlin Android platform channel
- SQLite using sqflite
- Riverpod or Provider
- fl_chart
- flutter_local_notifications
- shared_preferences
- Material 3

Branding:
- App name: VoltVault
- Package: com.voltvault.app
- Tagline: Smart battery history
- Theme: premium dark cyber battery UI
- Main accent: cyan

Colors:
- Background: #070B1A
- Card: #10172A
- Border: #26324D
- Cyan: #36DFF6
- Green: #43D17A
- Orange: #F7A928
- Red: #F45B69
- Text: #FFFFFF
- Muted text: #AAB4C8

Create a splash screen:
- Dark background
- Center glowing battery + lightning icon
- Text: VoltVault
- Subtitle: Smart battery history
- Smooth fade-in
- Then open dashboard
- Use flutter_native_splash if needed

Bottom tabs:
1. Dashboard
2. Live
3. History
4. Health
5. Settings

Use Kotlin native Android APIs:
- BatteryManager
- ACTION_BATTERY_CHANGED
- ACTION_POWER_CONNECTED
- ACTION_POWER_DISCONNECTED
- BroadcastReceiver
- MethodChannel
- EventChannel
- ForegroundService if needed for background tracking
- WorkManager or timer for periodic sampling

Core behavior:
- Detect when charger is plugged in
- Automatically start charging session
- Detect when charger is unplugged
- Automatically end charging session
- Record charging history even if screen is off
- Try to continue tracking in background
- Ask user to disable battery optimization for better background tracking
- Do not crash if Android/OEM blocks background tracking
- If app is force-stopped, explain tracking cannot continue until opened again

Battery info to collect:
- Battery percentage
- Charging status
- Plug type: wall charger, USB, wireless, unknown
- Battery health
- Battery technology
- Temperature °C
- Voltage V
- Current mA
- Average current mA if available
- Charge counter if available
- Battery capacity if available or estimated
- Device model
- Android version

Dashboard screen:
Show:
- Big circular battery percentage
- Charging / discharging status
- Current power W
- Current mA
- Voltage V
- Temperature °C
- Battery health
- Battery technology
- Plug type
- ETA until full when charging
- Estimated remaining time when discharging
- Capacity mAh
- Estimated charge cycles
- Device model
- Android version

Live Monitor screen:
Show real-time:
- Battery %
- Current mA
- Voltage V
- Power W
- Temperature °C
- Plug type
- Charging status
- Speed category
- ETA to full
- Stable charging indicator

Add charts:
- Battery level over time
- Current over time
- Voltage over time
- Power over time
- Temperature over time

Sampling:
- Default every 30 seconds
- User can choose 15s, 30s, 60s in Settings
- Save snapshots while charging
- Save snapshots while discharging if discharge monitor is enabled

Charger strength / power detection:
Show actual power accepted by phone.

Calculate:
powerW = voltageV * abs(currentMa) / 1000

Display:
- Current charging power
- Peak charging power
- Average charging power
- Estimated charger class
- Actual input power
- Charger performance score

Important:
Do not claim the physical charger wattage as exact.
Label it as:
- Actual power accepted by phone
- Estimated charger capability
- Peak accepted power

Speed category:
- Very Slow: below 5W
- Slow: 5W to 9.9W
- Standard: 10W to 17.9W
- Fast: 18W to 29.9W
- Super Fast: 30W to 44.9W
- Ultra Fast: 45W to 64.9W
- Extreme Fast: 65W+

Charging session start:
Save:
- start time
- start battery %
- start voltage
- start current
- start temperature
- start power
- plug type
- battery health
- battery technology

While charging:
- record snapshots
- track min current
- max current
- average current
- min voltage
- max voltage
- average voltage
- average power
- peak power
- average temperature
- peak temperature
- battery level changes
- time reaching 80%, 90%, 100%

When battery reaches 100%:
- save full reached time
- continue tracking plugged-after-full duration

When unplugged:
Save:
- end time
- end battery %
- end voltage
- end current
- end temperature
- end power
- plugged duration
- active charging duration
- plugged after full duration
- gained %
- estimated gained mAh
- speed category
- end reason = Unplugged

Charging History screen:
List sessions with:
- Date
- Start time
- End time
- Battery before → after
- Battery gained %
- Duration
- Plug type
- Speed badge
- Average power
- Peak power
- Peak temperature
- Overcharge duration if any

Filters:
- Today
- Yesterday
- This week
- Last week
- This month
- Last month
- All
- Very Slow
- Slow
- Standard
- Fast
- Super Fast
- Ultra Fast
- Extreme Fast
- Newest first
- Oldest first

Session Details screen:
Show:
- Start time
- End time
- Date
- Battery level before → after
- Battery gained
- Charging type
- Speed category
- Peak current
- Peak power
- Peak temperature
- End reason

Sections:
Overview:
- Plugged duration
- Active charging duration
- Plugged after full
- Battery level
- End reason

Electric current:
- Start current
- End current
- Lowest current
- Highest current
- Average current

Voltage:
- Start voltage
- End voltage
- Lowest voltage
- Highest voltage
- Average voltage

Power:
- Start power
- End power
- Average power
- Peak power

Temperature:
- Start temp
- End temp
- Average temp
- Peak temp

Charts:
- Battery %
- Current
- Voltage
- Power
- Temperature

Battery Health screen:
Show:
- Health status
- Estimated health score
- Estimated capacity
- Design/original capacity if available
- Estimated charge cycles
- Estimated battery wear
- Fast charging usage %
- Normal charging usage %
- Average charging temperature
- Highest recorded temperature
- Battery technology

Health score:
- 95–100 Excellent
- 80–94 Good
- 60–79 Fair
- Below 60 Poor

Important:
- Do not fake exact battery health
- If exact value is unavailable, clearly show “Estimated”
- If unsupported, show “Not supported”

Daily Analytics screen:
Show:
- Calendar view
- Battery graph per selected day
- Charging sessions that day
- Discharging periods
- Total charged %
- Total discharged %
- Number of charging sessions
- Highest temperature
- Highest power
- Fastest charge
- Longest charge
- Total charging time
- Average charging speed

Discharge Monitor:
When not charging, show:
- Discharging current
- Drain per hour
- Estimated backup time
- Current power usage
- Voltage
- Temperature
- Battery %
- Remaining time

Smart Insights:
Generate locally only:
- Average charging time
- Average charging temperature
- Most common charging hour
- Average battery before charging
- Average battery after charging
- Fast charging frequency
- Time spent plugged after 100%
- Battery below 15% frequency
- Weekly comparison
- Monthly comparison

Example insights:
- You usually charge around 8:00 PM.
- Your average charging temperature is 34.8°C.
- You stayed plugged after full 6 times this month.
- Your peak accepted charging power is 43.6W.
- Your phone accepts Ultra Fast charging with this charger.

Notifications:
Use local notifications only.

Notify:
- Charging started
- Charging stopped
- Battery reached 80%
- Battery reached 90%
- Battery reached 100%
- Temperature above 40°C
- Slow charging detected
- Fast charging detected
- Stayed plugged after full too long
- Battery below 20%

Settings must allow enabling/disabling each notification.

Settings screen:
- Theme: Dark / Light / System
- Temperature unit: Celsius / Fahrenheit
- Sampling interval: 15s / 30s / 60s
- Enable background tracking
- Disable battery optimization guide
- Notification settings
- Battery full alert level: 80 / 90 / 100
- Export CSV
- Storage Management
- About app

Storage Management / Clear Data screen:
Show storage summary:
- Database size
- Number of charging sessions
- Number of snapshots
- Number of daily statistics
- Oldest record
- Newest record

Clear options:
1. Delete everything
2. Delete by month
3. Delete by year
4. Delete custom date range
5. Delete last month and older
6. Keep last 1 month
7. Keep last 3 months
8. Keep last 6 months
9. Keep last 12 months
10. Delete snapshots only
11. Delete daily statistics only
12. Auto cleanup

Delete by month:
- Show checklist of months with year
- Example:
  - January 2025
  - February 2025
  - March 2025
- User can tick multiple months
- Delete selected months only

Delete last month and older:
- Keep current month
- Delete all older months

Keep last X months:
- Keep selected recent months
- Delete everything older

Before delete:
Show preview:
- Sessions to delete
- Snapshots to delete
- Daily stats to delete
- Estimated space freed

Require confirmation before deleting.

Add undo snackbar if feasible.

Export CSV:
Include:
- session id
- start time
- end time
- start level
- end level
- gained %
- gained mAh
- plug type
- speed category
- avg power
- peak power
- avg current
- peak current
- avg voltage
- peak voltage
- avg temp
- peak temp
- duration
- plugged after full
- end reason

SQLite tables:

charging_sessions:
- id INTEGER PRIMARY KEY AUTOINCREMENT
- start_time TEXT
- end_time TEXT
- start_level INTEGER
- end_level INTEGER
- gained_percent INTEGER
- gained_mah REAL
- plug_type TEXT
- speed_category TEXT
- charger_class TEXT
- actual_peak_accepted_power_w REAL
- actual_avg_accepted_power_w REAL
- start_current_ma REAL
- end_current_ma REAL
- min_current_ma REAL
- max_current_ma REAL
- avg_current_ma REAL
- start_voltage_v REAL
- end_voltage_v REAL
- min_voltage_v REAL
- max_voltage_v REAL
- avg_voltage_v REAL
- start_temp_c REAL
- end_temp_c REAL
- avg_temp_c REAL
- peak_temp_c REAL
- start_power_w REAL
- end_power_w REAL
- avg_power_w REAL
- peak_power_w REAL
- plugged_duration_seconds INTEGER
- active_charging_duration_seconds INTEGER
- plugged_after_full_seconds INTEGER
- reached_80_time TEXT
- reached_90_time TEXT
- full_reached_time TEXT
- end_reason TEXT
- battery_health TEXT
- battery_technology TEXT
- created_at TEXT

battery_snapshots:
- id INTEGER PRIMARY KEY AUTOINCREMENT
- session_id INTEGER NULL
- timestamp TEXT
- battery_level INTEGER
- status TEXT
- plug_type TEXT
- current_ma REAL
- voltage_v REAL
- power_w REAL
- temperature_c REAL
- health TEXT
- technology TEXT

daily_statistics:
- id INTEGER PRIMARY KEY AUTOINCREMENT
- date TEXT
- total_charged_percent INTEGER
- total_discharged_percent INTEGER
- charging_session_count INTEGER
- total_charging_seconds INTEGER
- peak_power_w REAL
- peak_temperature_c REAL
- avg_temperature_c REAL

settings:
- key TEXT PRIMARY KEY
- value TEXT

Kotlin platform channel:

Method: getBatteryInfo

Return:
- level
- scale
- percent
- status
- isCharging
- plugType
- health
- temperatureC
- voltageV
- currentNowMa
- currentAverageMa
- chargeCounterMah
- capacityMah
- technology
- deviceModel
- androidVersion

Method: startBatteryMonitoring:
- Register receiver
- Start sending battery events through EventChannel

Method: stopBatteryMonitoring:
- Unregister receiver

Events:
- batteryChanged
- powerConnected
- powerDisconnected

Permissions:
Use only necessary:
- POST_NOTIFICATIONS for Android 13+
- FOREGROUND_SERVICE if used
- RECEIVE_BOOT_COMPLETED only if needed
- REQUEST_IGNORE_BATTERY_OPTIMIZATIONS only if needed

Do not request INTERNET permission.

Reliability:
- Must not crash if value unsupported
- Show “--” or “Not supported”
- Handle nulls safely
- Handle negative current values
- Avoid division by zero
- Handle OEM battery optimization limitations
- Keep background work lightweight
- Optimize for low battery usage

Home screen widgets:
Create optional Android home screen widgets if possible:
Small widget:
- Battery %
- Charging status
- Power W

Medium widget:
- Battery %
- Power W
- Temperature
- ETA

Large widget:
- Battery %
- Charging status
- Current
- Voltage
- Power
- Temperature

No lock screen widget required.

Project structure:

lib/
  main.dart
  app.dart
  core/
    constants/
    theme/
    utils/
  data/
    database/
    models/
    repositories/
    services/
  features/
    dashboard/
    live_monitor/
    history/
    session_details/
    health/
    analytics/
    settings/
    storage_management/
  widgets/

android/app/src/main/kotlin/com/voltvault/app/
  MainActivity.kt
  BatteryPlugin.kt
  BatteryMonitorService.kt

Required screens:
- SplashScreen
- DashboardScreen
- LiveMonitorScreen
- ChargingHistoryScreen
- ChargingSessionDetailsScreen
- BatteryHealthScreen
- AnalyticsScreen
- SettingsScreen
- StorageManagementScreen

Build requirements:
These must work:
flutter pub get
flutter run
flutter build apk --release

APK output:
build/app/outputs/flutter-apk/app-release.apk

Final notes after coding:
Explain:
- How to run
- How to build APK
- Which battery values are device-dependent
- Which values are estimated
- That all data is local only
- That exact charger wattage cannot be guaranteed; app shows actual power accepted by phone