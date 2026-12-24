import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'app.dart';
import 'data/storage_service.dart';
import 'state/app_state.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  final prefs = await SharedPreferences.getInstance();
  final state = AppState(StorageService(prefs));
  await state.load();
  const initialTab = int.fromEnvironment('initial_tab', defaultValue: 0);
  runApp(CampusPlaceApp(state: state, initialTab: initialTab));
}
