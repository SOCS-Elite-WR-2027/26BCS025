import 'package:material_ui/material_ui.dart';

import '../state/app_state.dart';
import '../widgets/empty_state.dart';
import '../widgets/prep_note_card.dart';

enum PrepFilter { all, remaining, done, shared, personal }

class PrepScreen extends StatefulWidget {
  const PrepScreen({super.key, required this.state});

  final AppState state;

  @override
  State<PrepScreen> createState() => _PrepScreenState();
}

class _PrepScreenState extends State<PrepScreen> {
  PrepFilter _filter = PrepFilter.all;

  static const _filterLabels = ['All', 'To do', 'Done', 'Shared', 'Personal'];
  static const _categories = [
    'Coding',
    'Aptitude',
    'Core Subjects',
    'HR',
    'Profile',
    'Personal',
  ];

  Future<void> _addNote(BuildContext context) async {
    final title = TextEditingController();
    final body = TextEditingController();
    String category = 'Coding';
    bool isPersonal = false;

    final saved = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => StatefulBuilder(
        builder: (context, setDialogState) => AlertDialog(
          title: const Text('Add preparation note'),
          content: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                TextField(
                  controller: title,
                  decoration: const InputDecoration(
                    labelText: 'Topic or title',
                    border: OutlineInputBorder(),
                  ),
                ),
                const SizedBox(height: 10),
                Wrap(
                  spacing: 8,
                  children: _categories
                      .map(
                        (c) => ChoiceChip(
                          label: Text(c),
                          selected: category == c,
                          onSelected: (_) =>
                              setDialogState(() => category = c),
                          visualDensity: VisualDensity.compact,
                        ),
                      )
                      .toList(),
                ),
                const SizedBox(height: 10),
                TextField(
                  controller: body,
                  maxLines: 4,
                  decoration: const InputDecoration(
                    labelText: 'Notes / checklist details',
                    border: OutlineInputBorder(),
                  ),
                ),
                SwitchListTile(
                  contentPadding: EdgeInsets.zero,
                  title: const Text('Keep personal'),
                  subtitle: const Text('Only visible on your device'),
                  value: isPersonal,
                  onChanged: (value) =>
                      setDialogState(() => isPersonal = value),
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
                if (title.text.trim().isEmpty) return;
                Navigator.of(dialogContext).pop(true);
              },
              child: const Text('Add'),
            ),
          ],
        ),
      ),
    );
    if (saved != true || !context.mounted) return;

    await widget.state.addPrepNote(
      title: title.text,
      category: category,
      body: body.text,
      isPersonal: isPersonal || category == 'Personal',
    );
    if (context.mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Preparation note saved offline')),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final notes = widget.state.prepNotes;
    final done = notes.where((n) => n.isCompleted).length;
    final progress = notes.isEmpty ? 0.0 : done / notes.length;

    final visible = notes.where((n) {
      switch (_filter) {
        case PrepFilter.all:
          return true;
        case PrepFilter.remaining:
          return !n.isCompleted;
        case PrepFilter.done:
          return n.isCompleted;
        case PrepFilter.shared:
          return !n.isPersonal;
        case PrepFilter.personal:
          return n.isPersonal;
      }
    }).toList()
      ..sort((a, b) {
        if (a.isCompleted != b.isCompleted) {
          return a.isCompleted ? 1 : -1;
        }
        return 0;
      });

    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        Row(
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('Preparation Notes', style: theme.textTheme.headlineSmall),
                  const SizedBox(height: 4),
                  Text(
                    '$done of ${notes.length} topics completed · ${(progress * 100).round()}%',
                    style: theme.textTheme.bodyMedium?.copyWith(
                      color: theme.colorScheme.onSurfaceVariant,
                    ),
                  ),
                ],
              ),
            ),
            FilledButton.icon(
              onPressed: () => _addNote(context),
              icon: const Icon(Icons.add, size: 18),
              label: const Text('Add'),
            ),
          ],
        ),
        const SizedBox(height: 14),
        ClipRRect(
          borderRadius: BorderRadius.circular(8),
          child: LinearProgressIndicator(value: progress, minHeight: 10),
        ),
        const SizedBox(height: 14),
        SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          child: Row(
            children: [
              for (var i = 0; i < _filterLabels.length; i++) ...[
                if (i > 0) const SizedBox(width: 8),
                ChoiceChip(
                  label: Text(_filterLabels[i]),
                  selected: _filter.index == i,
                  onSelected: (_) =>
                      setState(() => _filter = PrepFilter.values[i]),
                  visualDensity: VisualDensity.compact,
                ),
              ],
            ],
          ),
        ),
        const SizedBox(height: 12),
        if (visible.isEmpty)
          const EmptyState(
            icon: Icons.menu_book_outlined,
            title: 'No notes in this view',
            message: 'Add a new note or switch the filter.',
          )
        else
          ...visible.map(
            (note) => PrepNoteCard(
              note: note,
              onToggle: () => widget.state.togglePrepNote(note.id),
              onDelete: () => widget.state.deletePrepNote(note.id),
            ),
          ),
      ],
    );
  }
}
