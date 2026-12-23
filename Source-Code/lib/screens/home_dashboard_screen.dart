import 'package:flutter/material.dart';

import '../models/application_record.dart';
import '../services/date_format_helper.dart';
import '../state/campus_place_controller.dart';
import '../widgets/empty_state_view.dart';
import 'application_timeline_screen.dart';
import 'drive_detail_screen.dart';
import 'profile_screen.dart';
import 'readiness_dashboard_screen.dart';

/// Home dashboard showing upcoming drives, deadlines, pending apps, and rounds.
class HomeDashboardScreen extends StatelessWidget {
  const HomeDashboardScreen({super.key, required this.controller});

  final CampusPlaceController controller;

  @override
  Widget build(BuildContext context) {
    final now = DateTime.now();
    final upcomingDrives = controller.drives
        .where((d) => !d.isArchived && !d.isExpiredAt(now))
        .toList()
      ..sort((a, b) => a.driveAt.compareTo(b.driveAt));
    final approachingDeadlines = controller.approachingDeadlines(now: now);
    final pendingApps = controller.applications
        .where(
          (a) =>
              a.status != ApplicationStatus.offered &&
              a.status != ApplicationStatus.rejected &&
              a.status != ApplicationStatus.withdrawn,
        )
        .toList();
    final upcomingRounds = controller.upcomingRounds(now: now);

    return ListView(
      key: const PageStorageKey<String>('home_dashboard'),
      padding: const EdgeInsets.all(16),
      children: [
        if (controller.profile == null || controller.profile!.isEmpty)
          Card(
            color: Theme.of(context).colorScheme.secondaryContainer,
            child: ListTile(
              leading: const Icon(Icons.school_outlined),
              title: const Text('Complete your academic profile'),
              subtitle: const Text(
                'Add degree, department, and CGPA or % for instant eligibility checks.',
              ),
              trailing: const Icon(Icons.chevron_right),
              onTap: () {
                Navigator.of(context).push(
                  MaterialPageRoute<void>(
                    builder: (_) => ProfileScreen(controller: controller),
                  ),
                );
              },
            ),
          ),
        const SizedBox(height: 8),
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: [
            ActionChip(
              avatar: const Icon(Icons.work_outline, size: 18),
              label: const Text('Browse Drives'),
              onPressed: () => controller.setTab(1),
            ),
            ActionChip(
              avatar: const Icon(Icons.insights_outlined, size: 18),
              label: const Text('Readiness Dashboard'),
              onPressed: () {
                Navigator.of(context).push(
                  MaterialPageRoute<void>(
                    builder: (_) =>
                        ReadinessDashboardScreen(controller: controller),
                  ),
                );
              },
            ),
            ActionChip(
              avatar: const Icon(Icons.menu_book_outlined, size: 18),
              label: const Text('Prep Library'),
              onPressed: () => controller.setTab(3),
            ),
          ],
        ),
        const SizedBox(height: 16),
        _SectionHeader(
          icon: Icons.event_available_outlined,
          title: 'Approaching Deadlines (Next 7 Days)',
          count: approachingDeadlines.length,
        ),
        if (approachingDeadlines.isEmpty)
          const Padding(
            padding: EdgeInsets.symmetric(vertical: 8),
            child: Text('No deadlines closing in the next 7 days.'),
          )
        else
          ...approachingDeadlines.take(3).map(
                (drive) => Card(
                  child: ListTile(
                    leading: const Icon(Icons.timer_outlined),
                    title: Text('${drive.companyName} — ${drive.role}'),
                    subtitle: Text(
                      'Closes ${DateFormatHelper.formatDate(drive.deadlineAt)} • ${drive.sourceType.label}',
                    ),
                    trailing: const Icon(Icons.chevron_right),
                    onTap: () {
                      Navigator.of(context).push(
                        MaterialPageRoute<void>(
                          builder: (_) => DriveDetailScreen(
                            controller: controller,
                            drive: drive,
                          ),
                        ),
                      );
                    },
                  ),
                ),
              ),
        const SizedBox(height: 16),
        _SectionHeader(
          icon: Icons.business_center_outlined,
          title: 'Upcoming Drives',
          count: upcomingDrives.length,
        ),
        ...upcomingDrives.take(3).map(
              (drive) => Card(
                child: ListTile(
                  leading: const Icon(Icons.work_outline),
                  title: Text('${drive.companyName} — ${drive.role}'),
                  subtitle: Text(
                    'Drive ${DateFormatHelper.formatDate(drive.driveAt)} • ${controller.evaluateDrive(drive).status.label}',
                  ),
                  trailing: const Icon(Icons.chevron_right),
                  onTap: () {
                    Navigator.of(context).push(
                      MaterialPageRoute<void>(
                        builder: (_) => DriveDetailScreen(
                          controller: controller,
                          drive: drive,
                        ),
                      ),
                    );
                  },
                ),
              ),
            ),
        const SizedBox(height: 16),
        _SectionHeader(
          icon: Icons.assignment_outlined,
          title: 'Pending Applications (Self-Reported)',
          count: pendingApps.length,
        ),
        if (pendingApps.isEmpty)
          EmptyStateView(
            icon: Icons.assignment_turned_in_outlined,
            title: 'No tracked applications yet',
            message:
                'Save or track a placement drive to monitor application statuses and schedule interview rounds.',
            actionLabel: 'Discover Drives',
            onAction: () => controller.setTab(1),
          )
        else
          ...pendingApps.take(3).map((app) {
            final drive = controller.driveById(app.driveId);
            return Card(
              child: ListTile(
                leading: const Icon(Icons.fact_check_outlined),
                title: Text(drive?.companyName ?? app.driveId),
                subtitle: Text('Status: ${app.status.label} (Self-Reported)'),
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
        const SizedBox(height: 16),
        _SectionHeader(
          icon: Icons.calendar_month_outlined,
          title: 'Scheduled Interview Rounds',
          count: upcomingRounds.length,
        ),
        if (upcomingRounds.isEmpty)
          const Padding(
            padding: EdgeInsets.symmetric(vertical: 8),
            child: Text('No upcoming interview rounds scheduled.'),
          )
        else
          ...upcomingRounds.take(3).map(
                (round) => Card(
                  child: ListTile(
                    leading: const Icon(Icons.event_note_outlined),
                    title: Text('${round.title} (${round.roundType.label})'),
                    subtitle: Text(
                      '${DateFormatHelper.formatDateTime(round.scheduledAt)} • ${round.venueOrLink}',
                    ),
                  ),
                ),
              ),
      ],
    );
  }
}

class _SectionHeader extends StatelessWidget {
  const _SectionHeader({
    required this.icon,
    required this.title,
    required this.count,
  });

  final IconData icon;
  final String title;
  final int count;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Row(
        children: [
          Icon(icon, size: 20, color: Theme.of(context).colorScheme.primary),
          const SizedBox(width: 8),
          Expanded(
            child: Text(
              title,
              style: Theme.of(context).textTheme.titleMedium,
            ),
          ),
          Text(
            '$count',
            style: Theme.of(context).textTheme.labelLarge,
          ),
        ],
      ),
    );
  }
}
