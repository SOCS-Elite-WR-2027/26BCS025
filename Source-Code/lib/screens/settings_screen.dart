import 'package:flutter/material.dart';

import '../services/notification_service.dart';
import '../state/campus_place_controller.dart';

/// Settings screen for notification status, source verification, and data deletion.
class SettingsScreen extends StatelessWidget {
  const SettingsScreen({super.key, required this.controller});

  final CampusPlaceController controller;

  Future<void> _confirmDeleteAll(BuildContext context) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Delete All Local Data?'),
        content: const Text(
          'This removes your profile, applications, rounds, reminders, private notes, '
          'and local demo submissions, and restores sample catalogue defaults.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext, false),
            child: const Text('Cancel'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(dialogContext, true),
            child: const Text('Delete'),
          ),
        ],
      ),
    );

    if (confirmed == true) {
      await controller.deleteAllLocalData();
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Local student data deleted.')),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: controller,
      builder: (context, _) {
        return Scaffold(
          appBar: AppBar(title: const Text('Settings & Privacy')),
          body: ListView(
            padding: const EdgeInsets.all(16),
            children: [
              ListTile(
                leading: const Icon(Icons.notifications_outlined),
                title: const Text('Notification Permission'),
                subtitle: Text(
                  controller.notificationsAllowed
                      ? 'Enabled (${controller.reminders.length} reminder(s) stored)'
                      : 'Not granted or unavailable. ${NotificationService.deliveryLimitationsNote}',
                ),
                trailing: TextButton(
                  onPressed: () => controller.requestNotificationPermission(),
                  child: const Text('Check / Request'),
                ),
              ),
              const Divider(),
              const ListTile(
                leading: Icon(Icons.verified_user_outlined),
                title: Text('Source Verification & Trust'),
                subtitle: Text(
                  'Sample/demo drives and unverified resources are labelled clearly. '
                  'Live campus announcements require coordinator-approved sources; '
                  'entries older than 14 days display a stale-data warning.',
                ),
              ),
              const ListTile(
                leading: Icon(Icons.lock_outline),
                title: Text('Offline Academic Privacy'),
                subtitle: Text(
                  'Student academic data (CGPA, percentage, backlogs, private notes) '
                  'stays strictly in local SQLite storage with zero external uploads.',
                ),
              ),
              const Divider(),
              ListTile(
                leading: Icon(
                  Icons.delete_outline,
                  color: Theme.of(context).colorScheme.error,
                ),
                title: const Text('Delete All Local Data'),
                subtitle: const Text(
                  'Clears profile, tracked applications, rounds, reminders, and local entries.',
                ),
                onTap: () => _confirmDeleteAll(context),
              ),
            ],
          ),
        );
      },
    );
  }
}
