import 'package:material_ui/material_ui.dart';

import '../models/enums.dart';
import '../state/app_state.dart';
import '../utils/date_format.dart';

class ApplicationsScreen extends StatelessWidget {
  const ApplicationsScreen({super.key, required this.state});

  final AppState state;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        Text('My Applications', style: theme.textTheme.headlineSmall),
        const SizedBox(height: 4),
        Text(
          '${state.applications.length} tracked · ${state.statusCounts[ApplicationStatus.shortlisted] ?? 0} shortlisted',
          style: theme.textTheme.bodyMedium,
        ),
        const SizedBox(height: 16),
        ...state.applications.map((app) {
          final drive = state.driveById(app.driveId);
          return Card(
            margin: const EdgeInsets.only(bottom: 10),
            child: ListTile(
              title: Text(drive?.company ?? app.driveId),
              subtitle: Text(
                '${drive?.role ?? ''} · Applied ${formatDate(app.appliedOn)}',
              ),
              trailing: Chip(
                label: Text(app.status.label),
                visualDensity: VisualDensity.compact,
              ),
            ),
          );
        }),
      ],
    );
  }
}
