import 'package:flutter/material.dart';

import '../state/campus_place_controller.dart';
import 'experience_detail_screen.dart';
import 'experience_form_screen.dart';
import 'prep_note_detail_screen.dart';

/// Senior interview experiences and preparation notes library.
class PreparationScreen extends StatefulWidget {
  const PreparationScreen({super.key, required this.controller});

  final CampusPlaceController controller;

  @override
  State<PreparationScreen> createState() => _PreparationScreenState();
}

class _PreparationScreenState extends State<PreparationScreen> {
  late final TextEditingController _searchController;

  @override
  void initState() {
    super.initState();
    _searchController =
        TextEditingController(text: widget.controller.prepSearchQuery);
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final c = widget.controller;
    final experiences = c.filteredExperiences();
    final notes = c.filteredPrepNotes();

    return DefaultTabController(
      length: 2,
      child: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 12, 16, 8),
            child: TextField(
              controller: _searchController,
              onChanged: c.setPrepSearchQuery,
              decoration: InputDecoration(
                hintText: 'Search experiences and prep notes',
                prefixIcon: const Icon(Icons.search),
                suffixIcon: c.prepSearchQuery.isNotEmpty
                    ? IconButton(
                        tooltip: 'Clear search',
                        icon: const Icon(Icons.clear),
                        onPressed: () {
                          _searchController.clear();
                          c.setPrepSearchQuery('');
                        },
                      )
                    : null,
              ),
            ),
          ),
          const TabBar(
            tabs: [
              Tab(text: 'Senior Experiences'),
              Tab(text: 'Prep Notes'),
            ],
          ),
          Expanded(
            child: TabBarView(
              children: [
                ListView(
                  key: const PageStorageKey<String>('prep_experiences'),
                  padding: const EdgeInsets.all(16),
                  children: [
                    Card(
                      color: Theme.of(context).colorScheme.surfaceContainerHigh,
                      child: const ListTile(
                        leading: Icon(Icons.info_outline),
                        title: Text('Local Demonstration Mode'),
                        subtitle: Text(
                          'Sample entries are fictional. Submissions stay on this device and are not shared across devices.',
                        ),
                      ),
                    ),
                    const SizedBox(height: 8),
                    Align(
                      alignment: Alignment.centerRight,
                      child: FilledButton.icon(
                        onPressed: () {
                          Navigator.of(context).push(
                            MaterialPageRoute<void>(
                              builder: (_) =>
                                  ExperienceFormScreen(controller: c),
                            ),
                          );
                        },
                        icon: const Icon(Icons.add),
                        label: const Text('Add Local Demo Experience'),
                      ),
                    ),
                    const SizedBox(height: 12),
                    ...experiences.map(
                      (exp) => Card(
                        child: ListTile(
                          leading: const Icon(Icons.forum_outlined),
                          title: Text('${exp.companyName} — ${exp.role}'),
                          subtitle: Text(
                            '${exp.roundName} (${exp.year}) • ${exp.displayAuthor}\n${exp.sourceType.label}',
                          ),
                          isThreeLine: true,
                          trailing: const Icon(Icons.chevron_right),
                          onTap: () {
                            Navigator.of(context).push(
                              MaterialPageRoute<void>(
                                builder: (_) =>
                                    ExperienceDetailScreen(experience: exp),
                              ),
                            );
                          },
                        ),
                      ),
                    ),
                  ],
                ),
                ListView(
                  key: const PageStorageKey<String>('prep_notes'),
                  padding: const EdgeInsets.all(16),
                  children: [
                    Wrap(
                      spacing: 8,
                      children: [
                        FilterChip(
                          label: const Text('Bookmarked Only'),
                          selected: c.showBookmarkedOnly,
                          onSelected: c.setShowBookmarkedOnly,
                        ),
                        FilterChip(
                          label: const Text('General'),
                          selected: c.selectedPrepCategory == 'General',
                          onSelected: (sel) =>
                              c.setSelectedPrepCategory(sel ? 'General' : null),
                        ),
                        FilterChip(
                          label: const Text('Company-Specific'),
                          selected:
                              c.selectedPrepCategory == 'Company-Specific',
                          onSelected: (sel) => c.setSelectedPrepCategory(
                            sel ? 'Company-Specific' : null,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 8),
                    Text(
                      'Reading progress: ${c.readPrepNotesCount}/${c.prepNotes.length} completed • '
                      '${c.bookmarkedPrepNotesCount} bookmarked',
                      style: Theme.of(context).textTheme.bodySmall,
                    ),
                    const SizedBox(height: 8),
                    ...notes.map(
                      (note) => Card(
                        child: ListTile(
                          leading: Icon(
                            note.isRead
                                ? Icons.check_circle
                                : Icons.article_outlined,
                          ),
                          title: Text(note.title),
                          subtitle: Text(
                            '${note.category} • ${note.sourceType.label}',
                          ),
                          trailing: IconButton(
                            tooltip: note.isBookmarked
                                ? 'Remove bookmark'
                                : 'Bookmark note',
                            icon: Icon(
                              note.isBookmarked
                                  ? Icons.bookmark
                                  : Icons.bookmark_border,
                            ),
                            onPressed: () => c.togglePrepBookmark(note),
                          ),
                          onTap: () {
                            Navigator.of(context).push(
                              MaterialPageRoute<void>(
                                builder: (_) => PrepNoteDetailScreen(
                                  controller: c,
                                  noteId: note.id,
                                ),
                              ),
                            );
                          },
                        ),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
