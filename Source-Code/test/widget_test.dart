import 'package:campusplace/app.dart';
import 'package:campusplace/data/storage_service.dart';
import 'package:campusplace/screens/applications_screen.dart';
import 'package:campusplace/screens/drive_detail_screen.dart';
import 'package:campusplace/screens/experiences_screen.dart';
import 'package:campusplace/models/enums.dart';
import 'package:campusplace/screens/prep_screen.dart';
import 'package:campusplace/screens/profile_screen.dart';
import 'package:campusplace/state/app_state.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

Future<AppState> _loadedState() async {
  SharedPreferences.setMockInitialValues({});
  final prefs = await SharedPreferences.getInstance();
  final state = AppState(StorageService(prefs));
  await state.load();
  return state;
}

void _largeSurface(WidgetTester tester) {
  tester.view.physicalSize = const Size(1200, 2600);
  tester.view.devicePixelRatio = 1.0;
  addTearDown(() {
    tester.view.resetPhysicalSize();
    tester.view.resetDevicePixelRatio();
  });
}

void main() {
  testWidgets('CampusPlace boots offline with seeded drives and navigation',
      (WidgetTester tester) async {
    _largeSurface(tester);
    final state = await _loadedState();
    await tester.pumpWidget(CampusPlaceApp(state: state));
    await tester.pumpAndSettle();

    expect(find.text('CampusPlace'), findsOneWidget);
    expect(find.text('Never miss a drive'), findsOneWidget);
    await tester.ensureVisible(find.text('Infosys').first);
    expect(find.text('Infosys'), findsWidgets);

    await tester.tap(find.descendant(
      of: find.byType(NavigationBar),
      matching: find.byIcon(Icons.assignment_outlined),
    ));
    await tester.pumpAndSettle();
    expect(find.byType(ApplicationsScreen), findsOneWidget);
  });

  testWidgets('drives search, filter and detail tracking work offline',
      (WidgetTester tester) async {
    _largeSurface(tester);
    final state = await _loadedState();
    await tester.pumpWidget(CampusPlaceApp(state: state));
    await tester.pumpAndSettle();

    await tester.enterText(find.byType(TextField), 'Zoho');
    await tester.pumpAndSettle();
    expect(find.text('Zoho'), findsWidgets);
    expect(find.text('Infosys'), findsNothing);

    await tester.enterText(find.byType(TextField), '');
    await tester.pumpAndSettle();
    await tester.tap(find.text('Eligible (5)'));
    await tester.pumpAndSettle();
    expect(find.text('Amazon'), findsNothing);

    await tester.tap(find.text('All (7)'));
    await tester.pumpAndSettle();
    await tester.ensureVisible(find.text('TCS').first);
    await tester.tap(find.text('TCS').first);
    await tester.pumpAndSettle();
    expect(find.byType(DriveDetailScreen), findsOneWidget);
    expect(find.text('Selection rounds'), findsOneWidget);
    await tester.scrollUntilVisible(
      find.text('Track application'),
      300,
      scrollable: find.byType(Scrollable).last,
    );
    await tester.tap(find.text('Track application'));
    await tester.pumpAndSettle();
    expect(state.applicationForDrive('d-tcs'), isNotNull);
    expect(state.applicationForDrive('d-tcs')!.status.name, 'applied');
  });

  testWidgets('applications status advance and add flow work',
      (WidgetTester tester) async {
    _largeSurface(tester);
    final state = await _loadedState();
    await tester.pumpWidget(CampusPlaceApp(state: state));
    await tester.pumpAndSettle();

    await tester.tap(find.descendant(
      of: find.byType(NavigationBar),
      matching: find.byIcon(Icons.assignment_outlined),
    ));
    await tester.pumpAndSettle();
    expect(find.byType(ApplicationsScreen), findsOneWidget);

    await tester.ensureVisible(find.text('Move to Applied').first);
    await tester.tap(find.text('Move to Applied').first);
    await tester.pumpAndSettle();
    expect(state.applicationForDrive('d-zoho')!.status.name, 'applied');

    await tester.tap(find.text('Add'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Deloitte').first);
    await tester.pumpAndSettle();
    expect(state.applicationForDrive('d-deloitte')!.status.name, 'applied');
  });

  testWidgets('experiences filter, helpful vote and sharing work',
      (WidgetTester tester) async {
    _largeSurface(tester);
    final state = await _loadedState();
    await tester.pumpWidget(CampusPlaceApp(state: state));
    await tester.pumpAndSettle();

    await tester.tap(find.descendant(
      of: find.byType(NavigationBar),
      matching: find.byIcon(Icons.forum_outlined),
    ));
    await tester.pumpAndSettle();
    expect(find.byType(ExperiencesScreen), findsOneWidget);

    await tester.enterText(find.byType(TextField).first, 'Amazon');
    await tester.pumpAndSettle();
    expect(find.text('Helpful (58)'), findsOneWidget);
    await tester.tap(find.text('Helpful (58)'));
    await tester.pumpAndSettle();
    expect(find.text('Helpful (59)'), findsOneWidget);

    await tester.tap(find.text('Share'));
    await tester.pumpAndSettle();
    await tester.enterText(
      find.widgetWithText(TextField, 'Company'),
      'Capgemini',
    );
    await tester.enterText(
      find.widgetWithText(TextField, 'What happened in the interview?'),
      ' Asked aptitude and a short technical discussion on OOPs.',
    );
    await tester.tap(find.text('Share').last);
    await tester.pumpAndSettle();
    expect(state.experiences, hasLength(5));
    expect(state.experiences.first.company, 'Capgemini');
  });

  testWidgets('prep checklist toggle and add note work offline',
      (WidgetTester tester) async {
    _largeSurface(tester);
    final state = await _loadedState();
    await tester.pumpWidget(CampusPlaceApp(state: state));
    await tester.pumpAndSettle();

    await tester.tap(find.descendant(
      of: find.byType(NavigationBar),
      matching: find.byIcon(Icons.menu_book_outlined),
    ));
    await tester.pumpAndSettle();
    expect(find.byType(PrepScreen), findsOneWidget);

    final firstNote = state.prepNotes.first;
    expect(firstNote.isCompleted, isFalse);
    await tester.tap(find.byType(Checkbox).first);
    await tester.pumpAndSettle();
    expect(
      state.prepNotes.firstWhere((n) => n.id == firstNote.id).isCompleted,
      isTrue,
    );

    await tester.tap(find.text('Add').first);
    await tester.pumpAndSettle();
    await tester.enterText(
      find.widgetWithText(TextField, 'Topic or title'),
      'System design basics',
    );
    await tester.tap(find.text('Add').last);
    await tester.pumpAndSettle();
    expect(state.prepNotes, hasLength(7));
    expect(state.prepNotes.first.title, 'System design basics');
  });

  testWidgets('profile edit, dark mode and reset work',
      (WidgetTester tester) async {
    _largeSurface(tester);
    final state = await _loadedState();
    await tester.pumpWidget(CampusPlaceApp(state: state));
    await tester.pumpAndSettle();

    await tester.tap(find.descendant(
      of: find.byType(NavigationBar),
      matching: find.byIcon(Icons.person_outline),
    ));
    await tester.pumpAndSettle();
    expect(find.byType(ProfileScreen), findsOneWidget);

    await tester.tap(find.text('Dark'));
    await tester.pumpAndSettle();
    expect(
      tester.widget<MaterialApp>(find.byType(MaterialApp)).themeMode,
      ThemeMode.dark,
    );
    expect(state.profile.themeMode, ThemeModeChoice.dark);

    await tester.tap(find.text('Edit'));
    await tester.pumpAndSettle();
    await tester.enterText(find.widgetWithText(TextField, 'CGPA'), '9.10');
    await tester.tap(find.text('Save').last);
    await tester.pumpAndSettle();
    expect(state.profile.cgpa, 9.1);
    expect(state.eligibleDriveCount, 6);

    await tester.tap(find.text('Reset').first);
    await tester.pumpAndSettle();
    await tester.tap(find.text('Reset').last);
    await tester.pumpAndSettle();
    expect(state.profile.cgpa, 8.4);
    expect(state.profile.themeMode, ThemeModeChoice.system);
  });
}
