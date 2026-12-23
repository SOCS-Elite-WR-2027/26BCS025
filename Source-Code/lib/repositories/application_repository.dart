import 'package:sqflite/sqflite.dart';

import '../models/application_record.dart';
import 'database_helper.dart';

/// SQLite repository for saved drives and self-reported application records.
class ApplicationRepository {
  ApplicationRepository(this._dbHelper);

  final DatabaseHelper _dbHelper;

  Future<List<ApplicationRecord>> fetchAll() async {
    final db = await _dbHelper.database;
    final appRows = await db.query('applications', orderBy: 'updated_at DESC');
    if (appRows.isEmpty) return const [];

    final historyRows = await db.query(
      'application_status_history',
      orderBy: 'changed_at ASC, id ASC',
    );
    final historyByApp = <String, List<StatusHistoryEntry>>{};
    for (final row in historyRows) {
      final appId = row['application_id'] as String;
      historyByApp.putIfAbsent(appId, () => []).add(StatusHistoryEntry.fromMap(row));
    }

    return appRows.map((row) {
      final id = row['id'] as String;
      return ApplicationRecord.fromMap(
        row,
        history: historyByApp[id] ?? const [],
      );
    }).toList();
  }

  Future<ApplicationRecord?> fetchByDriveId(String driveId) async {
    final db = await _dbHelper.database;
    final rows = await db.query(
      'applications',
      where: 'drive_id = ?',
      whereArgs: [driveId],
      limit: 1,
    );
    if (rows.isEmpty) return null;
    final id = rows.first['id'] as String;
    final historyRows = await db.query(
      'application_status_history',
      where: 'application_id = ?',
      whereArgs: [id],
      orderBy: 'changed_at ASC, id ASC',
    );
    return ApplicationRecord.fromMap(
      rows.first,
      history: historyRows.map(StatusHistoryEntry.fromMap).toList(),
    );
  }

  /// Creates or updates a single application per drive (preventing duplicates).
  Future<ApplicationRecord> upsertStatus({
    required String driveId,
    required ApplicationStatus status,
    bool isSaved = true,
    String? note,
    DateTime? now,
  }) async {
    final timestamp = now ?? DateTime.now();
    final db = await _dbHelper.database;
    final existing = await fetchByDriveId(driveId);

    if (existing == null) {
      final id = 'app-$driveId';
      final entry = StatusHistoryEntry(
        status: status,
        changedAt: timestamp,
        note: note ?? 'Initial self-reported tracking entry',
      );
      final record = ApplicationRecord(
        id: id,
        driveId: driveId,
        status: status,
        isSaved: isSaved,
        isSelfReported: true,
        updatedAt: timestamp,
        history: [entry],
      );
      await db.transaction((txn) async {
        await txn.insert(
          'applications',
          record.toMap(),
          conflictAlgorithm: ConflictAlgorithm.abort,
        );
        await txn.insert('application_status_history', entry.toMap(id));
      });
      return record;
    }

    final shouldAppendHistory = existing.status != status || note != null;
    final updatedHistory = List<StatusHistoryEntry>.from(existing.history);
    StatusHistoryEntry? newEntry;
    if (shouldAppendHistory) {
      newEntry = StatusHistoryEntry(
        status: status,
        changedAt: timestamp,
        note: note,
      );
      updatedHistory.add(newEntry);
    }

    final updated = existing.copyWith(
      status: status,
      isSaved: isSaved,
      updatedAt: timestamp,
      history: updatedHistory,
    );

    await db.transaction((txn) async {
      await txn.update(
        'applications',
        updated.toMap(),
        where: 'id = ?',
        whereArgs: [existing.id],
      );
      if (newEntry != null) {
        await txn.insert(
          'application_status_history',
          newEntry.toMap(existing.id),
        );
      }
    });
    return updated;
  }

  Future<void> deleteById(String id) async {
    final db = await _dbHelper.database;
    await db.delete('applications', where: 'id = ?', whereArgs: [id]);
  }
}
