import 'package:flutter/foundation.dart';

import '../models/application_record.dart';
import '../models/eligibility_rule.dart';
import '../models/placement_drive.dart';
import '../models/prep_note.dart';
import '../models/recruitment_round.dart';
import '../models/reminder_config.dart';
import '../models/senior_experience.dart';
import '../models/student_profile.dart';
import '../repositories/application_repository.dart';
import '../repositories/database_helper.dart';
import '../repositories/drive_repository.dart';
import '../repositories/profile_repository.dart';
import '../repositories/reminder_repository.dart';
import '../repositories/resource_repository.dart';
import '../repositories/round_repository.dart';
import '../services/content_guard.dart';
import '../services/eligibility_engine.dart';
import '../services/notification_service.dart';

enum DriveSortMode {
  nearestDeadline('Nearest Deadline'),
  nearestDrive('Nearest Drive Date');

  const DriveSortMode(this.label);
  final String label;
}

enum UpcomingDateWindow {
  allUpcoming('All Upcoming'),
  next7Days('Next 7 Days'),
  next30Days('Next 30 Days');

  const UpcomingDateWindow(this.label);
  final String label;
}

/// Top-level ChangeNotifier state managing persistence, filters, and workflows.
class CampusPlaceController extends ChangeNotifier {
  CampusPlaceController({
    DatabaseHelper? dbHelper,
    DriveRepository? driveRepository,
    ProfileRepository? profileRepository,
    ApplicationRepository? applicationRepository,
    RoundRepository? roundRepository,
    ReminderRepository? reminderRepository,
    ResourceRepository? resourceRepository,
    EligibilityEngine? eligibilityEngine,
    NotificationService? notificationService,
  }) : _dbHelper = dbHelper ?? DatabaseHelper() {
    _driveRepository = driveRepository ?? DriveRepository(_dbHelper);
    _profileRepository = profileRepository ?? ProfileRepository(_dbHelper);
    _applicationRepository =
        applicationRepository ?? ApplicationRepository(_dbHelper);
    _roundRepository = roundRepository ?? RoundRepository(_dbHelper);
    _reminderRepository = reminderRepository ?? ReminderRepository(_dbHelper);
    _resourceRepository = resourceRepository ?? ResourceRepository(_dbHelper);
    _eligibilityEngine = eligibilityEngine ?? const EligibilityEngine();
    _notificationService = notificationService ?? NotificationService();
  }

  final DatabaseHelper _dbHelper;
  late final DriveRepository _driveRepository;
  late final ProfileRepository _profileRepository;
  late final ApplicationRepository _applicationRepository;
  late final RoundRepository _roundRepository;
  late final ReminderRepository _reminderRepository;
  late final ResourceRepository _resourceRepository;
  late final EligibilityEngine _eligibilityEngine;
  late final NotificationService _notificationService;

  int currentTabIndex = 0;

  // Drive discovery filters (preserved across navigation).
  String driveSearchQuery = '';
  String? selectedDepartment;
  EligibilityStatus? selectedEligibilityFilter;
  UpcomingDateWindow upcomingWindow = UpcomingDateWindow.allUpcoming;
  DriveSortMode driveSortMode = DriveSortMode.nearestDeadline;
  bool showArchivedDrives = false;

  // Preparation filters.
  String prepSearchQuery = '';
  bool showBookmarkedOnly = false;
  String? selectedPrepCategory;

  StudentProfile? profile;
  List<PlacementDrive> drives = const [];
  List<ApplicationRecord> applications = const [];
  List<RecruitmentRound> rounds = const [];
  List<ReminderConfig> reminders = const [];
  List<SeniorExperience> experiences = const [];
  List<PrepNote> prepNotes = const [];

  bool isLoading = false;
  bool notificationsAllowed = false;
  bool onboardingComplete = false;
  String? lastError;

  Future<void> initialize({DateTime? now}) async {
    isLoading = true;
    lastError = null;
    notifyListeners();
    try {
      await _dbHelper.initialize();
      final onboardingValue = await _dbHelper.getSetting('onboarding_complete');
      onboardingComplete = onboardingValue == 'true';
      await _notificationService.initialize();
      notificationsAllowed = await _notificationService.hasPermission();
      await _reloadAll(now: now);
    } catch (e) {
      lastError = 'Failed to load local records: $e';
    } finally {
      isLoading = false;
      notifyListeners();
    }
  }

  Future<void> _reloadAll({DateTime? now}) async {
    profile = await _profileRepository.fetchProfile();
    drives = await _driveRepository.fetchAll(now: now);
    applications = await _applicationRepository.fetchAll();
    rounds = await _roundRepository.fetchAll();
    reminders = await _reminderRepository.fetchAll();
    experiences = await _resourceRepository.fetchExperiences(now: now);
    prepNotes = await _resourceRepository.fetchPrepNotes(now: now);
  }

  void clearError() {
    lastError = null;
    notifyListeners();
  }

  /// Persists that the first-run onboarding has been presented.
  Future<void> completeOnboarding() async {
    onboardingComplete = true;
    try {
      await _dbHelper.setSetting('onboarding_complete', 'true');
    } catch (e) {
      lastError = 'Could not save onboarding preference: $e';
    }
    notifyListeners();
  }

  void setTab(int index) {
    if (currentTabIndex == index) return;
    currentTabIndex = index;
    notifyListeners();
  }

  void setDriveSearchQuery(String query) {
    driveSearchQuery = query;
    notifyListeners();
  }

  void setDepartmentFilter(String? department) {
    selectedDepartment =
        (department == null || department.trim().isEmpty) ? null : department;
    notifyListeners();
  }

  void setEligibilityFilter(EligibilityStatus? status) {
    selectedEligibilityFilter = status;
    notifyListeners();
  }

  void setUpcomingWindow(UpcomingDateWindow window) {
    upcomingWindow = window;
    notifyListeners();
  }

  void setDriveSortMode(DriveSortMode mode) {
    driveSortMode = mode;
    notifyListeners();
  }

  void setShowArchivedDrives(bool value) {
    showArchivedDrives = value;
    notifyListeners();
  }

  void resetDriveFilters() {
    driveSearchQuery = '';
    selectedDepartment = null;
    selectedEligibilityFilter = null;
    upcomingWindow = UpcomingDateWindow.allUpcoming;
    driveSortMode = DriveSortMode.nearestDeadline;
    showArchivedDrives = false;
    notifyListeners();
  }

  void setPrepSearchQuery(String query) {
    prepSearchQuery = query;
    notifyListeners();
  }

  void setShowBookmarkedOnly(bool value) {
    showBookmarkedOnly = value;
    notifyListeners();
  }

  void setSelectedPrepCategory(String? category) {
    selectedPrepCategory =
        (category == null || category.trim().isEmpty) ? null : category;
    notifyListeners();
  }

  EligibilityResult evaluateDrive(PlacementDrive drive) {
    return _eligibilityEngine.evaluate(
      profile: profile,
      rule: drive.eligibilityRule,
    );
  }

  List<String> availableDepartments() {
    final depts = <String>{};
    for (final d in drives) {
      depts.addAll(d.eligibilityRule.allowedDepartments);
    }
    final list = depts.toList()..sort();
    return list;
  }

  List<PlacementDrive> filteredDrives({DateTime? now}) {
    final reference = now ?? DateTime.now();
    final query = driveSearchQuery.trim().toLowerCase();

    final list = drives.where((drive) {
      final expired = drive.isArchived || drive.isExpiredAt(reference);
      if (!showArchivedDrives && expired) {
        return false;
      }

      if (query.isNotEmpty) {
        final matchesCompany = drive.companyName.toLowerCase().contains(query);
        final matchesRole = drive.role.toLowerCase().contains(query);
        if (!matchesCompany && !matchesRole) return false;
      }

      if (selectedDepartment != null) {
        final allowed = drive.eligibilityRule.allowedDepartments
            .map((d) => d.toLowerCase())
            .toList();
        if (allowed.isNotEmpty &&
            !allowed.contains(selectedDepartment!.toLowerCase())) {
          return false;
        }
      }

      if (selectedEligibilityFilter != null) {
        if (evaluateDrive(drive).status != selectedEligibilityFilter) {
          return false;
        }
      }

      if (!expired && upcomingWindow != UpcomingDateWindow.allUpcoming) {
        final days = upcomingWindow == UpcomingDateWindow.next7Days ? 7 : 30;
        final cutoff = reference.add(Duration(days: days));
        if (drive.deadlineAt.isAfter(cutoff) && drive.driveAt.isAfter(cutoff)) {
          return false;
        }
      }

      return true;
    }).toList();

    list.sort((a, b) {
      return switch (driveSortMode) {
        DriveSortMode.nearestDeadline => a.deadlineAt.compareTo(b.deadlineAt),
        DriveSortMode.nearestDrive => a.driveAt.compareTo(b.driveAt),
      };
    });

    return list;
  }

  List<PlacementDrive> approachingDeadlines({DateTime? now}) {
    final reference = now ?? DateTime.now();
    final cutoff = reference.add(const Duration(days: 7));
    final list = drives
        .where(
          (d) =>
              !d.isArchived &&
              !d.isExpiredAt(reference) &&
              !d.deadlineAt.isAfter(cutoff),
        )
        .toList()
      ..sort((a, b) => a.deadlineAt.compareTo(b.deadlineAt));
    return list;
  }

  ApplicationRecord? applicationForDrive(String driveId) {
    for (final app in applications) {
      if (app.driveId == driveId) return app;
    }
    return null;
  }

  PlacementDrive? driveById(String driveId) {
    for (final drive in drives) {
      if (drive.id == driveId) return drive;
    }
    return null;
  }

  List<RecruitmentRound> roundsForApplication(String applicationId) {
    return rounds.where((r) => r.applicationId == applicationId).toList()
      ..sort((a, b) => a.scheduledAt.compareTo(b.scheduledAt));
  }

  List<RecruitmentRound> upcomingRounds({DateTime? now}) {
    final reference = now ?? DateTime.now();
    return rounds
        .where((r) => !r.isCompleted && !r.scheduledAt.isBefore(reference))
        .toList()
      ..sort((a, b) => a.scheduledAt.compareTo(b.scheduledAt));
  }

  Future<void> saveProfile(StudentProfile updated) async {
    try {
      await _profileRepository.saveProfile(updated);
      profile = updated;
      lastError = null;
      notifyListeners();
    } catch (e) {
      lastError = 'Could not save profile: $e';
      notifyListeners();
    }
  }

  Future<void> clearProfile() async {
    try {
      await _profileRepository.deleteProfile();
      profile = null;
      lastError = null;
      notifyListeners();
    } catch (e) {
      lastError = 'Could not clear profile: $e';
      notifyListeners();
    }
  }

  Future<ApplicationRecord?> updateApplicationStatus({
    required String driveId,
    required ApplicationStatus status,
    bool isSaved = true,
    String? note,
    DateTime? now,
  }) async {
    try {
      final updated = await _applicationRepository.upsertStatus(
        driveId: driveId,
        status: status,
        isSaved: isSaved,
        note: note,
        now: now,
      );
      applications = await _applicationRepository.fetchAll();

      // Cancel active deadline reminders if withdrawn/rejected.
      if (status == ApplicationStatus.withdrawn ||
          status == ApplicationStatus.rejected) {
        await cancelRemindersForTarget(
          targetType: ReminderTargetType.deadline,
          targetId: driveId,
        );
      }

      lastError = null;
      notifyListeners();
      return updated;
    } catch (e) {
      lastError = 'Could not update application status: $e';
      notifyListeners();
      return null;
    }
  }

  Future<void> toggleSaveDrive(PlacementDrive drive) async {
    final existing = applicationForDrive(drive.id);
    if (existing == null) {
      await updateApplicationStatus(
        driveId: drive.id,
        status: ApplicationStatus.notApplied,
        isSaved: true,
        note: 'Saved drive for tracking',
      );
      return;
    }
    await updateApplicationStatus(
      driveId: drive.id,
      status: existing.status,
      isSaved: !existing.isSaved,
    );
  }

  Future<void> addRound({
    required String applicationId,
    required RoundType roundType,
    required String title,
    required DateTime scheduledAt,
    String venueOrLink = '',
  }) async {
    try {
      final id =
          'round-$applicationId-${DateTime.now().microsecondsSinceEpoch}';
      final round = RecruitmentRound(
        id: id,
        applicationId: applicationId,
        roundType: roundType,
        title: title.trim(),
        scheduledAt: scheduledAt,
        venueOrLink: venueOrLink.trim(),
      );
      await _roundRepository.insertRound(round);
      rounds = await _roundRepository.fetchAll();
      lastError = null;
      notifyListeners();
    } catch (e) {
      lastError = 'Could not add round: $e';
      notifyListeners();
    }
  }

  Future<void> updateRoundOutcome(
    RecruitmentRound round, {
    required bool isCompleted,
    required RoundResult result,
  }) async {
    try {
      final updated = round.copyWith(
        isCompleted: isCompleted,
        result: result,
      );
      await _roundRepository.updateRound(updated);
      rounds = await _roundRepository.fetchAll();
      lastError = null;
      notifyListeners();
    } catch (e) {
      lastError = 'Could not update round result: $e';
      notifyListeners();
    }
  }

  Future<String?> rescheduleRound({
    required RecruitmentRound existing,
    required DateTime newScheduledAt,
    String? venueOrLink,
    String? reason,
    DateTime? now,
  }) async {
    try {
      await _roundRepository.rescheduleRound(
        existing: existing,
        newScheduledAt: newScheduledAt,
        venueOrLink: venueOrLink,
        reason: reason,
        now: now,
      );
      rounds = await _roundRepository.fetchAll();

      // Automatically update any linked round reminders when schedule changes.
      String? reminderNotice;
      final linked = reminders.where(
        (r) =>
            r.targetType == ReminderTargetType.round &&
            r.targetId == existing.id,
      );
      for (final reminder in linked) {
        final updatedReminder = reminder.copyWith(scheduledAt: newScheduledAt);
        await _reminderRepository.upsert(updatedReminder);
        final res = await _notificationService.scheduleReminder(updatedReminder);
        reminderNotice = res.message;
      }
      reminders = await _reminderRepository.fetchAll();
      lastError = null;
      notifyListeners();
      return reminderNotice;
    } catch (e) {
      lastError = 'Could not reschedule round: $e';
      notifyListeners();
      return null;
    }
  }

  Future<NotificationScheduleResult> scheduleOrUpdateReminder({
    required ReminderTargetType targetType,
    required String targetId,
    required String title,
    required DateTime scheduledAt,
    int leadMinutes = 60,
    bool isEnabled = true,
  }) async {
    final id = 'rem-${targetType.name}-$targetId';
    final notificationId = id.hashCode & 0x7fffffff;
    final config = ReminderConfig(
      id: id,
      targetType: targetType,
      targetId: targetId,
      title: title,
      scheduledAt: scheduledAt,
      leadMinutes: leadMinutes,
      isEnabled: isEnabled,
      notificationId: notificationId,
    );
    await _reminderRepository.upsert(config);
    final result = await _notificationService.scheduleReminder(config);
    notificationsAllowed = await _notificationService.hasPermission();
    reminders = await _reminderRepository.fetchAll();
    notifyListeners();
    return result;
  }

  Future<void> cancelRemindersForTarget({
    required ReminderTargetType targetType,
    required String targetId,
  }) async {
    final matching = reminders.where(
      (r) => r.targetType == targetType && r.targetId == targetId,
    );
    for (final r in matching) {
      await _notificationService.cancelReminder(r.notificationId);
    }
    await _reminderRepository.deleteByTarget(
      targetType: targetType,
      targetId: targetId,
    );
    reminders = await _reminderRepository.fetchAll();
    notifyListeners();
  }

  Future<bool> requestNotificationPermission() async {
    notificationsAllowed = await _notificationService.requestPermission();
    notifyListeners();
    return notificationsAllowed;
  }

  /// Validates and stores a local-demo senior experience entry.
  Future<String?> addLocalSeniorExperience({
    required String companyName,
    required String role,
    required int year,
    required String roundName,
    required String summary,
    required String preparationTips,
    String? authorName,
    required bool authorConsent,
    DateTime? now,
  }) async {
    final combined = '$companyName $role $roundName $summary $preparationTips ${authorName ?? ''}';
    final guardError = ContentGuard.validateSubmission(combined);
    if (guardError != null) {
      return guardError;
    }
    if (companyName.trim().isEmpty ||
        role.trim().isEmpty ||
        summary.trim().isEmpty) {
      return 'Company, role, and summary are required.';
    }

    final timestamp = now ?? DateTime.now();
    final exp = SeniorExperience(
      id: 'local-exp-${timestamp.microsecondsSinceEpoch}',
      companyName: companyName.trim(),
      role: role.trim(),
      year: year,
      roundName: roundName.trim().isEmpty ? 'Interview' : roundName.trim(),
      summary: summary.trim(),
      preparationTips: preparationTips.trim(),
      authorName: authorConsent ? authorName?.trim() : null,
      authorConsent: authorConsent,
      sourceType: ResourceSourceType.localDemo,
      createdAt: timestamp,
    );
    await _resourceRepository.addExperience(exp);
    experiences = await _resourceRepository.fetchExperiences();
    notifyListeners();
    return null;
  }

  List<SeniorExperience> filteredExperiences() {
    final query = prepSearchQuery.trim().toLowerCase();
    if (query.isEmpty) return experiences;
    return experiences
        .where(
          (e) =>
              e.companyName.toLowerCase().contains(query) ||
              e.role.toLowerCase().contains(query) ||
              e.roundName.toLowerCase().contains(query) ||
              e.summary.toLowerCase().contains(query),
        )
        .toList();
  }

  List<PrepNote> filteredPrepNotes() {
    final query = prepSearchQuery.trim().toLowerCase();
    return prepNotes.where((note) {
      if (showBookmarkedOnly && !note.isBookmarked) return false;
      if (selectedPrepCategory != null &&
          note.category.toLowerCase() != selectedPrepCategory!.toLowerCase()) {
        return false;
      }
      if (query.isEmpty) return true;
      return note.title.toLowerCase().contains(query) ||
          note.content.toLowerCase().contains(query) ||
          (note.companyName?.toLowerCase().contains(query) ?? false);
    }).toList();
  }

  Future<void> togglePrepBookmark(PrepNote note) async {
    final updated = note.copyWith(
      isBookmarked: !note.isBookmarked,
      updatedAt: DateTime.now(),
    );
    await _resourceRepository.upsertPrepNote(updated);
    prepNotes = await _resourceRepository.fetchPrepNotes();
    notifyListeners();
  }

  Future<void> togglePrepRead(PrepNote note) async {
    final updated = note.copyWith(
      isRead: !note.isRead,
      updatedAt: DateTime.now(),
    );
    await _resourceRepository.upsertPrepNote(updated);
    prepNotes = await _resourceRepository.fetchPrepNotes();
    notifyListeners();
  }

  Future<void> savePrepPrivateNote(PrepNote note, String privateNote) async {
    final updated = note.copyWith(
      privateNote: privateNote.trim(),
      updatedAt: DateTime.now(),
    );
    await _resourceRepository.upsertPrepNote(updated);
    prepNotes = await _resourceRepository.fetchPrepNotes();
    notifyListeners();
  }

  Map<String, int> applicationCountsByStatus() {
    final counts = <String, int>{};
    for (final app in applications) {
      final key = app.status.label;
      counts[key] = (counts[key] ?? 0) + 1;
    }
    return counts;
  }

  int get readPrepNotesCount => prepNotes.where((n) => n.isRead).length;

  int get bookmarkedPrepNotesCount =>
      prepNotes.where((n) => n.isBookmarked).length;

  Future<void> deleteAllLocalData({DateTime? now}) async {
    await _notificationService.cancelAll();
    await _dbHelper.deleteAllLocalData();
    await _reloadAll(now: now);
    notifyListeners();
  }
}
