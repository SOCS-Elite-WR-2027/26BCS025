import 'package:flutter/material.dart';

import '../state/campus_place_controller.dart';
import '../widgets/readiness_summary_chart.dart';

/// Placement readiness overview calculated strictly from real local records.
class ReadinessDashboardScreen extends StatelessWidget {
  const ReadinessDashboardScreen({super.key, required this.controller});

  final CampusPlaceController controller;

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: controller,
      builder: (context, _) {
        final counts = controller.applicationCountsByStatus();
        final upcomingRounds = controller.upcomingRounds();
        final readNotes = controller.readPrepNotesCount;
        final totalNotes = controller.prepNotes.length;

        return Scaffold(
          appBar: AppBar(title: const Text('Placement Readiness')),
          body: ListView(
            padding: const EdgeInsets.all(16),
            children: [
              Card(
                color: Theme.of(context).colorScheme.surfaceContainerHigh,
                child: const ListTile(
                  leading: Icon(Icons.info_outline),
                  title: Text('Factual Local Totals Only'),
                  subtitle: Text(
                    'All numbers come directly from your stored SQLite records. '
                    'CampusPlace does not predict hiring outcomes or guarantee placement.',
                  ),
                ),
              ),
              const SizedBox(height: 16),
              Text(
                'Applications by Status (${controller.applications.length} total)',
                style: Theme.of(context).textTheme.titleMedium,
              ),
              const SizedBox(height: 8),
              ReadinessSummaryChart(countsByLabel: counts),
              const Divider(height: 28),
              ListTile(
                leading: const Icon(Icons.event_note_outlined),
                title: const Text('Upcoming Interview Rounds'),
                trailing: Text(
                  '${upcomingRounds.length}',
                  style: Theme.of(context).textTheme.titleMedium,
                ),
              ),
              ListTile(
                leading: const Icon(Icons.menu_book_outlined),
                title: const Text('Preparation Notes Read'),
                trailing: Text(
                  '$readNotes / $totalNotes',
                  style: Theme.of(context).textTheme.titleMedium,
                ),
              ),
              ListTile(
                leading: const Icon(Icons.bookmark_outline),
                title: const Text('Bookmarked Prep Notes'),
                trailing: Text(
                  '${controller.bookmarkedPrepNotesCount}',
                  style: Theme.of(context).textTheme.titleMedium,
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}
