import 'package:flutter/material.dart';

import '../services/date_format_helper.dart';
import '../state/campus_place_controller.dart';
import '../widgets/empty_state_view.dart';
import 'application_timeline_screen.dart';
import 'readiness_dashboard_screen.dart';

/// Screen listing saved drives and self-reported application progress.
class ApplicationsScreen extends StatelessWidget {
  const ApplicationsScreen({super.key, required this.controller});

  final CampusPlaceController controller;

  @override
  Widget build(BuildContext context) {
    if (controller.applications.isEmpty) {
      return EmptyStateView(
        icon: Icons.track_changes_outlined,
        title: 'No saved or tracked applications',
        message:
            'Open any drive to save it or record your self-reported application status and interview rounds.',
        actionLabel: 'Explore Drives',
        onAction: () => controller.setTab(1),
      );
    }

    return ListView(
      key: const PageStorageKey<String>('applications_list'),
      padding: const EdgeInsets.all(16),
      children: [
        Card(
          child: ListTile(
            leading: const Icon(Icons.insights_outlined),
            title: const Text('Placement Readiness Breakdown'),
            subtitle: const Text('View real counts by self-reported status'),
            trailing: const Icon(Icons.chevron_right),
            onTap: () {
              Navigator.of(context).push(
                MaterialPageRoute<void>(
                  builder: (_) =>
                      ReadinessDashboardScreen(controller: controller),
                ),
              );
            },
          ),
        ),
        const SizedBox(height: 12),
        ...controller.applications.map((app) {
          final drive = controller.driveById(app.driveId);
          final roundCount = controller.roundsForApplication(app.id).length;
          return Card(
            child: ListTile(
              leading: const Icon(Icons.assignment_ind_outlined),
              title: Text(drive?.companyName ?? app.driveId),
              subtitle: Text(
                '${drive?.role ?? "Drive"} • ${app.status.label} (Self-Reported)\n'
                'Updated ${DateFormatHelper.formatDate(app.updatedAt)} • $roundCount round(s)',
              ),
              isThreeLine: true,
              trailing: const Icon(Icons.chevron_right),
              onTap: () {
                Navigator.of(context).push(
                  MaterialPageRoute<void>(
                    builder: (_) => ApplicationTimelineScreen(
                      controller: controller,
                      applicationId: app.id,
                    ),
                  ),
                );
              },
            ),
          );
        }),
      ],
    );
  }
}
