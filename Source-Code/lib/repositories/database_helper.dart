import 'package:path/path.dart' as p;
import 'package:sqflite/sqflite.dart';

/// Central SQLite coordinator with schema creation, migrations, and cleanup.
class DatabaseHelper {
  DatabaseHelper({
    DatabaseFactory? factory,
    String? customPath,
  })  : _factory = factory ?? databaseFactory,
        _customPath = customPath;

  static const String databaseName = 'campus_place.db';
  static const int databaseVersion = 1;

  final DatabaseFactory _factory;
  final String? _customPath;
  Database? _db;

  Future<Database> get database async {
    if (_db != null && _db!.isOpen) return _db!;
    final dbPath = _customPath ??
        p.join(await _factory.getDatabasesPath(), databaseName);
    _db = await _factory.openDatabase(
      dbPath,
      options: OpenDatabaseOptions(
        version: databaseVersion,
        onConfigure: (db) async {
          await db.execute('PRAGMA foreign_keys = ON');
        },
        onCreate: _onCreate,
        onUpgrade: _onUpgrade,
      ),
    );
    return _db!;
  }

  Future<void> initialize() async {
    final db = await database;
    await db.execute('''
      CREATE TABLE IF NOT EXISTS app_settings (
        key TEXT PRIMARY KEY,
        value TEXT NOT NULL
      )
    ''');
  }

  /// Reads a small local preference without adding another native dependency.
  Future<String?> getSetting(String key) async {
    final db = await database;
    final rows = await db.query(
      'app_settings',
      columns: ['value'],
      where: 'key = ?',
      whereArgs: [key],
      limit: 1,
    );
    if (rows.isEmpty) return null;
    return rows.first['value'] as String?;
  }

  Future<void> setSetting(String key, String value) async {
    final db = await database;
    await db.insert(
      'app_settings',
      {'key': key, 'value': value},
      conflictAlgorithm: ConflictAlgorithm.replace,
    );
  }

  Future<void> _onCreate(Database db, int version) async {
    await db.execute('''
      CREATE TABLE student_profile (
        id TEXT PRIMARY KEY,
        degree TEXT,
        department TEXT,
        graduation_year INTEGER,
        cgpa REAL,
        percentage REAL,
        backlogs INTEGER,
        updated_at TEXT NOT NULL
      )
    ''');

    await db.execute('''
      CREATE TABLE drives (
        id TEXT PRIMARY KEY,
        company_id TEXT NOT NULL,
        company_name TEXT NOT NULL,
        role TEXT NOT NULL,
        location TEXT NOT NULL,
        package_summary TEXT NOT NULL,
        application_url TEXT,
        deadline_at TEXT NOT NULL,
        drive_at TEXT NOT NULL,
        venue TEXT NOT NULL,
        source_type TEXT NOT NULL,
        verified_at TEXT,
        is_archived INTEGER NOT NULL DEFAULT 0,
        eligibility_rule_json TEXT NOT NULL,
        planned_rounds_json TEXT NOT NULL
      )
    ''');
    await db.execute(
      'CREATE INDEX idx_drives_deadline ON drives(deadline_at, drive_at)',
    );

    await db.execute('''
      CREATE TABLE applications (
        id TEXT PRIMARY KEY,
        drive_id TEXT NOT NULL UNIQUE,
        status TEXT NOT NULL,
        is_saved INTEGER NOT NULL DEFAULT 1,
        is_self_reported INTEGER NOT NULL DEFAULT 1,
        updated_at TEXT NOT NULL,
        FOREIGN KEY (drive_id) REFERENCES drives(id) ON DELETE CASCADE
      )
    ''');

    await db.execute('''
      CREATE TABLE application_status_history (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        application_id TEXT NOT NULL,
        status TEXT NOT NULL,
        changed_at TEXT NOT NULL,
        note TEXT,
        FOREIGN KEY (application_id) REFERENCES applications(id) ON DELETE CASCADE
      )
    ''');
    await db.execute(
      'CREATE INDEX idx_app_history_app ON application_status_history(application_id, changed_at)',
    );

    await db.execute('''
      CREATE TABLE recruitment_rounds (
        id TEXT PRIMARY KEY,
        application_id TEXT NOT NULL,
        round_type TEXT NOT NULL,
        title TEXT NOT NULL,
        scheduled_at TEXT NOT NULL,
        venue_or_link TEXT NOT NULL,
        is_completed INTEGER NOT NULL DEFAULT 0,
        result TEXT NOT NULL,
        FOREIGN KEY (application_id) REFERENCES applications(id) ON DELETE CASCADE
      )
    ''');
    await db.execute(
      'CREATE INDEX idx_rounds_app ON recruitment_rounds(application_id, scheduled_at)',
    );

    await db.execute('''
      CREATE TABLE round_reschedule_history (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        round_id TEXT NOT NULL,
        previous_at TEXT NOT NULL,
        new_at TEXT NOT NULL,
        rescheduled_at TEXT NOT NULL,
        reason TEXT,
        FOREIGN KEY (round_id) REFERENCES recruitment_rounds(id) ON DELETE CASCADE
      )
    ''');

    await db.execute('''
      CREATE TABLE reminders (
        id TEXT PRIMARY KEY,
        target_type TEXT NOT NULL,
        target_id TEXT NOT NULL,
        title TEXT NOT NULL,
        scheduled_at TEXT NOT NULL,
        lead_minutes INTEGER NOT NULL,
        is_enabled INTEGER NOT NULL DEFAULT 1,
        notification_id INTEGER NOT NULL UNIQUE
      )
    ''');
    await db.execute(
      'CREATE INDEX idx_reminders_target ON reminders(target_type, target_id)',
    );

    await db.execute('''
      CREATE TABLE senior_experiences (
        id TEXT PRIMARY KEY,
        company_name TEXT NOT NULL,
        role TEXT NOT NULL,
        year INTEGER NOT NULL,
        round_name TEXT NOT NULL,
        summary TEXT NOT NULL,
        preparation_tips TEXT NOT NULL,
        author_name TEXT,
        author_consent INTEGER NOT NULL DEFAULT 0,
        source_type TEXT NOT NULL,
        created_at TEXT NOT NULL
      )
    ''');

    await db.execute('''
      CREATE TABLE prep_notes (
        id TEXT PRIMARY KEY,
        company_name TEXT,
        category TEXT NOT NULL,
        title TEXT NOT NULL,
        content TEXT NOT NULL,
        source_type TEXT NOT NULL,
        is_bookmarked INTEGER NOT NULL DEFAULT 0,
        is_read INTEGER NOT NULL DEFAULT 0,
        private_note TEXT NOT NULL DEFAULT '',
        updated_at TEXT NOT NULL
      )
    ''');

    await db.execute('''
      CREATE TABLE IF NOT EXISTS app_settings (
        key TEXT PRIMARY KEY,
        value TEXT NOT NULL
      )
    ''');
  }

  Future<void> _onUpgrade(Database db, int oldVersion, int newVersion) async {
    // Migration hook reserved for schema v2+ upgrades while preserving valid data.
    if (oldVersion < 1) {
      await _onCreate(db, newVersion);
    }
  }

  Future<void> deleteAllLocalData() async {
    final db = await database;
    await db.transaction((txn) async {
      await txn.delete('round_reschedule_history');
      await txn.delete('recruitment_rounds');
      await txn.delete('application_status_history');
      await txn.delete('applications');
      await txn.delete('reminders');
      await txn.delete('student_profile');
      await txn.delete('senior_experiences');
      await txn.delete('prep_notes');
      await txn.delete('drives');
    });
  }

  Future<void> close() async {
    if (_db != null && _db!.isOpen) {
      await _db!.close();
      _db = null;
    }
  }
}
