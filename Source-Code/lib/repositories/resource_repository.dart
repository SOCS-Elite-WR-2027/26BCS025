import 'package:sqflite/sqflite.dart';

import '../models/prep_note.dart';
import '../models/senior_experience.dart';
import '../services/seed_data_service.dart';
import 'database_helper.dart';

/// SQLite repository for senior interview experiences and preparation notes.
class ResourceRepository {
  ResourceRepository(this._dbHelper);

  final DatabaseHelper _dbHelper;

  Future<List<SeniorExperience>> fetchExperiences({DateTime? now}) async {
    final db = await _dbHelper.database;
    var rows = await db.query(
      'senior_experiences',
      orderBy: 'created_at DESC',
    );
    if (rows.isEmpty) {
      final seeds = SeedDataService.sampleExperiences(now ?? DateTime.now());
      await db.transaction((txn) async {
        for (final exp in seeds) {
          await txn.insert(
            'senior_experiences',
            exp.toMap(),
            conflictAlgorithm: ConflictAlgorithm.ignore,
          );
        }
      });
      rows = await db.query('senior_experiences', orderBy: 'created_at DESC');
    }
    return rows.map(SeniorExperience.fromMap).toList();
  }

  Future<void> addExperience(SeniorExperience experience) async {
    final db = await _dbHelper.database;
    await db.insert(
      'senior_experiences',
      experience.toMap(),
      conflictAlgorithm: ConflictAlgorithm.replace,
    );
  }

  Future<List<PrepNote>> fetchPrepNotes({DateTime? now}) async {
    final db = await _dbHelper.database;
    var rows = await db.query('prep_notes', orderBy: 'updated_at DESC');
    if (rows.isEmpty) {
      final seeds = SeedDataService.samplePrepNotes(now ?? DateTime.now());
      await db.transaction((txn) async {
        for (final note in seeds) {
          await txn.insert(
            'prep_notes',
            note.toMap(),
            conflictAlgorithm: ConflictAlgorithm.ignore,
          );
        }
      });
      rows = await db.query('prep_notes', orderBy: 'updated_at DESC');
    }
    return rows.map(PrepNote.fromMap).toList();
  }

  Future<void> upsertPrepNote(PrepNote note) async {
    final db = await _dbHelper.database;
    await db.insert(
      'prep_notes',
      note.toMap(),
      conflictAlgorithm: ConflictAlgorithm.replace,
    );
  }
}
