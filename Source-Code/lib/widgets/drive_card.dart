import 'package:flutter/material.dart';

import '../models/application_record.dart';
import '../models/eligibility_rule.dart';
import '../models/placement_drive.dart';
import '../services/date_format_helper.dart';
import 'status_badge.dart';

/// Summary card for a placement drive with source, eligibility, and stale labels.
class DriveCard extends StatelessWidget {
  const DriveCard({
    super.key,
    required this.drive,
    required this.eligibilityStatus,
    this.applicationStatus,
    this.onTap,
  });

  final PlacementDrive drive;
  final EligibilityStatus eligibilityStatus;
  final ApplicationStatus? applicationStatus;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final now = DateTime.now();
    final isExpired = drive.isArchived || drive.isExpiredAt(now);
    final isStale = drive.isStaleAt(now);

    final (icon, label, bg, fg) = switch (eligibilityStatus) {
      EligibilityStatus.eligible => (
          Icons.check_circle_outline,
          'Eligible',
          scheme.primaryContainer,
          scheme.onPrimaryContainer,
        ),
      EligibilityStatus.notEligible => (
          Icons.cancel_outlined,
          'Not Eligible',
          scheme.errorContainer,
          scheme.onErrorContainer,
        ),
      EligibilityStatus.needsVerification => (
          Icons.help_outline,
          'Needs Verification',
          scheme.secondaryContainer,
          scheme.onSecondaryContainer,
        ),
    };

    return Card(
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(12),
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Expanded(
                    child: Text(
                      drive.companyName,
                      style: Theme.of(context).textTheme.titleMedium,
                    ),
                  ),
                  if (isExpired)
                    StatusBadge(
                      icon: Icons.archive_outlined,
                      label: 'Expired',
                      backgroundColor: scheme.surfaceContainerHighest,
                      foregroundColor: scheme.onSurfaceVariant,
                    ),
                ],
              ),
              const SizedBox(height: 4),
              Text(
                '${drive.role} • ${drive.location} • ${drive.packageSummary}',
                style: Theme.of(context).textTheme.bodyMedium,
              ),
              const SizedBox(height: 6),
              Text(
                'Deadline: ${DateFormatHelper.formatDate(drive.deadlineAt)}  |  '
                'Drive: ${DateFormatHelper.formatDate(drive.driveAt)}',
                style: Theme.of(context).textTheme.bodySmall,
              ),
              const SizedBox(height: 12),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: [
                  StatusBadge(
                    icon: icon,
                    label: label,
                    backgroundColor: bg,
                    foregroundColor: fg,
                  ),
                  StatusBadge(
                    icon: drive.sourceType == DriveSourceType.official
                        ? Icons.verified_outlined
                        : Icons.science_outlined,
                    label: drive.sourceType == DriveSourceType.official
                        ? 'Official'
                        : 'Sample Demo',
                    backgroundColor: scheme.surfaceContainerHighest,
                    foregroundColor: scheme.onSurfaceVariant,
                  ),
                  if (applicationStatus != null)
                    StatusBadge(
                      icon: Icons.person_pin_outlined,
                      label: '${applicationStatus!.label} (Self-Reported)',
                      backgroundColor: scheme.tertiaryContainer,
                      foregroundColor: scheme.onTertiaryContainer,
                    ),
                  if (isStale)
                    StatusBadge(
                      icon: Icons.schedule_outlined,
                      label: 'Verify Currency (>14d)',
                      backgroundColor: scheme.surfaceContainerHigh,
                      foregroundColor: scheme.onSurfaceVariant,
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
