import 'package:campusplace/data/storage_service.dart';
import 'package:campusplace/models/enums.dart';
import 'package:campusplace/state/app_state.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  test('application CRUD persists offline across reloads', () async {
    SharedPreferences.setMockInitialValues({});
    final prefs = await SharedPreferences.getInstance();
    final storage = StorageService(prefs);
    final state = AppState(storage);
    await state.load();

    expect(state.applications, hasLength(3));
    final app = await state.trackApplication('d-deloitte');
    expect(app.status, ApplicationStatus.applied);
    expect(state.applicationForDrive('d-deloitte'), isNotNull);

    await state.updateApplication(
      app.id,
      status: ApplicationStatus.shortlisted,
      notes: 'Case round prep done',
    );
    final updated = state.applicationForDrive('d-deloitte')!;
    expect(updated.status, ApplicationStatus.shortlisted);
    expect(updated.notes, 'Case round prep done');
    expect(state.statusCounts[ApplicationStatus.shortlisted], 2);

    // Reload from the same storage to verify offline persistence.
    final reloaded = AppState(storage);
    await reloaded.load();
    expect(reloaded.applicationForDrive('d-deloitte')?.status,
        ApplicationStatus.shortlisted);
    expect(reloaded.applicationForDrive('d-deloitte')?.notes,
        'Case round prep done');

    await reloaded.deleteApplication(app.id);
    expect(reloaded.applicationForDrive('d-deloitte'), isNull);
    final third = AppState(storage);
    await third.load();
    expect(third.applicationForDrive('d-deloitte'), isNull);
  });

  test('prep notes and profile changes persist offline', () async {
    SharedPreferences.setMockInitialValues({});
    final prefs = await SharedPreferences.getInstance();
    final storage = StorageService(prefs);
    final state = AppState(storage);
    await state.load();

    await state.addPrepNote(
      title: 'Mock interview',
      category: 'HR',
      body: 'Practice STAR stories',
    );
    final note = state.prepNotes.first;
    expect(note.title, 'Mock interview');
    await state.togglePrepNote(note.id);
    await state.setThemeMode(ThemeModeChoice.dark);

    final reloaded = AppState(storage);
    await reloaded.load();
    expect(reloaded.prepNotes.first.isCompleted, isTrue);
    expect(reloaded.profile.themeMode, ThemeModeChoice.dark);

    await reloaded.resetToSeedData();
    expect(reloaded.profile.themeMode, ThemeModeChoice.system);
    expect(reloaded.prepNotes.any((n) => n.title == 'Mock interview'), isFalse);
  });
}
