import 'package:material_ui/material_ui.dart';

import '../models/enums.dart';

Color statusColor(ApplicationStatus status, ColorScheme scheme) {
  switch (status) {
    case ApplicationStatus.saved:
      return scheme.secondary;
    case ApplicationStatus.applied:
      return scheme.primary;
    case ApplicationStatus.shortlisted:
      return Colors.orange;
    case ApplicationStatus.interview:
      return Colors.deepPurple;
    case ApplicationStatus.offer:
      return Colors.green;
    case ApplicationStatus.rejected:
      return scheme.error;
  }
}

class StatusChip extends StatelessWidget {
  const StatusChip({super.key, required this.status});

  final ApplicationStatus status;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final color = statusColor(status, scheme);
    return Chip(
      avatar: CircleAvatar(
        backgroundColor: color,
        radius: 4,
      ),
      label: Text(
        status.label,
        style: TextStyle(
          fontSize: 11,
          fontWeight: FontWeight.w600,
          color: color,
        ),
      ),
      backgroundColor: color.withValues(alpha: 0.12),
      side: BorderSide.none,
      visualDensity: VisualDensity.compact,
      padding: const EdgeInsets.symmetric(horizontal: 4),
    );
  }
}
