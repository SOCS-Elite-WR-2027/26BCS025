import 'package:material_ui/material_ui.dart';

import '../models/application.dart';
import '../models/drive.dart';
import '../models/student_profile.dart';
import '../utils/date_format.dart';
import '../utils/eligibility.dart';
import 'status_chip.dart';

class DriveCard extends StatelessWidget {
  const DriveCard({
    super.key,
    required this.drive,
    required this.profile,
    this.application,
    required this.onTap,
  });

  final Drive drive;
  final StudentProfile profile;
  final Application? application;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final eligibility = checkEligibility(drive, profile);

    return Card(
      margin: const EdgeInsets.only(bottom: 10),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(16),
        child: Padding(
          padding: const EdgeInsets.all(14),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  CircleAvatar(
                    backgroundColor: scheme.primaryContainer,
                    child: Text(
                      drive.company[0],
                      style: TextStyle(
                        fontWeight: FontWeight.bold,
                        color: scheme.onPrimaryContainer,
                      ),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            Expanded(
                              child: Text(
                                drive.company,
                                style: theme.textTheme.titleMedium?.copyWith(
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
                            ),
                            if (application != null)
                              StatusChip(status: application!.status),
                          ],
                        ),
                        const SizedBox(height: 2),
                        Text(drive.role, style: theme.textTheme.bodyMedium),
                        const SizedBox(height: 4),
                        Text(
                          '${drive.packageLakh.toStringAsFixed(2)} LPA · ${drive.location}',
                          style: theme.textTheme.bodySmall?.copyWith(
                            color: scheme.onSurfaceVariant,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: [
                  _InfoChip(
                    icon: eligibility.eligible
                        ? Icons.check_circle_outline
                        : Icons.info_outline,
                    label: eligibility.eligible ? 'Eligible' : 'Not eligible',
                    color: eligibility.eligible ? Colors.green : scheme.error,
                  ),
                  _InfoChip(
                    icon: Icons.event_outlined,
                    label: 'Drive ${formatDate(drive.driveDate)}',
                    color: scheme.onSurfaceVariant,
                  ),
                  _InfoChip(
                    icon: Icons.schedule_outlined,
                    label: drive.isOpen
                        ? deadlineLabel(drive.registrationDeadline)
                        : 'Registration closed',
                    color: drive.isOpen ? scheme.primary : scheme.error,
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _InfoChip extends StatelessWidget {
  const _InfoChip({
    required this.icon,
    required this.label,
    required this.color,
  });

  final IconData icon;
  final String label;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.1),
        borderRadius: BorderRadius.circular(8),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 14, color: color),
          const SizedBox(width: 4),
          Text(
            label,
            style: Theme.of(context).textTheme.labelSmall?.copyWith(
                  color: color,
                  fontWeight: FontWeight.w600,
                ),
          ),
        ],
      ),
    );
  }
}
