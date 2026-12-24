import 'package:material_ui/material_ui.dart';

import 'models/enums.dart';
import 'state/app_state.dart';
import 'widgets/app_shell.dart';

class CampusPlaceApp extends StatelessWidget {
  const CampusPlaceApp({
    super.key,
    required this.state,
    this.initialTab = 0,
  });

  final AppState state;
  final int initialTab;

  static const _seed = Color(0xFF3F5BD9);

  ThemeData _theme(Brightness brightness) {
    final base = ColorScheme.fromSeed(seedColor: _seed, brightness: brightness);
    return ThemeData(
      useMaterial3: true,
      colorScheme: base,
      appBarTheme: const AppBarTheme(centerTitle: false),
      cardTheme: CardThemeData(
        elevation: 0,
        margin: EdgeInsets.zero,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(16),
          side: BorderSide(
            color: base.outlineVariant.withValues(alpha: 0.5),
          ),
        ),
      ),
      navigationBarTheme: NavigationBarThemeData(
        labelTextStyle: WidgetStateProperty.resolveWith((states) {
          final selected = states.contains(WidgetState.selected);
          return TextStyle(
            fontSize: 12,
            fontWeight: selected ? FontWeight.w700 : FontWeight.w500,
          );
        }),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: state,
      builder: (context, _) {
        final mode = state.profile.themeMode;
        final themeMode = mode == ThemeModeChoice.light
            ? ThemeMode.light
            : mode == ThemeModeChoice.dark
                ? ThemeMode.dark
                : ThemeMode.system;

        return MaterialApp(
          title: 'CampusPlace',
          debugShowCheckedModeBanner: false,
          theme: _theme(Brightness.light),
          darkTheme: _theme(Brightness.dark),
          themeMode: themeMode,
          home: AppShell(state: state, initialIndex: initialTab),
        );
      },
    );
  }
}
