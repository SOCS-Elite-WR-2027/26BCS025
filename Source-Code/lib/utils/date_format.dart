String formatDate(DateTime date) {
  const months = [
    'Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun',
    'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec',
  ];
  return '${date.day} ${months[date.month - 1]} ${date.year}';
}

String formatDateTime(DateTime date) {
  final hh = date.hour.toString().padLeft(2, '0');
  final mm = date.minute.toString().padLeft(2, '0');
  return '${formatDate(date)} · $hh:$mm';
}

int daysUntil(DateTime date, {DateTime? now}) {
  final reference = now ?? DateTime.now();
  final a = DateTime(reference.year, reference.month, reference.day);
  final b = DateTime(date.year, date.month, date.day);
  return b.difference(a).inDays;
}

String deadlineLabel(DateTime deadline, {DateTime? now}) {
  final days = daysUntil(deadline, now: now);
  if (days < 0) return 'Closed';
  if (days == 0) return 'Closes today';
  if (days == 1) return 'Closes tomorrow';
  return '$days days left';
}
