import 'package:campusplace/app.dart';
import 'package:campusplace/data/storage_service.dart';
import 'package:campusplace/screens/applications_screen.dart';
import 'package:campusplace/state/app_state.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  testWidgets('CampusPlace boots offline with seeded drives and navigation',
      (WidgetTester tester) async {
    SharedPreferences.setMockInitialValues({});
    final prefs = await SharedPreferences.getInstance();
    final state = AppState(StorageService(prefs));
    await state.load();

    await tester.pumpWidget(CampusPlaceApp(state: state));
    await tester.pumpAndSettle();

    expect(find.text('CampusPlace'), findsOneWidget);
    expect(find.text('Never miss a drive'), findsOneWidget);
    expect(find.text('Infosys'), findsOneWidget);

    await tester.tap(find.descendant(
      of: find.byType(NavigationBar),
      matching: find.byIcon(Icons.assignment_outlined),
    ));
    await tester.pumpAndSettle();
    expect(find.byType(ApplicationsScreen), findsOneWidget);
  });
}
