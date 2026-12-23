import 'package:flutter/material.dart';

import '../models/application_record.dart';
import '../models/recruitment_round.dart';
import '../models/reminder_config.dart';
import '../services/date_format_helper.dart';
import '../state/campus_place_controller.dart';

/// Displays self-reported status history, configurable rounds, and reminders.
class ApplicationTimelineScreen extends StatelessWidget {
  const ApplicationTimelineScreen({
    super.key,
    required this.controller,
    required this.applicationId,
  });

  final CampusPlaceController controller;
  final String applicationId;

  Future<void> _showAddRoundDialog(
    BuildContext context,
    ApplicationRecord app,
  ) async {
    var selectedType = RoundType.technical;
    final titleController = TextEditingController();
    final venueController = TextEditingController();
    var selectedDate = DateTime.now().add(const Duration(days: 2));

    await showDialog<void>(
      context: context,
      builder: (dialogContext) {
        return StatefulBuilder(
          builder: (context, setState) {
            return AlertDialog(
              title: const Text('Add Recruitment Round'),
              content: SingleChildScrollView(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    DropdownButtonFormField<RoundType>(
                      value: selectedType,
                      decoration: const InputDecoration(labelText: 'Round Type'),
                      items: RoundType.values
                          .map(
                            (t) => DropdownMenuItem(
                              value: t,
                              child: Text(t.label),
                            ),
                          )
                          .toList(),
                      onChanged: (v) {
                        if (v != null) setState(() => selectedType = v);
                      },
                    ),
                    const SizedBox(height: 12),
                    TextField(
                      controller: titleController,
                      decoration: const InputDecoration(
                        labelText: 'Round Title',
                        hintText: 'e.g., Technical Round 1',
                      ),
                    ),
                    const SizedBox(height: 12),
                    TextField(
                      controller: venueController,
                      decoration: const InputDecoration(
                        labelText: 'Venue or Meeting Link',
                      ),
                    ),
                    const SizedBox(height: 12),
                    ListTile(
                      contentPadding: EdgeInsets.zero,
                      title: const Text('Scheduled Date'),
                      subtitle: Text(DateFormatHelper.formatDateTime(selectedDate)),
                      trailing: TextButton(
                        onPressed: () async {
                          final picked = await showDatePicker(
                            context: context,
                            initialDate: selectedDate,
                            firstDate: DateTime(2024),
                            lastDate: DateTime(2030),
                          );
                          if (picked != null) {
                            setState(() {
                              selectedDate = DateTime(
                                picked.year,
                                picked.month,
                                picked.day,
                                selectedDate.hour,
                                selectedDate.minute,
                              );
                            });
                          }
                        },
                        child: const Text('Pick Date'),
                      ),
                    ),
                  ],
                ),
              ),
              actions: [
                TextButton(
                  onPressed: () => Navigator.pop(dialogContext),
                  child: const Text('Cancel'),
                ),
                FilledButton(
                  onPressed: () async {
                    final title = titleController.text.trim().isEmpty
                        ? selectedType.label
                        : titleController.text.trim();
                    await controller.addRound(
                      applicationId: app.id,
                      roundType: selectedType,
                      title: title,
                      scheduledAt: selectedDate,
                      venueOrLink: venueController.text,
                    );
                    if (dialogContext.mounted) Navigator.pop(dialogContext);
                  },
                  child: const Text('Add Round'),
                ),
              ],
            );
          },
        );
      },
    );
  }

  Future<void> _showRescheduleDialog(
    BuildContext context,
    RecruitmentRound round,
  ) async {
    var newDate = round.scheduledAt.add(const Duration(days: 1));
    final venueController = TextEditingController(text: round.venueOrLink);
    final reasonController = TextEditingController();

    await showDialog<void>(
      context: context,
      builder: (dialogContext) {
        return StatefulBuilder(
          builder: (context, setState) {
            return AlertDialog(
              title: Text('Reschedule ${round.title}'),
              content: SingleChildScrollView(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    ListTile(
                      contentPadding: EdgeInsets.zero,
                      title: const Text('New Date'),
                      subtitle: Text(DateFormatHelper.formatDateTime(newDate)),
                      trailing: TextButton(
                        onPressed: () async {
                          final picked = await showDatePicker(
                            context: context,
                            initialDate: newDate,
                            firstDate: DateTime(2024),
                            lastDate: DateTime(2030),
                          );
                          if (picked != null) {
                            setState(() {
                              newDate = DateTime(
                                picked.year,
                                picked.month,
                                picked.day,
                                newDate.hour,
                                newDate.minute,
                              );
                            });
                          }
                        },
                        child: const Text('Change'),
                      ),
                    ),
                    TextField(
                      controller: venueController,
                      decoration: const InputDecoration(
                        labelText: 'Updated Venue / Meeting Link',
                      ),
                    ),
                    const SizedBox(height: 12),
                    TextField(
                      controller: reasonController,
                      decoration: const InputDecoration(
                        labelText: 'Reschedule Reason (optional)',
                      ),
                    ),
                  ],
                ),
              ),
              actions: [
                TextButton(
                  onPressed: () => Navigator.pop(dialogContext),
                  child: const Text('Cancel'),
                ),
                FilledButton(
                  onPressed: () async {
                    final notice = await controller.rescheduleRound(
                      existing: round,
                      newScheduledAt: newDate,
                      venueOrLink: venueController.text.trim(),
                      reason: reasonController.text.trim().isEmpty
                          ? null
                          : reasonController.text.trim(),
                    );
                    if (dialogContext.mounted) Navigator.pop(dialogContext);
                    if (notice != null && context.mounted) {
                      ScaffoldMessenger.of(context).showSnackBar(
                        SnackBar(content: Text(notice)),
                      );
                    }
                  },
                  child: const Text('Save Reschedule'),
                ),
              ],
            );
          },
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: controller,
      builder: (context, _) {
        final matchingApps =
            controller.applications.where((a) => a.id == applicationId);
        final app = matchingApps.isEmpty ? null : matchingApps.first;
        if (app == null) {
          return Scaffold(
            appBar: AppBar(title: const Text('Application Timeline')),
            body: const Center(child: Text('Application record not found.')),
          );
        }

        final drive = controller.driveById(app.driveId);
        final rounds = controller.roundsForApplication(app.id);

        return Scaffold(
          appBar: AppBar(
            title: Text(drive?.companyName ?? 'Application Timeline'),
          ),
          floatingActionButton: FloatingActionButton.extended(
            onPressed: () => _showAddRoundDialog(context, app),
            icon: const Icon(Icons.add),
            label: const Text('Add Round'),
          ),
          body: ListView(
            padding: const EdgeInsets.fromLTRB(16, 16, 16, 88),
            children: [
              Text(
                'Self-Reported Status',
                style: Theme.of(context).textTheme.titleMedium,
              ),
              const SizedBox(height: 8),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: ApplicationStatus.values.map((status) {
                  return ChoiceChip(
                    label: Text(status.label),
                    selected: app.status == status,
                    onSelected: (_) {
                      controller.updateApplicationStatus(
                        driveId: app.driveId,
                        status: status,
                        note: 'Updated to ${status.label} (self-reported)',
                      );
                    },
                  );
                }).toList(),
              ),
              const SizedBox(height: 20),
              Text(
                'Recruitment Rounds (${rounds.length})',
                style: Theme.of(context).textTheme.titleMedium,
              ),
              const SizedBox(height: 8),
              if (rounds.isEmpty)
                const Text('No rounds added yet. Tap Add Round to track stages.')
              else
                ...rounds.map((round) {
                  final hasReminder = controller.reminders.any(
                    (r) =>
                        r.targetType == ReminderTargetType.round &&
                        r.targetId == round.id &&
                        r.isEnabled,
                  );
                  return Card(
                    child: Padding(
                      padding: const EdgeInsets.all(12),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                              Expanded(
                                child: Text(
                                  '${round.title} (${round.roundType.label})',
                                  style: Theme.of(context).textTheme.titleSmall,
                                ),
                              ),
                              IconButton(
                                tooltip: 'Toggle round reminder',
                                icon: Icon(
                                  hasReminder
                                      ? Icons.notifications_active
                                      : Icons.notifications_none,
                                ),
                                onPressed: () async {
                                  if (hasReminder) {
                                    await controller.cancelRemindersForTarget(
                                      targetType: ReminderTargetType.round,
                                      targetId: round.id,
                                    );
                                  } else {
                                    final res =
                                        await controller.scheduleOrUpdateReminder(
                                      targetType: ReminderTargetType.round,
                                      targetId: round.id,
                                      title:
                                          '${drive?.companyName ?? ""} ${round.title}',
                                      scheduledAt: round.scheduledAt,
                                    );
                                    if (context.mounted) {
                                      ScaffoldMessenger.of(context)
                                          .showSnackBar(
                                        SnackBar(content: Text(res.message)),
                                      );
                                    }
                                  }
                                },
                              ),
                            ],
                          ),
                          Text(
                            '${DateFormatHelper.formatDateTime(round.scheduledAt)} • '
                            '${round.venueOrLink.isEmpty ? "Venue TBD" : round.venueOrLink}',
                          ),
                          const SizedBox(height: 8),
                          Wrap(
                            spacing: 8,
                            children: [
                              FilterChip(
                                label: Text(
                                  round.isCompleted ? 'Completed' : 'Upcoming',
                                ),
                                selected: round.isCompleted,
                                onSelected: (done) =>
                                    controller.updateRoundOutcome(
                                  round,
                                  isCompleted: done,
                                  result: round.result,
                                ),
                              ),
                              DropdownButton<RoundResult>(
                                value: round.result,
                                items: RoundResult.values
                                    .map(
                                      (r) => DropdownMenuItem(
                                        value: r,
                                        child: Text(r.label),
                                      ),
                                    )
                                    .toList(),
                                onChanged: (res) {
                                  if (res != null) {
                                    controller.updateRoundOutcome(
                                      round,
                                      isCompleted: round.isCompleted ||
                                          res != RoundResult.pending,
                                      result: res,
                                    );
                                  }
                                },
                              ),
                              TextButton.icon(
                                onPressed: () =>
                                    _showRescheduleDialog(context, round),
                                icon: const Icon(Icons.edit_calendar_outlined),
                                label: const Text('Reschedule'),
                              ),
                            ],
                          ),
                          if (round.rescheduleHistory.isNotEmpty) ...[
                            const Divider(),
                            Text(
                              'Reschedule History (${round.rescheduleHistory.length})',
                              style: Theme.of(context).textTheme.labelMedium,
                            ),
                            ...round.rescheduleHistory.map(
                              (h) => Text(
                                '• ${DateFormatHelper.formatDate(h.previousAt)} → '
                                '${DateFormatHelper.formatDate(h.newAt)}'
                                '${h.reason != null ? " (${h.reason})" : ""}',
                                style: Theme.of(context).textTheme.bodySmall,
                              ),
                            ),
                          ],
                        ],
                      ),
                    ),
                  );
                }),
              const SizedBox(height: 20),
              Text(
                'Status History (Self-Reported)',
                style: Theme.of(context).textTheme.titleMedium,
              ),
              const SizedBox(height: 8),
              ...app.history.reversed.map(
                (entry) => ListTile(
                  dense: true,
                  leading: const Icon(Icons.history),
                  title: Text(entry.status.label),
                  subtitle: Text(
                    '${DateFormatHelper.formatDateTime(entry.changedAt)}'
                    '${entry.note != null ? " — ${entry.note}" : ""}',
                  ),
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}
