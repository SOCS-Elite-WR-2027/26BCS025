import 'package:material_ui/material_ui.dart';

import '../models/drive.dart';
import '../models/enums.dart';
import '../state/app_state.dart';
import '../utils/date_format.dart';
import '../utils/eligibility.dart';
import '../widgets/status_chip.dart';

class DriveDetailScreen extends StatelessWidget {
  const DriveDetailScreen({super.key, required this.drive, required this.state});

  final Drive drive;
  final AppState state;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final eligibility = checkEligibility(drive, state.profile);
    final application = state.applicationForDrive(drive.id);

    return Scaffold(
      appBar: AppBar(title: Text(drive.company)),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Card(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(drive.role, style: theme.textTheme.headlineSmall),
                  const SizedBox(height: 6),
                  Text(
                    '${drive.packageLakh.toStringAsFixed(2)} LPA · ${drive.location}',
                    style: theme.textTheme.titleMedium?.copyWith(
                      color: scheme.primary,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  const SizedBox(height: 12),
                  _DetailRow(
                    icon: Icons.event_outlined,
                    label: 'Drive date',
                    value: formatDate(drive.driveDate),
                  ),
                  _DetailRow(
                    icon: Icons.schedule_outlined,
                    label: 'Registration',
                    value: '${formatDate(drive.registrationDeadline)} · ${deadlineLabel(drive.registrationDeadline)}',
                  ),
                  _DetailRow(
                    icon: Icons.school_outlined,
                    label: 'Eligibility',
                    value: '${drive.minCgpa.toStringAsFixed(1)}+ CGPA · ${drive.allowedBranches.join(', ')} · max ${drive.maxBacklogs} backlog(s)',
                  ),
                  const SizedBox(height: 12),
                  Container(
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: (eligibility.eligible ? Colors.green : scheme.error)
                          .withValues(alpha: 0.1),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Icon(
                          eligibility.eligible
                              ? Icons.verified_outlined
                              : Icons.warning_amber_outlined,
                          color: eligibility.eligible ? Colors.green : scheme.error,
                          size: 20,
                        ),
                        const SizedBox(width: 8),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                eligibility.eligible
                                    ? 'You meet this drive’s criteria'
                                    : 'You do not meet this drive’s criteria',
                                style: theme.textTheme.titleSmall?.copyWith(
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
                              if (eligibility.reasons.isNotEmpty) ...[
                                const SizedBox(height: 4),
                                ...eligibility.reasons.map(
                                  (r) => Text(r, style: theme.textTheme.bodySmall),
                                ),
                              ],
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 20),
          Text('About the drive', style: theme.textTheme.titleLarge),
          const SizedBox(height: 8),
          Text(drive.description, style: theme.textTheme.bodyMedium),
          const SizedBox(height: 20),
          Text('Selection rounds', style: theme.textTheme.titleLarge),
          const SizedBox(height: 12),
          ...List.generate(drive.rounds.length, (index) {
            final round = drive.rounds[index];
            final isLast = index == drive.rounds.length - 1;
            return Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Column(
                  children: [
                    CircleAvatar(
                      radius: 14,
                      backgroundColor: scheme.primaryContainer,
                      child: Text(
                        '${index + 1}',
                        style: theme.textTheme.labelMedium?.copyWith(
                          color: scheme.onPrimaryContainer,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                    if (!isLast)
                      Container(
                        width: 2,
                        height: 44,
                        color: scheme.outlineVariant,
                      ),
                  ],
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Padding(
                    padding: const EdgeInsets.only(bottom: 16),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          round.name,
                          style: theme.textTheme.titleMedium?.copyWith(
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                        Text(
                          '${round.type.label} · ${formatDateTime(round.date)}',
                          style: theme.textTheme.bodySmall?.copyWith(
                            color: scheme.onSurfaceVariant,
                          ),
                        ),
                        if (round.notes.isNotEmpty) ...[
                          const SizedBox(height: 4),
                          Text(round.notes, style: theme.textTheme.bodySmall),
                        ],
                      ],
                    ),
                  ),
                ),
              ],
            );
          }),
          const SizedBox(height: 8),
          if (application == null)
            FilledButton.icon(
              onPressed: drive.isOpen
                  ? () async {
                      await state.trackApplication(
                        drive.id,
                        status: ApplicationStatus.applied,
                      );
                      if (context.mounted) {
                        ScaffoldMessenger.of(context).showSnackBar(
                          SnackBar(
                            content: Text('Tracking ${drive.company} application'),
                          ),
                        );
                      }
                    }
                  : null,
              icon: const Icon(Icons.add_task_outlined),
              label: Text(
                drive.isOpen ? 'Track application' : 'Registration closed',
              ),
            )
          else
            Row(
              children: [
                const Text('Application status: '),
                StatusChip(status: application.status),
              ],
            ),
          const SizedBox(height: 24),
        ],
      ),
    );
  }
}

class _DetailRow extends StatelessWidget {
  const _DetailRow({
    required this.icon,
    required this.label,
    required this.value,
  });

  final IconData icon;
  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Padding(
      padding: const EdgeInsets.only(top: 8),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, size: 18, color: theme.colorScheme.primary),
          const SizedBox(width: 8),
          Expanded(
            child: RichText(
              text: TextSpan(
                style: theme.textTheme.bodyMedium,
                children: [
                  TextSpan(
                    text: '$label: ',
                    style: const TextStyle(fontWeight: FontWeight.w600),
                  ),
                  TextSpan(text: value),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
