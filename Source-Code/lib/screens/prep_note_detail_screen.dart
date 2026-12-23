import 'package:flutter/material.dart';

import '../state/campus_place_controller.dart';

/// Reader view for a preparation note with bookmark, read progress, and notes.
class PrepNoteDetailScreen extends StatefulWidget {
  const PrepNoteDetailScreen({
    super.key,
    required this.controller,
    required this.noteId,
  });

  final CampusPlaceController controller;
  final String noteId;

  @override
  State<PrepNoteDetailScreen> createState() => _PrepNoteDetailScreenState();
}

class _PrepNoteDetailScreenState extends State<PrepNoteDetailScreen> {
  late final TextEditingController _privateNoteController;

  @override
  void initState() {
    super.initState();
    final matches =
        widget.controller.prepNotes.where((n) => n.id == widget.noteId);
    final note = matches.isEmpty ? null : matches.first;
    _privateNoteController =
        TextEditingController(text: note?.privateNote ?? '');
  }

  @override
  void dispose() {
    _privateNoteController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: widget.controller,
      builder: (context, _) {
        final matches =
            widget.controller.prepNotes.where((n) => n.id == widget.noteId);
        final note = matches.isEmpty ? null : matches.first;
        if (note == null) {
          return Scaffold(
            appBar: AppBar(title: const Text('Preparation Note')),
            body: const Center(child: Text('Note not found.')),
          );
        }

        return Scaffold(
          appBar: AppBar(
            title: Text(note.title),
            actions: [
              IconButton(
                tooltip:
                    note.isBookmarked ? 'Remove bookmark' : 'Bookmark note',
                icon: Icon(
                  note.isBookmarked ? Icons.bookmark : Icons.bookmark_border,
                ),
                onPressed: () => widget.controller.togglePrepBookmark(note),
              ),
            ],
          ),
          body: ListView(
            padding: const EdgeInsets.all(16),
            children: [
              Text(
                '${note.category} • ${note.sourceType.label}',
                style: Theme.of(context).textTheme.labelLarge,
              ),
              if (note.companyName != null) ...[
                const SizedBox(height: 4),
                Text('Company: ${note.companyName}'),
              ],
              const SizedBox(height: 12),
              Text(note.content),
              const Divider(height: 28),
              SwitchListTile(
                contentPadding: EdgeInsets.zero,
                title: const Text('Mark as Read'),
                subtitle: const Text('Counts toward your preparation progress'),
                value: note.isRead,
                onChanged: (_) => widget.controller.togglePrepRead(note),
              ),
              const SizedBox(height: 12),
              Text(
                'Private Study Notes (Local Only)',
                style: Theme.of(context).textTheme.titleSmall,
              ),
              const SizedBox(height: 8),
              TextField(
                controller: _privateNoteController,
                maxLines: 4,
                decoration: const InputDecoration(
                  hintText: 'Add personal takeaways or revision reminders...',
                ),
              ),
              const SizedBox(height: 12),
              FilledButton.icon(
                onPressed: () async {
                  await widget.controller.savePrepPrivateNote(
                    note,
                    _privateNoteController.text,
                  );
                  if (context.mounted) {
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(content: Text('Private note saved.')),
                    );
                  }
                },
                icon: const Icon(Icons.save_outlined),
                label: const Text('Save Private Note'),
              ),
            ],
          ),
        );
      },
    );
  }
}
