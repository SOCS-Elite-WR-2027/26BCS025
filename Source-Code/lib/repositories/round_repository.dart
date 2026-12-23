import 'package:sqflite/sqflite.dart';

import '../models/recruitment_round.dart';
import 'database_helper.dart';

/// SQLite repository for recruitment rounds and reschedule history.
class RoundRepository {
  RoundRepository(this._dbHelper);

  final DatabaseHelper _dbHelper;

  Future<List<RecruitmentRound>> fetchAll() async {
    final db = await _dbHelper.database;
    final roundRows = await db.query(
      'recruitment_rounds',
      orderBy: 'scheduled_at ASC',
    );
    if (roundRows.isEmpty) return const [];

    final rescheduleRows = await db.query(
      'round_reschedule_history',
      orderBy: 'rescheduled_at ASC, id ASC',
    );
    final byRound = <String, List<RoundRescheduleEntry>>{};
    for (final row in rescheduleRows) {
      final roundId = row['round_id'] as String;
      byRound.putIfAbsent(roundId, () => []).add(RoundRescheduleEntry.fromMap(row));
    }

    return roundRows.map((row) {
      final id = row['id'] as String;
      return RecruitmentRound.fromMap(
        row,
        rescheduleHistory: byRound[id] ?? const [],
      );
    }).toList();
  }

  Future<void> insertRound(RecruitmentRound round) async {
    final db = await _dbHelper.database;
    await db.insert(
      'recruitment_rounds',
      round.toMap(),
      conflictAlgorithm: ConflictAlgorithm.replace,
    );
  }

  Future<RecruitmentRound> updateRound(RecruitmentRound round) async {
    final db = await _dbHelper.database;
    await db.update(
      'recruitment_rounds',
      round.toMap(),
      where: 'id = ?',
      whereArgs: [round.id],
    );
    return round;
  }

  /// Updates a round's schedule while appending an immutable reschedule entry.
  Future<RecruitmentRound> rescheduleRound({
    required RecruitmentRound existing,
    required DateTime newScheduledAt,
    String? venueOrLink,
    String? reason,
    DateTime? now,
  }) async {
    final timestamp = now ?? DateTime.now();
    final entry = RoundRescheduleEntry(
      previousAt: existing.scheduledAt,
      newAt: newScheduledAt,
      rescheduledAt: timestamp,
      reason: reason,
    );
    final updated = existing.copyWith(
      scheduledAt: newScheduledAt,
      venueOrLink: venueOrLink ?? existing.venueOrLink,
      rescheduleHistory: [...existing.rescheduleHistory, entry],
    );

    final db = await _dbHelper.database;
    await db.transaction((txn) async {
      await txn.update(
        'recruitment_rounds',
        updated.toMap(),
        where: 'id = ?',
        whereArgs: [existing.id],
      );
      await txn.insert('round_reschedule_history', entry.toMap(existing.id));
    });
    return updated;
  }

  Future<void> deleteRound(String id) async {
    final db = await _dbHelper.database;
    await db.delete('recruitment_rounds', where: 'id = ?', whereArgs: [id]);
  }
}
