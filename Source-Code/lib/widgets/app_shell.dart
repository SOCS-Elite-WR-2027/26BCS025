import 'package:material_ui/material_ui.dart';

import '../screens/applications_screen.dart';
import '../screens/drives_screen.dart';
import '../screens/experiences_screen.dart';
import '../screens/prep_screen.dart';
import '../screens/profile_screen.dart';
import '../state/app_state.dart';

class AppShell extends StatefulWidget {
  const AppShell({super.key, required this.state, this.initialIndex = 0});

  final AppState state;
  final int initialIndex;

  @override
  State<AppShell> createState() => _AppShellState();
}

class _AppShellState extends State<AppShell> {
  late int _index = widget.initialIndex.clamp(0, 4);

  static const _titles = [
    'Placement Drives',
    'My Applications',
    'Experiences',
    'Prep Notes',
    'Profile',
  ];

  @override
  Widget build(BuildContext context) {
    final screens = [
      DrivesScreen(state: widget.state),
      ApplicationsScreen(state: widget.state),
      ExperiencesScreen(state: widget.state),
      PrepScreen(state: widget.state),
      ProfileScreen(state: widget.state),
    ];

    return Scaffold(
      appBar: AppBar(
        title: const Text('CampusPlace'),
        actions: [
          Padding(
            padding: const EdgeInsets.only(right: 12),
            child: Center(
              child: Text(
                _titles[_index],
                style: Theme.of(context).textTheme.labelLarge,
              ),
            ),
          ),
        ],
      ),
      body: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 900),
          child: screens[_index],
        ),
      ),
      bottomNavigationBar: NavigationBar(
        selectedIndex: _index,
        onDestinationSelected: (index) => setState(() => _index = index),
        destinations: const [
          NavigationDestination(
            icon: Icon(Icons.business_outlined),
            selectedIcon: Icon(Icons.business),
            label: 'Drives',
          ),
          NavigationDestination(
            icon: Icon(Icons.assignment_outlined),
            selectedIcon: Icon(Icons.assignment),
            label: 'Applications',
          ),
          NavigationDestination(
            icon: Icon(Icons.forum_outlined),
            selectedIcon: Icon(Icons.forum),
            label: 'Experiences',
          ),
          NavigationDestination(
            icon: Icon(Icons.menu_book_outlined),
            selectedIcon: Icon(Icons.menu_book),
            label: 'Prep',
          ),
          NavigationDestination(
            icon: Icon(Icons.person_outline),
            selectedIcon: Icon(Icons.person),
            label: 'Profile',
          ),
        ],
      ),
    );
  }
}
