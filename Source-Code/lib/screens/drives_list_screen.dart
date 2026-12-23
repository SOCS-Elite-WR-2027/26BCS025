import 'package:flutter/material.dart';

import '../models/eligibility_rule.dart';
import '../state/campus_place_controller.dart';
import '../widgets/drive_card.dart';
import '../widgets/empty_state_view.dart';
import 'drive_detail_screen.dart';

/// Searchable and filterable placement drive discovery screen.
class DrivesListScreen extends StatefulWidget {
  const DrivesListScreen({super.key, required this.controller});

  final CampusPlaceController controller;

  @override
  State<DrivesListScreen> createState() => _DrivesListScreenState();
}

class _DrivesListScreenState extends State<DrivesListScreen> {
  late final TextEditingController _searchController;

  @override
  void initState() {
    super.initState();
    _searchController =
        TextEditingController(text: widget.controller.driveSearchQuery);
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final c = widget.controller;
    if (_searchController.text != c.driveSearchQuery) {
      _searchController.value = TextEditingValue(
        text: c.driveSearchQuery,
        selection: TextSelection.collapsed(offset: c.driveSearchQuery.length),
      );
    }

    final filtered = c.filteredDrives();
    final departments = c.availableDepartments();

    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 12, 16, 8),
          child: Column(
            children: [
              TextField(
                controller: _searchController,
                onChanged: c.setDriveSearchQuery,
                decoration: InputDecoration(
                  hintText: 'Search by company or role',
                  prefixIcon: const Icon(Icons.search),
                  suffixIcon: c.driveSearchQuery.isNotEmpty
                      ? IconButton(
                          tooltip: 'Clear search',
                          icon: const Icon(Icons.clear),
                          onPressed: () {
                            _searchController.clear();
                            c.setDriveSearchQuery('');
                          },
                        )
                      : null,
                ),
              ),
              const SizedBox(height: 8),
              SingleChildScrollView(
                scrollDirection: Axis.horizontal,
                child: Row(
                  children: [
                    DropdownButton<String?>(
                      value: c.selectedDepartment,
                      hint: const Text('Department'),
                      items: [
                        const DropdownMenuItem<String?>(
                          value: null,
                          child: Text('All Depts'),
                        ),
                        ...departments.map(
                          (d) => DropdownMenuItem<String?>(
                            value: d,
                            child: Text(d),
                          ),
                        ),
                      ],
                      onChanged: c.setDepartmentFilter,
                    ),
                    const SizedBox(width: 8),
                    DropdownButton<EligibilityStatus?>(
                      value: c.selectedEligibilityFilter,
                      hint: const Text('Eligibility'),
                      items: [
                        const DropdownMenuItem<EligibilityStatus?>(
                          value: null,
                          child: Text('All Eligibility'),
                        ),
                        ...EligibilityStatus.values.map(
                          (s) => DropdownMenuItem<EligibilityStatus?>(
                            value: s,
                            child: Text(s.label),
                          ),
                        ),
                      ],
                      onChanged: c.setEligibilityFilter,
                    ),
                    const SizedBox(width: 8),
                    DropdownButton<UpcomingDateWindow>(
                      value: c.upcomingWindow,
                      items: UpcomingDateWindow.values
                          .map(
                            (w) => DropdownMenuItem(
                              value: w,
                              child: Text(w.label),
                            ),
                          )
                          .toList(),
                      onChanged: (w) {
                        if (w != null) c.setUpcomingWindow(w);
                      },
                    ),
                    const SizedBox(width: 8),
                    DropdownButton<DriveSortMode>(
                      value: c.driveSortMode,
                      items: DriveSortMode.values
                          .map(
                            (m) => DropdownMenuItem(
                              value: m,
                              child: Text(m.label),
                            ),
                          )
                          .toList(),
                      onChanged: (m) {
                        if (m != null) c.setDriveSortMode(m);
                      },
                    ),
                    const SizedBox(width: 8),
                    FilterChip(
                      label: const Text('Show Archive / Expired'),
                      selected: c.showArchivedDrives,
                      onSelected: c.setShowArchivedDrives,
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
        Expanded(
          child: filtered.isEmpty
              ? EmptyStateView(
                  icon: Icons.work_off_outlined,
                  title: 'No matching drives',
                  message:
                      'Adjust search terms or filters, or include archived/expired drives.',
                  actionLabel: 'Reset Filters',
                  onAction: c.resetDriveFilters,
                )
              : ListView.separated(
                  key: const PageStorageKey<String>('drives_list'),
                  padding: const EdgeInsets.fromLTRB(16, 4, 16, 16),
                  itemCount: filtered.length,
                  separatorBuilder: (_, __) => const SizedBox(height: 8),
                  itemBuilder: (context, index) {
                    final drive = filtered[index];
                    final eligibility = c.evaluateDrive(drive);
                    final app = c.applicationForDrive(drive.id);
                    return DriveCard(
                      drive: drive,
                      eligibilityStatus: eligibility.status,
                      applicationStatus: app?.status,
                      onTap: () {
                        Navigator.of(context).push(
                          MaterialPageRoute<void>(
                            builder: (_) => DriveDetailScreen(
                              controller: c,
                              drive: drive,
                            ),
                          ),
                        );
                      },
                    );
                  },
                ),
        ),
      ],
    );
  }
}
