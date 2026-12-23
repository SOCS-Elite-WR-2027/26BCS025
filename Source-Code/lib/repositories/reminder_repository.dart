import 'package:sqflite/sqflite.dart';

import '../models/reminder_config.dart';
import 'database_helper.dart';

/// SQLite repository for local deadline, drive, and round reminders.
class ReminderRepository {
  ReminderRepository(this._dbHelper);

  final DatabaseHelper _dbHelper;

  Future<List<ReminderConfig>> fetchAll() async {
    final db = await _dbHelper.database;
    final rows = await db.query('reminders', orderBy: 'scheduled_at ASC');
    return rows.map(ReminderConfig.fromMap).toList();
  }

  Future<void> upsert(ReminderConfig reminder) async {
    final db = await _dbHelper.database;
    await db.insert(
      'reminders',
      reminder.toMap(),
      conflictAlgorithm: ConflictAlgorithm.replace,
    );
  }

  Future<void> deleteByTarget({
    required ReminderTargetType targetType,
    required String targetId,
  }) async {
    final db = await _dbHelper.database;
    await db.delete(
      'reminders',
      where: 'target_type = ? AND target_id = ?',
      whereArgs: [targetType.name, targetId],
    );
  }

  Future<void> deleteById(String id) async {
    final db = await _dbHelper.database;
    await db.delete('reminders', where: 'id = ?', whereArgs: [id]);
  }
}
