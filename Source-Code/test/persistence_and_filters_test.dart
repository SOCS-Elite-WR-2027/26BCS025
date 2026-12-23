import 'package:campus_place/models/application_record.dart';
import 'package:campus_place/models/eligibility_rule.dart';
import 'package:campus_place/models/recruitment_round.dart';
import 'package:campus_place/models/reminder_config.dart';
import 'package:campus_place/models/student_profile.dart';
import 'package:campus_place/repositories/database_helper.dart';
import 'package:campus_place/services/content_guard.dart';
import 'package:campus_place/services/notification_service.dart';
import 'package:campus_place/services/url_validator.dart';
import 'package:campus_place/state/campus_place_controller.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';

void main() {
  sqfliteFfiInit();

  Future<CampusPlaceController> createController(DateTime now) async {
    final dbHelper = DatabaseHelper(
      factory: databaseFactoryFfi,
      customPath: inMemoryDatabasePath,
    );
    final controller = CampusPlaceController(
      dbHelper: dbHelper,
      notificationService: NotificationService(),
    );
    await controller.initialize(now: now);
    return controller;
  }

  test('prevents duplicate applications and records status history', () async {
    final now = DateTime(2026, 12, 21, 10, 0);
    final c = await createController(now);

    final first = await c.updateApplicationStatus(
      driveId: 'sample-drive-01',
      status: ApplicationStatus.applied,
      now: now,
    );
    final second = await c.updateApplicationStatus(
      driveId: 'sample-drive-01',
      status: ApplicationStatus.shortlisted,
      now: now.add(const Duration(hours: 2)),
    );

    expect(c.applications.length, 1);
    expect(first?.id, second?.id);
    expect(c.applications.first.status, ApplicationStatus.shortlisted);
    expect(c.applications.first.history.length, 2);
  });

  test('preserves reschedule history and updates linked reminders', () async {
    final now = DateTime(2026, 12, 21, 10, 0);
    final c = await createController(now);
    final app = await c.updateApplicationStatus(
      driveId: 'sample-drive-01',
      status: ApplicationStatus.interviewing,
      now: now,
    );
    await c.addRound(
      applicationId: app!.id,
      roundType: RoundType.technical,
      title: 'Technical Round 1',
      scheduledAt: now.add(const Duration(days: 2)),
      venueOrLink: 'Room 101',
    );

    final round = c.rounds.first;
    await c.scheduleOrUpdateReminder(
      targetType: ReminderTargetType.round,
      targetId: round.id,
      title: 'Tech Round',
      scheduledAt: round.scheduledAt,
    );

    final newDate = now.add(const Duration(days: 4));
    await c.rescheduleRound(
      existing: round,
      newScheduledAt: newDate,
      reason: 'Panel rescheduled',
      now: now.add(const Duration(hours: 1)),
    );

    expect(c.rounds.first.scheduledAt, newDate);
    expect(c.rounds.first.rescheduleHistory.length, 1);
    expect(c.reminders.first.scheduledAt, newDate);
  });

  test('filters exclude expired drives unless archive enabled', () async {
    final now = DateTime(2026, 12, 21, 10, 0);
    final c = await createController(now);
    await c.saveProfile(
      StudentProfile(
        degree: 'B.Tech',
        department: 'CSE',
        graduationYear: 2027,
        cgpa: 8.5,
        backlogs: 0,
        updatedAt: now,
      ),
    );

    expect(
      c.filteredDrives(now: now).any((d) => d.id == 'sample-drive-05'),
      isFalse,
    );

    c.setShowArchivedDrives(true);
    expect(
      c.filteredDrives(now: now).any((d) => d.id == 'sample-drive-05'),
      isTrue,
    );

    c.setDriveSearchQuery('northstar');
    c.setEligibilityFilter(EligibilityStatus.eligible);
    final filtered = c.filteredDrives(now: now);
    expect(filtered.length, 1);
    expect(filtered.first.id, 'sample-drive-01');
  });

  test('ContentGuard blocks PII and confidential terms, UrlValidator checks http/https', () {
    expect(
      ContentGuard.validateSubmission('Reach me at test@example.com'),
      isNotNull,
    );
    expect(
      ContentGuard.validateSubmission('Call 9876543210 for notes'),
      isNotNull,
    );
    expect(
      ContentGuard.validateSubmission('Shared internal question bank NDA'),
      isNotNull,
    );
    expect(
      ContentGuard.validateSubmission('Focused on trees and SQL joins.'),
      isNull,
    );
    expect(UrlValidator.parseSafeHttpUri('javascript:alert(1)'), isNull);
    expect(UrlValidator.parseSafeHttpUri('https://example.com/apply'), isNotNull);
  });
}
