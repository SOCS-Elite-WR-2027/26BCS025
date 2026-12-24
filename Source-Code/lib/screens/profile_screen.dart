import 'package:material_ui/material_ui.dart';

import '../state/app_state.dart';

class ProfileScreen extends StatelessWidget {
  const ProfileScreen({super.key, required this.state});

  final AppState state;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final p = state.profile;
    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        Text('Your Profile', style: theme.textTheme.headlineSmall),
        const SizedBox(height: 16),
        Card(
          child: Padding(
            padding: const EdgeInsets.all(18),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                CircleAvatar(
                  radius: 28,
                  backgroundColor: theme.colorScheme.primaryContainer,
                  child: Text(
                    p.name.isEmpty ? 'S' : p.name[0],
                    style: theme.textTheme.headlineMedium?.copyWith(
                      color: theme.colorScheme.onPrimaryContainer,
                    ),
                  ),
                ),
                const SizedBox(height: 12),
                Text(p.name, style: theme.textTheme.titleLarge),
                Text('${p.branch} · ${p.graduationYear} batch'),
                const SizedBox(height: 12),
                Text('CGPA: ${p.cgpa.toStringAsFixed(2)}'),
                Text('Backlogs: ${p.backlogs}'),
                const SizedBox(height: 12),
                Text(
                  'Eligible for ${state.eligibleDriveCount} of ${state.openDrives.length} open drives',
                  style: theme.textTheme.bodyMedium?.copyWith(
                    color: theme.colorScheme.primary,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }
}
