import 'package:path/path.dart' as p;
import 'package:sqflite/sqflite.dart';

class AppDatabase {
  AppDatabase._();
  static final AppDatabase instance = AppDatabase._();
  Database? _db;

  Future<Database> get database async {
    if (_db != null) return _db!;
    final path = p.join(await getDatabasesPath(), 'volt_vault.db');
    _db = await openDatabase(path, version: 1, onCreate: _create);
    return _db!;
  }

  Future<String> get databasePath async =>
      p.join(await getDatabasesPath(), 'volt_vault.db');

  Future<void> _create(Database db, int version) async {
    await db.execute('''
CREATE TABLE charging_sessions (
  id INTEGER PRIMARY KEY AUTOINCREMENT,
  start_time TEXT,
  end_time TEXT,
  start_level INTEGER,
  end_level INTEGER,
  gained_percent INTEGER,
  gained_mah REAL,
  plug_type TEXT,
  speed_category TEXT,
  charger_class TEXT,
  actual_peak_accepted_power_w REAL,
  actual_avg_accepted_power_w REAL,
  start_current_ma REAL,
  end_current_ma REAL,
  min_current_ma REAL,
  max_current_ma REAL,
  avg_current_ma REAL,
  start_voltage_v REAL,
  end_voltage_v REAL,
  min_voltage_v REAL,
  max_voltage_v REAL,
  avg_voltage_v REAL,
  start_temp_c REAL,
  end_temp_c REAL,
  avg_temp_c REAL,
  peak_temp_c REAL,
  start_power_w REAL,
  end_power_w REAL,
  avg_power_w REAL,
  peak_power_w REAL,
  plugged_duration_seconds INTEGER,
  active_charging_duration_seconds INTEGER,
  plugged_after_full_seconds INTEGER,
  reached_80_time TEXT,
  reached_90_time TEXT,
  full_reached_time TEXT,
  end_reason TEXT,
  battery_health TEXT,
  battery_technology TEXT,
  created_at TEXT
)
''');
    await db.execute('''
CREATE TABLE battery_snapshots (
  id INTEGER PRIMARY KEY AUTOINCREMENT,
  session_id INTEGER NULL,
  timestamp TEXT,
  battery_level INTEGER,
  status TEXT,
  plug_type TEXT,
  current_ma REAL,
  voltage_v REAL,
  power_w REAL,
  temperature_c REAL,
  health TEXT,
  technology TEXT
)
''');
    await db.execute('''
CREATE TABLE daily_statistics (
  id INTEGER PRIMARY KEY AUTOINCREMENT,
  date TEXT UNIQUE,
  total_charged_percent INTEGER,
  total_discharged_percent INTEGER,
  charging_session_count INTEGER,
  total_charging_seconds INTEGER,
  peak_power_w REAL,
  peak_temperature_c REAL,
  avg_temperature_c REAL
)
''');
    await db.execute(
      'CREATE TABLE settings (key TEXT PRIMARY KEY, value TEXT)',
    );
  }
}
