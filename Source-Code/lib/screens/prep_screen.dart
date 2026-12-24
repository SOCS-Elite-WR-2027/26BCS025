import 'package:material_ui/material_ui.dart';

import '../state/app_state.dart';

class PrepScreen extends StatelessWidget {
  const PrepScreen({super.key, required this.state});

  final AppState state;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final done = state.prepNotes.where((n) => n.isCompleted).length;
    final total = state.prepNotes.length;
    final progress = total == 0 ? 0.0 : done / total;

    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        Text('Preparation Notes', style: theme.textTheme.headlineSmall),
        const SizedBox(height: 4),
        Text('$done of $total topics completed', style: theme.textTheme.bodyMedium),
        const SizedBox(height: 12),
        LinearProgressIndicator(value: progress),
        const SizedBox(height: 16),
        ...state.prepNotes.map((n) => Card(
              margin: const EdgeInsets.only(bottom: 10),
              child: ListTile(
                leading: Icon(
                  n.isCompleted ? Icons.check_circle : Icons.radio_button_unchecked,
                  color: n.isCompleted ? theme.colorScheme.primary : null,
                ),
                title: Text(n.title),
                subtitle: Text('${n.category} · ${n.author}'),
              ),
            )),
      ],
    );
  }
}
