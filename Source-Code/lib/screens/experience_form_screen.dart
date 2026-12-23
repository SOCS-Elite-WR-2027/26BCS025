import 'package:flutter/material.dart';

import '../state/campus_place_controller.dart';

/// Form for adding a local-demonstration senior interview experience.
class ExperienceFormScreen extends StatefulWidget {
  const ExperienceFormScreen({super.key, required this.controller});

  final CampusPlaceController controller;

  @override
  State<ExperienceFormScreen> createState() => _ExperienceFormScreenState();
}

class _ExperienceFormScreenState extends State<ExperienceFormScreen> {
  final _companyController = TextEditingController();
  final _roleController = TextEditingController();
  final _yearController = TextEditingController(text: '2026');
  final _roundController = TextEditingController();
  final _summaryController = TextEditingController();
  final _tipsController = TextEditingController();
  final _authorController = TextEditingController();
  bool _authorConsent = false;
  String? _validationError;

  @override
  void dispose() {
    _companyController.dispose();
    _roleController.dispose();
    _yearController.dispose();
    _roundController.dispose();
    _summaryController.dispose();
    _tipsController.dispose();
    _authorController.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    final year = int.tryParse(_yearController.text.trim());
    if (year == null || year < 2000 || year > 2035) {
      setState(() => _validationError = 'Enter a valid graduation/drive year.');
      return;
    }

    final error = await widget.controller.addLocalSeniorExperience(
      companyName: _companyController.text,
      role: _roleController.text,
      year: year,
      roundName: _roundController.text,
      summary: _summaryController.text,
      preparationTips: _tipsController.text,
      authorName: _authorController.text,
      authorConsent: _authorConsent,
    );
    if (!mounted) return;
    if (error != null) {
      setState(() => _validationError = error);
      return;
    }
    Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Share Experience (Local Demo)')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Card(
            color: Theme.of(context).colorScheme.surfaceContainerHigh,
            child: const ListTile(
              leading: Icon(Icons.privacy_tip_outlined),
              title: Text('Local Demo & Content Policy'),
              subtitle: Text(
                'Entries stay strictly on this device (not shared across users). '
                'Do not include emails, phone numbers, or NDA/confidential material.',
              ),
            ),
          ),
          if (_validationError != null) ...[
            const SizedBox(height: 12),
            Card(
              color: Theme.of(context).colorScheme.errorContainer,
              child: ListTile(
                leading: Icon(
                  Icons.error_outline,
                  color: Theme.of(context).colorScheme.onErrorContainer,
                ),
                title: Text(
                  _validationError!,
                  style: TextStyle(
                    color: Theme.of(context).colorScheme.onErrorContainer,
                  ),
                ),
              ),
            ),
          ],
          const SizedBox(height: 12),
          TextField(
            controller: _companyController,
            decoration: const InputDecoration(labelText: 'Company *'),
          ),
          const SizedBox(height: 12),
          TextField(
            controller: _roleController,
            decoration: const InputDecoration(labelText: 'Role *'),
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              Expanded(
                child: TextField(
                  controller: _yearController,
                  keyboardType: TextInputType.number,
                  decoration: const InputDecoration(labelText: 'Year *'),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                flex: 2,
                child: TextField(
                  controller: _roundController,
                  decoration: const InputDecoration(
                    labelText: 'Round (e.g., Technical)',
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          TextField(
            controller: _summaryController,
            maxLines: 4,
            decoration: const InputDecoration(
              labelText: 'Experience Summary *',
            ),
          ),
          const SizedBox(height: 12),
          TextField(
            controller: _tipsController,
            maxLines: 3,
            decoration: const InputDecoration(labelText: 'Preparation Tips'),
          ),
          const SizedBox(height: 12),
          CheckboxListTile(
            contentPadding: EdgeInsets.zero,
            title: const Text('Include my name with consent'),
            subtitle: const Text('Leave unchecked to remain Anonymous.'),
            value: _authorConsent,
            onChanged: (v) => setState(() => _authorConsent = v ?? false),
          ),
          if (_authorConsent)
            TextField(
              controller: _authorController,
              decoration: const InputDecoration(
                labelText: 'Author Name (no phone/email)',
              ),
            ),
          const SizedBox(height: 20),
          FilledButton.icon(
            onPressed: _submit,
            icon: const Icon(Icons.save_outlined),
            label: const Text('Save Local Demo Entry'),
          ),
        ],
      ),
    );
  }
}
