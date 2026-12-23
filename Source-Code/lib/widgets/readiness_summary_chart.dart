import 'package:flutter/material.dart';

/// Accessible progress/count breakdown computed strictly from stored records.
class ReadinessSummaryChart extends StatelessWidget {
  const ReadinessSummaryChart({
    super.key,
    required this.countsByLabel,
  });

  final Map<String, int> countsByLabel;

  @override
  Widget build(BuildContext context) {
    final total = countsByLabel.values.fold<int>(0, (sum, v) => sum + v);
    if (total == 0) {
      return const Text(
        'No stored applications yet. Track drives to see real status counts here.',
      );
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: countsByLabel.entries.map((entry) {
        final ratio = entry.value / total;
        final percent = (ratio * 100).round();
        return Semantics(
          label: '${entry.key}: ${entry.value} applications ($percent percent)',
          child: Padding(
            padding: const EdgeInsets.symmetric(vertical: 8),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      entry.key,
                      style: Theme.of(context).textTheme.bodyMedium,
                    ),
                    Text(
                      '${entry.value} ($percent%)',
                      style: Theme.of(context).textTheme.labelLarge,
                    ),
                  ],
                ),
                const SizedBox(height: 6),
                ClipRRect(
                  borderRadius: BorderRadius.circular(6),
                  child: LinearProgressIndicator(
                    minHeight: 10,
                    value: ratio,
                  ),
                ),
              ],
            ),
          ),
        );
      }).toList(),
    );
  }
}
