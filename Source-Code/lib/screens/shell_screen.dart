import 'package:flutter/material.dart';

import '../state/campus_place_controller.dart';
import '../widgets/empty_state_view.dart';
import 'profile_screen.dart';
import 'readiness_dashboard_screen.dart';
import 'settings_screen.dart';
import 'home_dashboard_screen.dart';
import 'drives_list_screen.dart';
import 'applications_screen.dart';
import 'preparation_screen.dart';

/// Top-level 4-destination navigation shell preserving tab and scroll state.
class ShellScreen extends StatelessWidget {
  const ShellScreen({super.key, required this.controller});

  final CampusPlaceController controller;

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: controller,
      builder: (context, _) {
        final pages = [
          HomeDashboardScreen(controller: controller),
          DrivesListScreen(controller: controller),
          ApplicationsScreen(controller: controller),
          PreparationScreen(controller: controller),
        ];

        return Scaffold(
          appBar: AppBar(
            title: const Text('CampusPlace'),
            actions: [
              IconButton(
                tooltip: 'Student Profile',
                icon: const Icon(Icons.person_outline),
                onPressed: () {
                  Navigator.of(context).push(
                    MaterialPageRoute<void>(
                      builder: (_) => ProfileScreen(controller: controller),
                    ),
                  );
                },
              ),
              IconButton(
                tooltip: 'Readiness Summary',
                icon: const Icon(Icons.insights_outlined),
                onPressed: () {
                  Navigator.of(context).push(
                    MaterialPageRoute<void>(
                      builder: (_) =>
                          ReadinessDashboardScreen(controller: controller),
                    ),
                  );
                },
              ),
              IconButton(
                tooltip: 'Settings & Privacy',
                icon: const Icon(Icons.settings_outlined),
                onPressed: () {
                  Navigator.of(context).push(
                    MaterialPageRoute<void>(
                      builder: (_) => SettingsScreen(controller: controller),
                    ),
                  );
                },
              ),
            ],
          ),
          body: Column(
            children: [
              if (controller.lastError != null)
                MaterialBanner(
                  content: Text(controller.lastError!),
                  leading: Icon(
                    Icons.error_outline,
                    color: Theme.of(context).colorScheme.error,
                  ),
                  actions: [
                    TextButton(
                      onPressed: controller.clearError,
                      child: const Text('Dismiss'),
                    ),
                  ],
                ),
              if (controller.isLoading)
                const LinearProgressIndicator(minHeight: 3),
              Expanded(
                child: controller.isLoading && controller.drives.isEmpty
                    ? const EmptyStateView(
                        icon: Icons.hourglass_bottom_outlined,
                        title: 'Loading CampusPlace',
                        message: 'Preparing local offline records...',
                      )
                    : IndexedStack(
                        index: controller.currentTabIndex,
                        children: pages,
                      ),
              ),
            ],
          ),
          bottomNavigationBar: NavigationBar(
            selectedIndex: controller.currentTabIndex,
            onDestinationSelected: controller.setTab,
            destinations: const [
              NavigationDestination(
                icon: Icon(Icons.home_outlined),
                selectedIcon: Icon(Icons.home),
                label: 'Home',
              ),
              NavigationDestination(
                icon: Icon(Icons.work_outline),
                selectedIcon: Icon(Icons.work),
                label: 'Drives',
              ),
              NavigationDestination(
                icon: Icon(Icons.assignment_outlined),
                selectedIcon: Icon(Icons.assignment),
                label: 'Applications',
              ),
              NavigationDestination(
                icon: Icon(Icons.menu_book_outlined),
                selectedIcon: Icon(Icons.menu_book),
                label: 'Preparation',
              ),
            ],
          ),
        );
      },
    );
  }
}
