import 'package:material_ui/material_ui.dart';

import '../models/application.dart';
import '../models/drive.dart';
import '../models/enums.dart';
import '../utils/date_format.dart';
import 'status_chip.dart';

class ApplicationCard extends StatelessWidget {
  const ApplicationCard({
    super.key,
    required this.application,
    required this.drive,
    required this.onStatusChanged,
    required this.onEditNotes,
    required this.onDelete,
  });

  final Application application;
  final Drive drive;
  final ValueChanged<ApplicationStatus> onStatusChanged;
  final VoidCallback onEditNotes;
  final VoidCallback onDelete;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final next = _nextStatus(application.status);

    return Card(
      margin: const EdgeInsets.only(bottom: 10),
      child: Padding(
        padding: const EdgeInsets.all(14),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                CircleAvatar(
                  backgroundColor: theme.colorScheme.primaryContainer,
                  child: Text(
                    drive.company[0],
                    style: TextStyle(
                      fontWeight: FontWeight.bold,
                      color: theme.colorScheme.onPrimaryContainer,
                    ),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        drive.company,
                        style: theme.textTheme.titleMedium?.copyWith(
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      Text(drive.role, style: theme.textTheme.bodyMedium),
                      Text(
                        'Applied ${formatDate(application.appliedOn)} · Updated ${formatDate(application.updatedAt)}',
                        style: theme.textTheme.bodySmall?.copyWith(
                          color: theme.colorScheme.onSurfaceVariant,
                        ),
                      ),
                    ],
                  ),
                ),
                StatusChip(status: application.status),
              ],
            ),
            if (application.notes.isNotEmpty) ...[
              const SizedBox(height: 10),
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(10),
                decoration: BoxDecoration(
                  color: theme.colorScheme.surfaceContainerHighest
                      .withValues(alpha: 0.5),
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Text(
                  application.notes,
                  style: theme.textTheme.bodySmall,
                ),
              ),
            ],
            const SizedBox(height: 10),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              crossAxisAlignment: WrapCrossAlignment.center,
              children: [
                if (next != null)
                  OutlinedButton.icon(
                    onPressed: () => onStatusChanged(next),
                    icon: const Icon(Icons.arrow_forward, size: 16),
                    label: Text('Move to ${next.label}'),
                    style: OutlinedButton.styleFrom(
                      visualDensity: VisualDensity.compact,
                    ),
                  ),
                PopupMenuButton<ApplicationStatus>(
                  tooltip: 'Change status',
                  onSelected: onStatusChanged,
                  itemBuilder: (context) => ApplicationStatus.values
                      .map(
                        (s) => PopupMenuItem<ApplicationStatus>(
                          value: s,
                          child: Row(
                            children: [
                              Icon(
                                Icons.circle,
                                size: 10,
                                color: statusColor(s, theme.colorScheme),
                              ),
                              const SizedBox(width: 8),
                              Text(s.label),
                            ],
                          ),
                        ),
                      )
                      .toList(),
                  child: OutlinedButton(
                    onPressed: () {},
                    child: const Text('Set status'),
                  ),
                ),
                TextButton.icon(
                  onPressed: onEditNotes,
                  icon: const Icon(Icons.edit_note_outlined, size: 18),
                  label: const Text('Notes'),
                ),
                TextButton.icon(
                  onPressed: onDelete,
                  icon: const Icon(Icons.delete_outline, size: 18),
                  label: const Text('Remove'),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

ApplicationStatus? _nextStatus(ApplicationStatus current) {
  const pipeline = [
    ApplicationStatus.saved,
    ApplicationStatus.applied,
    ApplicationStatus.shortlisted,
    ApplicationStatus.interview,
    ApplicationStatus.offer,
  ];
  final index = pipeline.indexOf(current);
  if (index == -1 || index == pipeline.length - 1) return null;
  return pipeline[index + 1];
}
