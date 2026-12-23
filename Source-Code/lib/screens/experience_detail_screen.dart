import 'package:flutter/material.dart';

import '../models/senior_experience.dart';
import '../services/date_format_helper.dart';

/// Reader view for a senior-shared interview experience entry.
class ExperienceDetailScreen extends StatelessWidget {
  const ExperienceDetailScreen({super.key, required this.experience});

  final SeniorExperience experience;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text(experience.companyName)),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Text(
            '${experience.role} • ${experience.roundName} (${experience.year})',
            style: Theme.of(context).textTheme.titleMedium,
          ),
          const SizedBox(height: 6),
          Text(
            'Contributor: ${experience.displayAuthor} • ${experience.sourceType.label}',
            style: Theme.of(context).textTheme.bodySmall,
          ),
          Text(
            'Added ${DateFormatHelper.formatDate(experience.createdAt)}',
            style: Theme.of(context).textTheme.bodySmall,
          ),
          const Divider(height: 24),
          Text(
            'Experience Summary',
            style: Theme.of(context).textTheme.titleSmall,
          ),
          const SizedBox(height: 6),
          Text(experience.summary),
          const SizedBox(height: 16),
          Text(
            'Preparation Tips',
            style: Theme.of(context).textTheme.titleSmall,
          ),
          const SizedBox(height: 6),
          Text(
            experience.preparationTips.isEmpty
                ? 'No extra tips added.'
                : experience.preparationTips,
          ),
        ],
      ),
    );
  }
}
