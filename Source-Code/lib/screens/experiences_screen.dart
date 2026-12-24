import 'package:material_ui/material_ui.dart';

import '../state/app_state.dart';

class ExperiencesScreen extends StatelessWidget {
  const ExperiencesScreen({super.key, required this.state});

  final AppState state;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        Text('Interview Experiences', style: theme.textTheme.headlineSmall),
        const SizedBox(height: 4),
        Text(
          '${state.experiences.length} shared by seniors',
          style: theme.textTheme.bodyMedium,
        ),
        const SizedBox(height: 16),
        ...state.experiences.map((e) => Card(
              margin: const EdgeInsets.only(bottom: 10),
              child: ListTile(
                title: Text('${e.company} · ${e.round}'),
                subtitle: Text('${e.role} · ${e.difficulty} · ${e.outcome}'),
                trailing: const Icon(Icons.chevron_right),
              ),
            )),
      ],
    );
  }
}
