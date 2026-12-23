import 'package:campus_place/app.dart';
import 'package:campus_place/repositories/database_helper.dart';
import 'package:campus_place/state/campus_place_controller.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';

void main() {
  sqfliteFfiInit();

  testWidgets('navigates across primary destinations and shows empty states',
      (tester) async {
    final controller = CampusPlaceController(
      dbHelper: DatabaseHelper(
        factory: databaseFactoryFfi,
        customPath: inMemoryDatabasePath,
      ),
    );
    await controller.initialize(now: DateTime(2026, 12, 21));

    await tester.pumpWidget(
      CampusPlaceApp(controller: controller, autoInitialize: false),
    );
    await tester.pumpAndSettle();

    // First-run onboarding is shown once; skip it to reach the main shell.
    expect(find.text('Discover placement drives'), findsOneWidget);
    await tester.tap(find.text('Skip'));
    await tester.pumpAndSettle();

    expect(find.text('CampusPlace'), findsOneWidget);
    expect(find.text('No tracked applications yet'), findsOneWidget);

    await tester.tap(find.text('Drives'));
    await tester.pumpAndSettle();
    expect(find.text('Northstar Systems (Sample)'), findsOneWidget);

    await tester.tap(find.text('Applications'));
    await tester.pumpAndSettle();
    expect(find.text('No saved or tracked applications'), findsOneWidget);

    await tester.tap(find.text('Preparation'));
    await tester.pumpAndSettle();
    expect(find.text('Senior Experiences'), findsOneWidget);

    await tester.tap(find.byTooltip('Student Profile'));
    await tester.pumpAndSettle();
    expect(find.text('Student Profile'), findsOneWidget);
  });
}
