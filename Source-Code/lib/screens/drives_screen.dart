import 'package:material_ui/material_ui.dart';

import '../models/drive.dart';
import '../state/app_state.dart';
import '../utils/eligibility.dart';
import '../widgets/drive_card.dart';
import '../widgets/empty_state.dart';
import 'drive_detail_screen.dart';

enum DriveFilter { all, eligible, tracked, open }

class DrivesScreen extends StatefulWidget {
  const DrivesScreen({super.key, required this.state});

  final AppState state;

  @override
  State<DrivesScreen> createState() => _DrivesScreenState();
}

class _DrivesScreenState extends State<DrivesScreen> {
  final _searchController = TextEditingController();
  DriveFilter _filter = DriveFilter.all;
  String _query = '';

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  List<Drive> _visibleDrives() {
    final q = _query.trim().toLowerCase();
    return widget.state.drives.where((d) {
      if (q.isNotEmpty &&
          !'${d.company} ${d.role} ${d.location}'
              .toLowerCase()
              .contains(q)) {
        return false;
      }
      switch (_filter) {
        case DriveFilter.all:
          return true;
        case DriveFilter.eligible:
          return d.isOpen && checkEligibility(d, widget.state.profile).eligible;
        case DriveFilter.tracked:
          return widget.state.applicationForDrive(d.id) != null;
        case DriveFilter.open:
          return d.isOpen;
      }
    }).toList()
      ..sort((a, b) {
        if (a.isOpen != b.isOpen) return a.isOpen ? -1 : 1;
        return a.registrationDeadline.compareTo(b.registrationDeadline);
      });
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final drives = _visibleDrives();
    final eligible = widget.state.eligibleDriveCount;

    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        Text('Never miss a drive', style: theme.textTheme.headlineSmall),
        const SizedBox(height: 4),
        Text(
          '${widget.state.profile.name} · ${widget.state.profile.branch} · ${widget.state.profile.cgpa.toStringAsFixed(1)} CGPA',
          style: theme.textTheme.bodyMedium?.copyWith(
            color: theme.colorScheme.onSurfaceVariant,
          ),
        ),
        const SizedBox(height: 16),
        Wrap(
          spacing: 10,
          runSpacing: 10,
          children: [
            _StatCard(
              label: 'Open drives',
              value: '${widget.state.openDrives.length}',
              icon: Icons.business,
            ),
            _StatCard(
              label: 'Eligible for you',
              value: '$eligible',
              icon: Icons.verified_user_outlined,
            ),
            _StatCard(
              label: 'Applications',
              value: '${widget.state.applications.length}',
              icon: Icons.assignment_outlined,
            ),
            _StatCard(
              label: 'Prep done',
              value: '${widget.state.prepNotes.where((n) => n.isCompleted).length}/${widget.state.prepNotes.length}',
              icon: Icons.checklist,
            ),
          ],
        ),
        const SizedBox(height: 20),
        TextField(
          controller: _searchController,
          onChanged: (value) => setState(() => _query = value),
          decoration: InputDecoration(
            hintText: 'Search company, role or city',
            prefixIcon: const Icon(Icons.search),
            isDense: true,
            border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
          ),
        ),
        const SizedBox(height: 12),
        Wrap(
          spacing: 8,
          children: [
            _FilterChip(
              label: 'All (${widget.state.drives.length})',
              selected: _filter == DriveFilter.all,
              onSelected: () => setState(() => _filter = DriveFilter.all),
            ),
            _FilterChip(
              label: 'Eligible ($eligible)',
              selected: _filter == DriveFilter.eligible,
              onSelected: () => setState(() => _filter = DriveFilter.eligible),
            ),
            _FilterChip(
              label: 'Tracked (${widget.state.applications.length})',
              selected: _filter == DriveFilter.tracked,
              onSelected: () => setState(() => _filter = DriveFilter.tracked),
            ),
            _FilterChip(
              label: 'Open (${widget.state.openDrives.length})',
              selected: _filter == DriveFilter.open,
              onSelected: () => setState(() => _filter = DriveFilter.open),
            ),
          ],
        ),
        const SizedBox(height: 12),
        Text(
          '${drives.length} drive${drives.length == 1 ? '' : 's'}',
          style: theme.textTheme.labelLarge?.copyWith(
            color: theme.colorScheme.onSurfaceVariant,
          ),
        ),
        const SizedBox(height: 8),
        if (drives.isEmpty)
          const EmptyState(
            icon: Icons.search_off,
            title: 'No matching drives',
            message: 'Try a different search or switch the filter.',
          )
        else
          ...drives.map(
            (drive) => DriveCard(
              drive: drive,
              profile: widget.state.profile,
              application: widget.state.applicationForDrive(drive.id),
              onTap: () {
                Navigator.of(context).push(
                  MaterialPageRoute<void>(
                    builder: (_) => DriveDetailScreen(
                      drive: drive,
                      state: widget.state,
                    ),
                  ),
                );
              },
            ),
          ),
      ],
    );
  }
}

class _StatCard extends StatelessWidget {
  const _StatCard({
    required this.label,
    required this.value,
    required this.icon,
  });

  final String label;
  final String value;
  final IconData icon;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return SizedBox(
      width: 160,
      child: Card(
        child: Padding(
          padding: const EdgeInsets.all(14),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Icon(icon, size: 20, color: theme.colorScheme.primary),
              const SizedBox(height: 8),
              Text(value, style: theme.textTheme.headlineMedium),
              Text(
                label,
                style: theme.textTheme.bodySmall?.copyWith(
                  color: theme.colorScheme.onSurfaceVariant,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _FilterChip extends StatelessWidget {
  const _FilterChip({
    required this.label,
    required this.selected,
    required this.onSelected,
  });

  final String label;
  final bool selected;
  final VoidCallback onSelected;

  @override
  Widget build(BuildContext context) {
    return ChoiceChip(
      label: Text(label),
      selected: selected,
      onSelected: (_) => onSelected(),
      visualDensity: VisualDensity.compact,
    );
  }
}
