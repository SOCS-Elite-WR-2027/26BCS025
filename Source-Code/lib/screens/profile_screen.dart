import 'package:flutter/material.dart';

import '../models/student_profile.dart';
import '../state/campus_place_controller.dart';

/// Student academic profile form kept strictly local on device.
class ProfileScreen extends StatefulWidget {
  const ProfileScreen({super.key, required this.controller});

  final CampusPlaceController controller;

  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {
  late final TextEditingController _degreeController;
  late final TextEditingController _deptController;
  late final TextEditingController _yearController;
  late final TextEditingController _cgpaController;
  late final TextEditingController _pctController;
  late final TextEditingController _backlogsController;
  String? _errorText;

  @override
  void initState() {
    super.initState();
    final p = widget.controller.profile;
    _degreeController = TextEditingController(text: p?.degree ?? '');
    _deptController = TextEditingController(text: p?.department ?? '');
    _yearController =
        TextEditingController(text: p?.graduationYear?.toString() ?? '');
    _cgpaController = TextEditingController(text: p?.cgpa?.toString() ?? '');
    _pctController =
        TextEditingController(text: p?.percentage?.toString() ?? '');
    _backlogsController =
        TextEditingController(text: p?.backlogs?.toString() ?? '');
  }

  @override
  void dispose() {
    _degreeController.dispose();
    _deptController.dispose();
    _yearController.dispose();
    _cgpaController.dispose();
    _pctController.dispose();
    _backlogsController.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    int? year;
    if (_yearController.text.trim().isNotEmpty) {
      year = int.tryParse(_yearController.text.trim());
      if (year == null || year < 2000 || year > 2040) {
        setState(() => _errorText = 'Graduation year must be between 2000 and 2040.');
        return;
      }
    }

    double? cgpa;
    if (_cgpaController.text.trim().isNotEmpty) {
      cgpa = double.tryParse(_cgpaController.text.trim());
      if (cgpa == null || cgpa < 0 || cgpa > 10) {
        setState(() => _errorText = 'CGPA must be between 0.0 and 10.0.');
        return;
      }
    }

    double? pct;
    if (_pctController.text.trim().isNotEmpty) {
      pct = double.tryParse(_pctController.text.trim());
      if (pct == null || pct < 0 || pct > 100) {
        setState(() => _errorText = 'Percentage must be between 0 and 100.');
        return;
      }
    }

    int? backlogs;
    if (_backlogsController.text.trim().isNotEmpty) {
      backlogs = int.tryParse(_backlogsController.text.trim());
      if (backlogs == null || backlogs < 0) {
        setState(() => _errorText = 'Backlog count cannot be negative.');
        return;
      }
    }

    setState(() => _errorText = null);
    await widget.controller.saveProfile(
      StudentProfile(
        degree: _degreeController.text.trim().isEmpty
            ? null
            : _degreeController.text.trim(),
        department: _deptController.text.trim().isEmpty
            ? null
            : _deptController.text.trim(),
        graduationYear: year,
        cgpa: cgpa,
        percentage: pct,
        backlogs: backlogs,
        updatedAt: DateTime.now(),
      ),
    );
    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Student profile saved locally.')),
      );
      Navigator.of(context).pop();
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Student Profile')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          const Text(
            'All fields are optional and stay private on this device. '
            'CGPA and percentage are evaluated separately—never converted.',
          ),
          if (_errorText != null) ...[
            const SizedBox(height: 12),
            Text(
              _errorText!,
              style: TextStyle(color: Theme.of(context).colorScheme.error),
            ),
          ],
          const SizedBox(height: 12),
          TextField(
            controller: _degreeController,
            decoration: const InputDecoration(
              labelText: 'Degree (e.g., B.Tech, B.E., MCA)',
            ),
          ),
          const SizedBox(height: 12),
          TextField(
            controller: _deptController,
            decoration: const InputDecoration(
              labelText: 'Department (e.g., CSE, IT, ECE)',
            ),
          ),
          const SizedBox(height: 12),
          TextField(
            controller: _yearController,
            keyboardType: TextInputType.number,
            decoration: const InputDecoration(
              labelText: 'Graduation Year (e.g., 2027)',
            ),
          ),
          const SizedBox(height: 12),
          TextField(
            controller: _cgpaController,
            keyboardType: const TextInputType.numberWithOptions(decimal: true),
            decoration: const InputDecoration(
              labelText: 'CGPA (0.0 - 10.0, optional)',
            ),
          ),
          const SizedBox(height: 12),
          TextField(
            controller: _pctController,
            keyboardType: const TextInputType.numberWithOptions(decimal: true),
            decoration: const InputDecoration(
              labelText: 'Percentage (0 - 100%, optional)',
            ),
          ),
          const SizedBox(height: 12),
          TextField(
            controller: _backlogsController,
            keyboardType: TextInputType.number,
            decoration: const InputDecoration(
              labelText: 'Active Backlogs (e.g., 0)',
            ),
          ),
          const SizedBox(height: 20),
          FilledButton.icon(
            onPressed: _save,
            icon: const Icon(Icons.save_outlined),
            label: const Text('Save Local Profile'),
          ),
          const SizedBox(height: 8),
          OutlinedButton.icon(
            onPressed: () async {
              final navigator = Navigator.of(context);
              await widget.controller.clearProfile();
              if (mounted) navigator.pop();
            },
            icon: const Icon(Icons.delete_sweep_outlined),
            label: const Text('Clear Profile Fields'),
          ),
        ],
      ),
    );
  }
}
