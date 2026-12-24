import 'package:material_ui/material_ui.dart';

import '../state/app_state.dart';
import '../utils/date_format.dart';
import '../utils/eligibility.dart';

class DrivesScreen extends StatelessWidget {
  const DrivesScreen({super.key, required this.state});

  final AppState state;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final drives = state.openDrives;
    final eligible = state.eligibleDriveCount;

    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        Text('Never miss a drive', style: theme.textTheme.headlineSmall),
        const SizedBox(height: 4),
        Text(
          '${state.profile.name} · ${state.profile.branch} · ${state.profile.cgpa.toStringAsFixed(1)} CGPA',
          style: theme.textTheme.bodyMedium?.copyWith(
            color: theme.colorScheme.onSurfaceVariant,
          ),
        ),
        const SizedBox(height: 16),
        Wrap(
          spacing: 10,
          runSpacing: 10,
          children: [
            _StatCard(
              label: 'Open drives',
              value: '${drives.length}',
              icon: Icons.business,
            ),
            _StatCard(
              label: 'Eligible for you',
              value: '$eligible',
              icon: Icons.verified_user_outlined,
            ),
            _StatCard(
              label: 'Applications',
              value: '${state.applications.length}',
              icon: Icons.assignment_outlined,
            ),
            _StatCard(
              label: 'Prep done',
              value: '${state.prepNotes.where((n) => n.isCompleted).length}/${state.prepNotes.length}',
              icon: Icons.checklist,
            ),
          ],
        ),
        const SizedBox(height: 24),
        Text('Upcoming drives', style: theme.textTheme.titleLarge),
        const SizedBox(height: 12),
        ...drives.map((drive) {
          final result = checkEligibility(drive, state.profile);
          return Card(
            margin: const EdgeInsets.only(bottom: 10),
            child: ListTile(
              title: Text(drive.company, style: const TextStyle(fontWeight: FontWeight.w700)),
              subtitle: Text('${drive.role} · ${drive.packageLakh.toStringAsFixed(1)} LPA'),
              trailing: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  Text(
                    deadlineLabel(drive.registrationDeadline),
                    style: theme.textTheme.labelMedium?.copyWith(
                      color: result.eligible
                          ? theme.colorScheme.primary
                          : theme.colorScheme.error,
                    ),
                  ),
                  Text(
                    formatDate(drive.driveDate),
                    style: theme.textTheme.bodySmall,
                  ),
                ],
              ),
            ),
          );
        }),
      ],
    );
  }
}

class _StatCard extends StatelessWidget {
  const _StatCard({
    required this.label,
    required this.value,
    required this.icon,
  });

  final String label;
  final String value;
  final IconData icon;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return SizedBox(
      width: 160,
      child: Card(
        child: Padding(
          padding: const EdgeInsets.all(14),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Icon(icon, size: 20, color: theme.colorScheme.primary),
              const SizedBox(height: 8),
              Text(value, style: theme.textTheme.headlineMedium),
              Text(
                label,
                style: theme.textTheme.bodySmall?.copyWith(
                  color: theme.colorScheme.onSurfaceVariant,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
