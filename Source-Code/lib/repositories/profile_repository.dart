import 'package:sqflite/sqflite.dart';

import '../models/student_profile.dart';
import 'database_helper.dart';

/// SQLite repository for the student's optional local academic profile.
class ProfileRepository {
  ProfileRepository(this._dbHelper);

  final DatabaseHelper _dbHelper;

  Future<StudentProfile?> fetchProfile() async {
    final db = await _dbHelper.database;
    final rows = await db.query(
      'student_profile',
      where: 'id = ?',
      whereArgs: ['default'],
      limit: 1,
    );
    if (rows.isEmpty) return null;
    return StudentProfile.fromMap(rows.first);
  }

  Future<void> saveProfile(StudentProfile profile) async {
    final db = await _dbHelper.database;
    await db.insert(
      'student_profile',
      profile.toMap(),
      conflictAlgorithm: ConflictAlgorithm.replace,
    );
  }

  Future<void> deleteProfile() async {
    final db = await _dbHelper.database;
    await db.delete(
      'student_profile',
      where: 'id = ?',
      whereArgs: ['default'],
    );
  }
}
