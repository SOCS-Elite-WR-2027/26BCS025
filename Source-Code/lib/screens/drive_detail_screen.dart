import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';

import '../models/application_record.dart';
import '../models/placement_drive.dart';
import '../models/reminder_config.dart';
import '../services/date_format_helper.dart';
import '../services/url_validator.dart';
import '../state/campus_place_controller.dart';
import 'application_timeline_screen.dart';

/// Detailed view of a placement drive, eligibility reasons, URL, and tracking.
class DriveDetailScreen extends StatelessWidget {
  const DriveDetailScreen({
    super.key,
    required this.controller,
    required this.drive,
  });

  final CampusPlaceController controller;
  final PlacementDrive drive;

  Future<void> _launchApplicationUrl(BuildContext context) async {
    final uri = UrlValidator.parseSafeHttpUri(drive.applicationUrl);
    if (uri == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Invalid or missing application link (http/https only).'),
        ),
      );
      return;
    }
    final ok = await launchUrl(uri, mode: LaunchMode.externalApplication);
    if (!ok && context.mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Could not open ${uri.toString()}')),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: controller,
      builder: (context, _) {
        final eligibility = controller.evaluateDrive(drive);
        final app = controller.applicationForDrive(drive.id);
        final isStale = drive.isStaleAt(DateTime.now());
        final hasDeadlineReminder = controller.reminders.any(
          (r) =>
              r.targetType == ReminderTargetType.deadline &&
              r.targetId == drive.id &&
              r.isEnabled,
        );

        return Scaffold(
          appBar: AppBar(
            title: Text(drive.companyName),
            actions: [
              IconButton(
                tooltip: app?.isSaved == true ? 'Saved' : 'Save drive',
                icon: Icon(
                  app?.isSaved == true
                      ? Icons.bookmark
                      : Icons.bookmark_border,
                ),
                onPressed: () => controller.toggleSaveDrive(drive),
              ),
            ],
          ),
          body: ListView(
            padding: const EdgeInsets.all(16),
            children: [
              Text(
                drive.role,
                style: Theme.of(context).textTheme.headlineSmall,
              ),
              const SizedBox(height: 6),
              Text('${drive.location} • ${drive.packageSummary}'),
              const SizedBox(height: 8),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: [
                  Chip(
                    avatar: Icon(
                      drive.sourceType == DriveSourceType.official
                          ? Icons.verified_outlined
                          : Icons.science_outlined,
                      size: 18,
                    ),
                    label: Text(drive.sourceType.label),
                  ),
                  Chip(
                    avatar: const Icon(Icons.check_circle_outline, size: 18),
                    label: Text(eligibility.status.label),
                  ),
                ],
              ),
              if (isStale) ...[
                const SizedBox(height: 12),
                Card(
                  color: Theme.of(context).colorScheme.tertiaryContainer,
                  child: const ListTile(
                    leading: Icon(Icons.warning_amber_outlined),
                    title: Text('Stale Drive Notice'),
                    subtitle: Text(
                      'This drive was verified over 14 days ago. Confirm dates with your placement office.',
                    ),
                  ),
                ),
              ],
              const SizedBox(height: 16),
              ListTile(
                leading: const Icon(Icons.event_busy_outlined),
                title: const Text('Application Deadline'),
                subtitle: Text(DateFormatHelper.formatDateTime(drive.deadlineAt)),
              ),
              ListTile(
                leading: const Icon(Icons.calendar_today_outlined),
                title: const Text('Drive Date & Venue'),
                subtitle: Text(
                  '${DateFormatHelper.formatDateTime(drive.driveAt)} • ${drive.venue}',
                ),
              ),
              if (drive.plannedRounds.isNotEmpty)
                ListTile(
                  leading: const Icon(Icons.timeline_outlined),
                  title: const Text('Expected Rounds'),
                  subtitle: Text(drive.plannedRounds.join(' → ')),
                ),
              const Divider(),
              Text(
                'Eligibility Breakdown',
                style: Theme.of(context).textTheme.titleMedium,
              ),
              const SizedBox(height: 6),
              ...eligibility.reasons.map(
                (reason) => ListTile(
                  dense: true,
                  leading: const Icon(Icons.info_outline),
                  title: Text(reason),
                ),
              ),
              const Divider(),
              SwitchListTile(
                title: const Text('Deadline Reminder (1 hour before)'),
                subtitle: Text(
                  hasDeadlineReminder
                      ? 'Reminder configured locally'
                      : 'Schedule a local notification for this deadline',
                ),
                value: hasDeadlineReminder,
                onChanged: (enable) async {
                  if (enable) {
                    final res = await controller.scheduleOrUpdateReminder(
                      targetType: ReminderTargetType.deadline,
                      targetId: drive.id,
                      title: '${drive.companyName} application closes soon',
                      scheduledAt: drive.deadlineAt,
                    );
                    if (context.mounted) {
                      ScaffoldMessenger.of(context).showSnackBar(
                        SnackBar(content: Text(res.message)),
                      );
                    }
                  } else {
                    await controller.cancelRemindersForTarget(
                      targetType: ReminderTargetType.deadline,
                      targetId: drive.id,
                    );
                  }
                },
              ),
              const SizedBox(height: 16),
              if (drive.applicationUrl != null)
                OutlinedButton.icon(
                  onPressed: () => _launchApplicationUrl(context),
                  icon: const Icon(Icons.open_in_new),
                  label: const Text('Open Application Link'),
                ),
              const SizedBox(height: 10),
              FilledButton.icon(
                onPressed: () async {
                  final record = app ??
                      await controller.updateApplicationStatus(
                        driveId: drive.id,
                        status: ApplicationStatus.applied,
                        note: 'Marked Applied (self-reported)',
                      );
                  if (record != null && context.mounted) {
                    Navigator.of(context).push(
                      MaterialPageRoute<void>(
                        builder: (_) => ApplicationTimelineScreen(
                          controller: controller,
                          applicationId: record.id,
                        ),
                      ),
                    );
                  }
                },
                icon: const Icon(Icons.timeline),
                label: Text(
                  app == null
                      ? 'Track Application (Self-Reported)'
                      : 'Manage Application & Rounds (${app.status.label})',
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}
