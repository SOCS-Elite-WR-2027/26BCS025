import 'package:material_ui/material_ui.dart';

import '../models/enums.dart';
import '../state/app_state.dart';
import '../utils/eligibility.dart';

class ProfileScreen extends StatelessWidget {
  const ProfileScreen({super.key, required this.state});

  final AppState state;

  static const _branches = [
    'CSE',
    'IT',
    'ECE',
    'EEE',
    'ME',
    'Civil',
    'Other',
  ];

  Future<void> _editProfile(BuildContext context) async {
    final p = state.profile;
    final name = TextEditingController(text: p.name);
    final cgpa = TextEditingController(text: p.cgpa.toStringAsFixed(2));
    final year = TextEditingController(text: p.graduationYear.toString());
    final backlogs = TextEditingController(text: p.backlogs.toString());
    String branch = _branches.contains(p.branch) ? p.branch : 'Other';

    final saved = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => StatefulBuilder(
        builder: (context, setDialogState) => AlertDialog(
          title: const Text('Edit your profile'),
          content: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                TextField(
                  controller: name,
                  decoration: const InputDecoration(
                    labelText: 'Full name',
                    border: OutlineInputBorder(),
                  ),
                ),
                const SizedBox(height: 10),
                DropdownButtonFormField<String>(
                  initialValue: branch,
                  decoration: const InputDecoration(
                    labelText: 'Branch',
                    border: OutlineInputBorder(),
                  ),
                  items: _branches
                      .map(
                        (b) => DropdownMenuItem<String>(
                          value: b,
                          child: Text(b),
                        ),
                      )
                      .toList(),
                  onChanged: (value) =>
                      setDialogState(() => branch = value ?? branch),
                ),
                const SizedBox(height: 10),
                TextField(
                  controller: cgpa,
                  keyboardType: TextInputType.number,
                  decoration: const InputDecoration(
                    labelText: 'CGPA',
                    border: OutlineInputBorder(),
                  ),
                ),
                const SizedBox(height: 10),
                TextField(
                  controller: year,
                  keyboardType: TextInputType.number,
                  decoration: const InputDecoration(
                    labelText: 'Graduation year',
                    border: OutlineInputBorder(),
                  ),
                ),
                const SizedBox(height: 10),
                TextField(
                  controller: backlogs,
                  keyboardType: TextInputType.number,
                  decoration: const InputDecoration(
                    labelText: 'Active backlogs',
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
                if (double.tryParse(cgpa.text) == null ||
                    int.tryParse(year.text) == null ||
                    int.tryParse(backlogs.text) == null) {
                  return;
                }
                Navigator.of(dialogContext).pop(true);
              },
              child: const Text('Save'),
            ),
          ],
        ),
      ),
    );
    if (saved != true || !context.mounted) return;

    await state.updateProfile(
      p.copyWith(
        name: name.text.trim().isEmpty ? p.name : name.text.trim(),
        branch: branch,
        cgpa: double.parse(cgpa.text),
        graduationYear: int.parse(year.text),
        backlogs: int.parse(backlogs.text),
      ),
    );
    if (context.mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Profile saved · eligibility updated')),
      );
    }
  }

  Future<void> _confirmReset(BuildContext context) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Reset demo data?'),
        content: const Text(
          'This restores the seeded drives, applications, experiences and prep notes, and clears your edits.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(false),
            child: const Text('Cancel'),
          ),
          FilledButton(
            onPressed: () => Navigator.of(dialogContext).pop(true),
            child: const Text('Reset'),
          ),
        ],
      ),
    );
    if (confirmed == true) {
      await state.resetToSeedData();
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Demo data restored')),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final p = state.profile;
    final open = state.openDrives;
    final eligible = state.eligibleDriveCount;

    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        Row(
          children: [
            Text('Your Profile', style: theme.textTheme.headlineSmall),
            const Spacer(),
            OutlinedButton.icon(
              onPressed: () => _editProfile(context),
              icon: const Icon(Icons.edit_outlined, size: 18),
              label: const Text('Edit'),
            ),
          ],
        ),
        const SizedBox(height: 16),
        Card(
          child: Padding(
            padding: const EdgeInsets.all(18),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    CircleAvatar(
                      radius: 28,
                      backgroundColor: scheme.primaryContainer,
                      child: Text(
                        p.name.isEmpty ? 'S' : p.name[0],
                        style: theme.textTheme.headlineMedium?.copyWith(
                          color: scheme.onPrimaryContainer,
                        ),
                      ),
                    ),
                    const SizedBox(width: 14),
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(p.name, style: theme.textTheme.titleLarge),
                        Text(
                          '${p.branch} · ${p.graduationYear} batch',
                          style: theme.textTheme.bodyMedium,
                        ),
                      ],
                    ),
                  ],
                ),
                const Divider(height: 24),
                Row(
                  children: [
                    Expanded(
                      child: _Metric(
                        label: 'CGPA',
                        value: p.cgpa.toStringAsFixed(2),
                      ),
                    ),
                    Expanded(
                      child: _Metric(
                        label: 'Backlogs',
                        value: '${p.backlogs}',
                      ),
                    ),
                    Expanded(
                      child: _Metric(
                        label: 'Eligible drives',
                        value: '$eligible/${open.length}',
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
        const SizedBox(height: 20),
        Text('Appearance', style: theme.textTheme.titleLarge),
        const SizedBox(height: 10),
        Card(
          child: Padding(
            padding: const EdgeInsets.all(14),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('Theme mode', style: theme.textTheme.titleMedium),
                const SizedBox(height: 10),
                SegmentedButton<ThemeModeChoice>(
                  segments: ThemeModeChoice.values
                      .map(
                        (mode) => ButtonSegment<ThemeModeChoice>(
                          value: mode,
                          label: Text(mode.label),
                          icon: Icon(
                            mode == ThemeModeChoice.system
                                ? Icons.settings_suggest_outlined
                                : mode == ThemeModeChoice.light
                                    ? Icons.light_mode_outlined
                                    : Icons.dark_mode_outlined,
                          ),
                        ),
                      )
                      .toList(),
                  selected: {p.themeMode},
                  onSelectionChanged: (selected) =>
                      state.setThemeMode(selected.first),
                ),
              ],
            ),
          ),
        ),
        const SizedBox(height: 20),
        Text('Eligibility breakdown', style: theme.textTheme.titleLarge),
        const SizedBox(height: 10),
        Card(
          child: ExpansionTile(
            title: Text('Eligible for $eligible of ${open.length} open drives'),
            subtitle: const Text('Tap to see per-company criteria'),
            childrenPadding: const EdgeInsets.symmetric(horizontal: 14),
            children: [
              ...open.map((drive) {
                final result = checkEligibility(drive, p);
                return ListTile(
                  contentPadding: EdgeInsets.zero,
                  leading: Icon(
                    result.eligible
                        ? Icons.check_circle_outline
                        : Icons.cancel_outlined,
                    color: result.eligible ? Colors.green : scheme.error,
                  ),
                  title: Text(drive.company),
                  subtitle: Text(
                    result.eligible
                        ? 'Meets ${drive.minCgpa.toStringAsFixed(1)}+ CGPA, ${drive.allowedBranches.join(', ')}'
                        : result.reasons.join(' · '),
                  ),
                );
              }),
            ],
          ),
        ),
        const SizedBox(height: 20),
        Text('Local data', style: theme.textTheme.titleLarge),
        const SizedBox(height: 10),
        Card(
          child: ListTile(
            leading: const Icon(Icons.restore_outlined),
            title: const Text('Reset to demo data'),
            subtitle: const Text('Clears local edits and restores sample content'),
            trailing: OutlinedButton(
              onPressed: () => _confirmReset(context),
              child: const Text('Reset'),
            ),
          ),
        ),
        const SizedBox(height: 24),
      ],
    );
  }
}

class _Metric extends StatelessWidget {
  const _Metric({required this.label, required this.value});

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(value, style: theme.textTheme.headlineSmall),
        Text(
          label,
          style: theme.textTheme.bodySmall?.copyWith(
            color: theme.colorScheme.onSurfaceVariant,
          ),
        ),
      ],
    );
  }
}
