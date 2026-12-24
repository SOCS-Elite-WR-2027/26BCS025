import 'package:material_ui/material_ui.dart';

import '../models/application.dart';
import '../models/enums.dart';
import '../state/app_state.dart';
import '../widgets/application_card.dart';
import '../widgets/empty_state.dart';
import '../widgets/form_fields.dart';
import '../widgets/status_chip.dart';

enum ApplicationFilter { all, active, shortlisted, offer, rejected }

class ApplicationsScreen extends StatefulWidget {
  const ApplicationsScreen({super.key, required this.state});

  final AppState state;

  @override
  State<ApplicationsScreen> createState() => _ApplicationsScreenState();
}

class _ApplicationsScreenState extends State<ApplicationsScreen> {
  ApplicationFilter _filter = ApplicationFilter.all;

  static const _filterLabels = ['All', 'Active', 'Interview track', 'Offers', 'Rejected'];

  AppState get _state => widget.state;

  Future<void> _addApplication(BuildContext context) async {
    final untracked = _state.openDrives
        .where((d) => _state.applicationForDrive(d.id) == null)
        .toList();
    if (untracked.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('All open drives are already tracked')),
      );
      return;
    }
    final chosen = await showModalBottomSheet<String>(
      context: context,
      showDragHandle: true,
      builder: (sheetContext) => SafeArea(
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            Text('Track a drive', style: Theme.of(sheetContext).textTheme.titleLarge),
            const SizedBox(height: 8),
            ...untracked.map(
              (d) => ListTile(
                title: Text(d.company),
                subtitle: Text('${d.role} · ${d.packageLakh.toStringAsFixed(1)} LPA'),
                onTap: () => Navigator.of(sheetContext).pop(d.id),
              ),
            ),
          ],
        ),
      ),
    );
    if (chosen == null || !context.mounted) return;
    await _state.trackApplication(chosen, status: ApplicationStatus.applied);
    final drive = _state.driveById(chosen);
    if (context.mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Tracking ${drive?.company ?? 'drive'} application')),
      );
    }
  }

  Future<void> _editNotes(
    BuildContext context,
    Application application,
  ) async {
    final notes = await showTextDialog(
      context,
      title: 'Application notes',
      label: 'Notes',
      initialValue: application.notes,
      maxLines: 4,
    );
    if (notes == null) return;
    await _state.updateApplication(application.id, notes: notes);
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final counts = _state.statusCounts;
    final apps = _state.applications.reversed.toList();
    final filtered = apps.where((app) {
      switch (_filter) {
        case ApplicationFilter.all:
          return true;
        case ApplicationFilter.active:
          return app.status != ApplicationStatus.offer &&
              app.status != ApplicationStatus.rejected;
        case ApplicationFilter.shortlisted:
          return app.status == ApplicationStatus.shortlisted ||
              app.status == ApplicationStatus.interview;
        case ApplicationFilter.offer:
          return app.status == ApplicationStatus.offer;
        case ApplicationFilter.rejected:
          return app.status == ApplicationStatus.rejected;
      }
    }).toList();

    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        Row(
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('My Applications', style: theme.textTheme.headlineSmall),
                  const SizedBox(height: 4),
                  Text(
                    '${apps.length} tracked · ${_state.activeApplications.length} active',
                    style: theme.textTheme.bodyMedium?.copyWith(
                      color: theme.colorScheme.onSurfaceVariant,
                    ),
                  ),
                ],
              ),
            ),
            FilledButton.icon(
              onPressed: () => _addApplication(context),
              icon: const Icon(Icons.add, size: 18),
              label: const Text('Add'),
            ),
          ],
        ),
        const SizedBox(height: 16),
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: ApplicationStatus.values
              .map(
                (s) => _CountChip(
                  label: s.label,
                  count: counts[s] ?? 0,
                  color: statusColor(s, theme.colorScheme),
                ),
              )
              .toList(),
        ),
        const SizedBox(height: 16),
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
                      setState(() => _filter = ApplicationFilter.values[i]),
                  visualDensity: VisualDensity.compact,
                ),
              ],
            ],
          ),
        ),
        const SizedBox(height: 12),
        if (filtered.isEmpty)
          const EmptyState(
            icon: Icons.assignment_outlined,
            title: 'No applications here',
            message: 'Track a drive or switch filters to see your pipeline.',
          )
        else
          ...filtered.map((app) {
            final drive = _state.driveById(app.driveId);
            if (drive == null) return const SizedBox.shrink();
            return ApplicationCard(
              application: app,
              drive: drive,
              onStatusChanged: (status) =>
                  _state.updateApplication(app.id, status: status),
              onEditNotes: () => _editNotes(context, app),
              onDelete: () => _state.deleteApplication(app.id),
            );
          }),
      ],
    );
  }
}

class _CountChip extends StatelessWidget {
  const _CountChip({
    required this.label,
    required this.count,
    required this.color,
  });

  final String label;
  final int count;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.12),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(
            '$count',
            style: Theme.of(context).textTheme.titleMedium?.copyWith(
                  color: color,
                  fontWeight: FontWeight.w700,
                ),
          ),
          const SizedBox(width: 6),
          Text(label, style: Theme.of(context).textTheme.labelMedium),
        ],
      ),
    );
  }
}
