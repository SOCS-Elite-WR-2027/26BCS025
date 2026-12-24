import 'dart:convert';

import 'package:campusplace/models/application.dart';
import 'package:campusplace/models/drive.dart';
import 'package:campusplace/models/experience.dart';
import 'package:campusplace/models/prep_note.dart';
import 'package:campusplace/models/student_profile.dart';
import 'package:shared_preferences/shared_preferences.dart';

class StorageService {
  StorageService(this._prefs);

  static const _prefix = 'campusplace.v1.';
  static const _drives = '${_prefix}drives';
  static const _applications = '${_prefix}applications';
  static const _experiences = '${_prefix}experiences';
  static const _prepNotes = '${_prefix}prepNotes';
  static const _profile = '${_prefix}profile';
  static const _seeded = '${_prefix}seeded';

  final SharedPreferences _prefs;

  bool get isSeeded => _prefs.getBool(_seeded) ?? false;

  Future<void> markSeeded() => _prefs.setBool(_seeded, true);

  List<T> _readList<T>(String key, T Function(Map<String, dynamic>) fromJson) {
    final raw = _prefs.getString(key);
    if (raw == null) return const [];
    final decoded = jsonDecode(raw) as List<dynamic>;
    return decoded
        .map((item) => fromJson(item as Map<String, dynamic>))
        .toList(growable: true);
  }

  Future<void> _writeList(String key, List<dynamic> items) =>
      _prefs.setString(key, jsonEncode(items));

  List<Drive> loadDrives() => _readList(_drives, Drive.fromJson);
  Future<void> saveDrives(List<Drive> drives) =>
      _writeList(_drives, drives.map((d) => d.toJson()).toList());

  List<Application> loadApplications() =>
      _readList(_applications, Application.fromJson);
  Future<void> saveApplications(List<Application> apps) =>
      _writeList(_applications, apps.map((a) => a.toJson()).toList());

  List<Experience> loadExperiences() =>
      _readList(_experiences, Experience.fromJson);
  Future<void> saveExperiences(List<Experience> items) =>
      _writeList(_experiences, items.map((e) => e.toJson()).toList());

  List<PrepNote> loadPrepNotes() => _readList(_prepNotes, PrepNote.fromJson);
  Future<void> savePrepNotes(List<PrepNote> notes) =>
      _writeList(_prepNotes, notes.map((n) => n.toJson()).toList());

  StudentProfile? loadProfile() {
    final raw = _prefs.getString(_profile);
    if (raw == null) return null;
    return StudentProfile.fromJson(jsonDecode(raw) as Map<String, dynamic>);
  }

  Future<void> saveProfile(StudentProfile profile) =>
      _prefs.setString(_profile, jsonEncode(profile.toJson()));

  Future<void> clearAll() async {
    for (final key in [
      _drives,
      _applications,
      _experiences,
      _prepNotes,
      _profile,
      _seeded,
    ]) {
      await _prefs.remove(key);
    }
  }
}
