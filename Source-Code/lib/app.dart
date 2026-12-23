import 'package:flutter/material.dart';

import 'screens/splash_screen.dart';
import 'state/campus_place_controller.dart';
import 'theme/app_theme.dart';

/// Root Material 3 application widget for CampusPlace.
class CampusPlaceApp extends StatefulWidget {
  const CampusPlaceApp({
    super.key,
    this.controller,
    this.autoInitialize = true,
  });

  final CampusPlaceController? controller;
  final bool autoInitialize;

  @override
  State<CampusPlaceApp> createState() => _CampusPlaceAppState();
}

class _CampusPlaceAppState extends State<CampusPlaceApp> {
  late final CampusPlaceController _controller;

  @override
  void initState() {
    super.initState();
    _controller = widget.controller ?? CampusPlaceController();
    if (widget.autoInitialize && widget.controller == null) {
      _controller.initialize();
    }
  }

  @override
  void dispose() {
    if (widget.controller == null) {
      _controller.dispose();
    }
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'CampusPlace',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.light(),
      darkTheme: AppTheme.dark(),
      themeMode: ThemeMode.system,
      home: SplashScreen(controller: _controller),
    );
  }
}
