import 'package:sqflite/sqflite.dart';

import '../models/placement_drive.dart';
import '../services/seed_data_service.dart';
import 'database_helper.dart';

/// SQLite repository for offline placement drive records.
class DriveRepository {
  DriveRepository(this._dbHelper);

  final DatabaseHelper _dbHelper;

  Future<List<PlacementDrive>> fetchAll({DateTime? now}) async {
    final db = await _dbHelper.database;
    var rows = await db.query('drives', orderBy: 'deadline_at ASC');
    if (rows.isEmpty) {
      final seeds = SeedDataService.sampleDrives(now ?? DateTime.now());
      await db.transaction((txn) async {
        for (final drive in seeds) {
          await txn.insert(
            'drives',
            drive.toMap(),
            conflictAlgorithm: ConflictAlgorithm.ignore,
          );
        }
      });
      rows = await db.query('drives', orderBy: 'deadline_at ASC');
    }
    return rows.map(PlacementDrive.fromMap).toList();
  }

  Future<void> upsert(PlacementDrive drive) async {
    final db = await _dbHelper.database;
    await db.insert(
      'drives',
      drive.toMap(),
      conflictAlgorithm: ConflictAlgorithm.replace,
    );
  }
}
