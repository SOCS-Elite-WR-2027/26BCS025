import 'package:flutter/foundation.dart';

import '../data/seed_data.dart';
import '../data/storage_service.dart';
import '../models/application.dart';
import '../models/drive.dart';
import '../models/enums.dart';
import '../models/experience.dart';
import '../models/prep_note.dart';
import '../models/student_profile.dart';
import '../utils/eligibility.dart';

class AppState extends ChangeNotifier {
  AppState(this._storage);

  final StorageService _storage;

  List<Drive> _drives = const [];
  List<Application> _applications = const [];
  List<Experience> _experiences = const [];
  List<PrepNote> _prepNotes = const [];
  StudentProfile _profile = SeedData.profile();
  bool _loaded = false;

  List<Drive> get drives => _drives;
  List<Application> get applications => _applications;
  List<Experience> get experiences => _experiences;
  List<PrepNote> get prepNotes => _prepNotes;
  StudentProfile get profile => _profile;
  bool get loaded => _loaded;

  List<Drive> get openDrives =>
      _drives.where((d) => d.isOpen).toList(growable: false);

  List<Application> get activeApplications => _applications
      .where((a) =>
          a.status != ApplicationStatus.rejected &&
          a.status != ApplicationStatus.offer)
      .toList(growable: false);

  int get eligibleDriveCount => openDrives
      .where((d) => checkEligibility(d, _profile).eligible)
      .length;

  Map<ApplicationStatus, int> get statusCounts {
    final counts = <ApplicationStatus, int>{
      for (final status in ApplicationStatus.values) status: 0,
    };
    for (final app in _applications) {
      counts[app.status] = (counts[app.status] ?? 0) + 1;
    }
    return counts;
  }

  Future<void> load() async {
    if (!_storage.isSeeded) {
      _drives = SeedData.drives();
      _applications = SeedData.applications();
      _experiences = SeedData.experiences();
      _prepNotes = SeedData.prepNotes();
      _profile = SeedData.profile();
      await _saveAll();
      await _storage.markSeeded();
    } else {
      _drives = _storage.loadDrives();
      _applications = _storage.loadApplications();
      _experiences = _storage.loadExperiences();
      _prepNotes = _storage.loadPrepNotes();
      _profile = _storage.loadProfile() ?? SeedData.profile();
    }
    _loaded = true;
    notifyListeners();
  }

  Future<void> _saveAll() async {
    await _storage.saveDrives(_drives);
    await _storage.saveApplications(_applications);
    await _storage.saveExperiences(_experiences);
    await _storage.savePrepNotes(_prepNotes);
    await _storage.saveProfile(_profile);
  }

  Drive? driveById(String id) {
    for (final drive in _drives) {
      if (drive.id == id) return drive;
    }
    return null;
  }

  Application? applicationForDrive(String driveId) {
    for (final app in _applications) {
      if (app.driveId == driveId) return app;
    }
    return null;
  }

  EligibilityResult eligibilityFor(Drive drive) =>
      checkEligibility(drive, _profile);

  Future<Application> trackApplication(
    String driveId, {
    ApplicationStatus status = ApplicationStatus.applied,
    String notes = '',
  }) async {
    final existing = applicationForDrive(driveId);
    if (existing != null) return existing;
    final now = DateTime.now();
    final app = Application(
      id: 'a-${now.microsecondsSinceEpoch}',
      driveId: driveId,
      status: status,
      appliedOn: now,
      notes: notes,
      updatedAt: now,
    );
    _applications = [..._applications, app];
    await _storage.saveApplications(_applications);
    notifyListeners();
    return app;
  }

  Future<void> updateApplication(
    String id, {
    ApplicationStatus? status,
    String? notes,
  }) async {
    final now = DateTime.now();
    _applications = _applications.map((a) {
      if (a.id != id) return a;
      return a.copyWith(status: status, notes: notes, updatedAt: now);
    }).toList();
    await _storage.saveApplications(_applications);
    notifyListeners();
  }

  Future<void> deleteApplication(String id) async {
    _applications =
        _applications.where((a) => a.id != id).toList(growable: true);
    await _storage.saveApplications(_applications);
    notifyListeners();
  }

  Future<void> addExperience({
    required String company,
    required String role,
    required String round,
    required String difficulty,
    required String outcome,
    required String body,
    required String author,
    List<String> tags = const [],
    int? year,
  }) async {
    final item = Experience(
      id: 'e-${DateTime.now().microsecondsSinceEpoch}',
      company: company.trim(),
      role: role.trim(),
      round: round.trim(),
      difficulty: difficulty.trim().isEmpty ? 'Medium' : difficulty.trim(),
      outcome: outcome.trim().isEmpty ? 'Shared' : outcome.trim(),
      body: body.trim(),
      author: author.trim().isEmpty ? 'Anonymous senior' : author.trim(),
      tags: tags,
      year: year ?? DateTime.now().year,
    );
    _experiences = [item, ..._experiences];
    await _storage.saveExperiences(_experiences);
    notifyListeners();
  }

  Future<void> toggleHelpful(String id) async {
    _experiences = _experiences.map((e) {
      if (e.id != id) return e;
      return e.copyWith(helpfulCount: e.helpfulCount + 1);
    }).toList();
    await _storage.saveExperiences(_experiences);
    notifyListeners();
  }

  Future<void> addPrepNote({
    required String title,
    required String category,
    required String body,
    bool isPersonal = false,
  }) async {
    final note = PrepNote(
      id: 'p-${DateTime.now().microsecondsSinceEpoch}',
      title: title.trim(),
      category: category.trim().isEmpty ? 'General' : category.trim(),
      body: body.trim(),
      author: isPersonal ? 'Me' : 'Shared by me',
      isPersonal: isPersonal,
    );
    _prepNotes = [note, ..._prepNotes];
    await _storage.savePrepNotes(_prepNotes);
    notifyListeners();
  }

  Future<void> togglePrepNote(String id) async {
    _prepNotes = _prepNotes.map((n) {
      if (n.id != id) return n;
      return n.copyWith(isCompleted: !n.isCompleted);
    }).toList();
    await _storage.savePrepNotes(_prepNotes);
    notifyListeners();
  }

  Future<void> deletePrepNote(String id) async {
    _prepNotes = _prepNotes.where((n) => n.id != id).toList(growable: true);
    await _storage.savePrepNotes(_prepNotes);
    notifyListeners();
  }

  Future<void> updateProfile(StudentProfile profile) async {
    _profile = profile;
    await _storage.saveProfile(_profile);
    notifyListeners();
  }

  Future<void> setThemeMode(ThemeModeChoice mode) =>
      updateProfile(_profile.copyWith(themeMode: mode));

  Future<void> resetToSeedData() async {
    await _storage.clearAll();
    _drives = SeedData.drives();
    _applications = SeedData.applications();
    _experiences = SeedData.experiences();
    _prepNotes = SeedData.prepNotes();
    _profile = SeedData.profile();
    await _saveAll();
    await _storage.markSeeded();
    notifyListeners();
  }
}
