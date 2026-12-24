import 'package:material_ui/material_ui.dart';

import '../models/experience.dart';
import '../state/app_state.dart';
import '../widgets/empty_state.dart';
import '../widgets/experience_card.dart';

class ExperiencesScreen extends StatefulWidget {
  const ExperiencesScreen({super.key, required this.state});

  final AppState state;

  @override
  State<ExperiencesScreen> createState() => _ExperiencesScreenState();
}

class _ExperiencesScreenState extends State<ExperiencesScreen> {
  final _search = TextEditingController();
  String _query = '';
  String _difficulty = 'All';
  String? _expandedId;

  static const _difficulties = ['All', 'Easy', 'Medium', 'Hard'];

  @override
  void dispose() {
    _search.dispose();
    super.dispose();
  }

  List<Experience> get _visible {
    final q = _query.trim().toLowerCase();
    return widget.state.experiences.where((e) {
      if (_difficulty != 'All' &&
          e.difficulty.toLowerCase() != _difficulty.toLowerCase()) {
        return false;
      }
      if (q.isEmpty) return true;
      return '${e.company} ${e.role} ${e.round} ${e.tags.join(' ')} ${e.body}'
          .toLowerCase()
          .contains(q);
    }).toList();
  }

  Future<void> _shareExperience(BuildContext context) async {
    final company = TextEditingController();
    final role = TextEditingController();
    final round = TextEditingController();
    final outcome = TextEditingController(text: 'Selected');
    final author = TextEditingController(text: widget.state.profile.name);
    final tags = TextEditingController();
    final body = TextEditingController();
    String difficulty = 'Medium';

    final saved = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => StatefulBuilder(
        builder: (context, setDialogState) => AlertDialog(
          title: const Text('Share an interview experience'),
          content: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                TextField(
                  controller: company,
                  decoration: const InputDecoration(
                    labelText: 'Company',
                    border: OutlineInputBorder(),
                  ),
                ),
                const SizedBox(height: 10),
                TextField(
                  controller: role,
                  decoration: const InputDecoration(
                    labelText: 'Role',
                    border: OutlineInputBorder(),
                  ),
                ),
                const SizedBox(height: 10),
                TextField(
                  controller: round,
                  decoration: const InputDecoration(
                    labelText: 'Round (e.g. Technical Interview)',
                    border: OutlineInputBorder(),
                  ),
                ),
                const SizedBox(height: 10),
                Wrap(
                  spacing: 8,
                  children: ['Easy', 'Medium', 'Hard'].map((d) {
                    return ChoiceChip(
                      label: Text(d),
                      selected: difficulty == d,
                      onSelected: (_) =>
                          setDialogState(() => difficulty = d),
                      visualDensity: VisualDensity.compact,
                    );
                  }).toList(),
                ),
                const SizedBox(height: 10),
                TextField(
                  controller: outcome,
                  decoration: const InputDecoration(
                    labelText: 'Outcome',
                    border: OutlineInputBorder(),
                  ),
                ),
                const SizedBox(height: 10),
                TextField(
                  controller: author,
                  decoration: const InputDecoration(
                    labelText: 'Shared by',
                    border: OutlineInputBorder(),
                  ),
                ),
                const SizedBox(height: 10),
                TextField(
                  controller: tags,
                  decoration: const InputDecoration(
                    labelText: 'Tags (comma separated)',
                    border: OutlineInputBorder(),
                  ),
                ),
                const SizedBox(height: 10),
                TextField(
                  controller: body,
                  maxLines: 5,
                  decoration: const InputDecoration(
                    labelText: 'What happened in the interview?',
                    border: OutlineInputBorder(),
                  ),
                ),
              ],
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(dialogContext).pop(false),
              child: const Text('Cancel'),
            ),
            FilledButton(
              onPressed: () {
                if (company.text.trim().isEmpty ||
                    body.text.trim().isEmpty) {
                  return;
                }
                Navigator.of(dialogContext).pop(true);
              },
              child: const Text('Share'),
            ),
          ],
        ),
      ),
    );
    if (saved != true || !context.mounted) return;

    await widget.state.addExperience(
      company: company.text,
      role: role.text.isEmpty ? 'Not specified' : role.text,
      round: round.text.isEmpty ? 'Interview' : round.text,
      difficulty: difficulty,
      outcome: outcome.text,
      body: body.text,
      author: author.text,
      tags: tags.text
          .split(',')
          .map((t) => t.trim())
          .where((t) => t.isNotEmpty)
          .toList(),
    );
    if (context.mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Experience shared offline')),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final items = _visible;

    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        Row(
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('Interview Experiences', style: theme.textTheme.headlineSmall),
                  const SizedBox(height: 4),
                  Text(
                    '${widget.state.experiences.length} shared by seniors',
                    style: theme.textTheme.bodyMedium?.copyWith(
                      color: theme.colorScheme.onSurfaceVariant,
                    ),
                  ),
                ],
              ),
            ),
            FilledButton.icon(
              onPressed: () => _shareExperience(context),
              icon: const Icon(Icons.add, size: 18),
              label: const Text('Share'),
            ),
          ],
        ),
        const SizedBox(height: 16),
        TextField(
          controller: _search,
          onChanged: (value) => setState(() => _query = value),
          decoration: InputDecoration(
            hintText: 'Search company, round or topic',
            prefixIcon: const Icon(Icons.search),
            isDense: true,
            border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
          ),
        ),
        const SizedBox(height: 12),
        Wrap(
          spacing: 8,
          children: _difficulties
              .map(
                (d) => ChoiceChip(
                  label: Text(d),
                  selected: _difficulty == d,
                  onSelected: (_) => setState(() => _difficulty = d),
                  visualDensity: VisualDensity.compact,
                ),
              )
              .toList(),
        ),
        const SizedBox(height: 12),
        if (items.isEmpty)
          const EmptyState(
            icon: Icons.forum_outlined,
            title: 'No experiences found',
            message: 'Try another filter, or share your own interview story.',
          )
        else
          ...items.map(
            (e) => ExperienceCard(
              experience: e,
              expanded: _expandedId == e.id,
              onToggleExpand: () => setState(() {
                _expandedId = _expandedId == e.id ? null : e.id;
              }),
              onHelpful: () => widget.state.toggleHelpful(e.id),
            ),
          ),
      ],
    );
  }
}
