/// Recruitment stage categories supported by CampusPlace.
enum RoundType {
  aptitude('Aptitude'),
  coding('Coding'),
  groupDiscussion('Group Discussion'),
  technical('Technical Interview'),
  hr('HR Interview'),
  other('Other');

  const RoundType(this.label);
  final String label;

  static RoundType fromName(String? value) {
    return RoundType.values.firstWhere(
      (e) => e.name == value,
      orElse: () => RoundType.other,
    );
  }
}

/// Outcome state for an individual recruitment round.
enum RoundResult {
  pending('Pending'),
  cleared('Cleared'),
  notCleared('Not Cleared');

  const RoundResult(this.label);
  final String label;

  static RoundResult fromName(String? value) {
    return RoundResult.values.firstWhere(
      (e) => e.name == value,
      orElse: () => RoundResult.pending,
    );
  }
}

/// Preserves previous schedule timestamps when a round is rescheduled.
class RoundRescheduleEntry {
  const RoundRescheduleEntry({
    required this.previousAt,
    required this.newAt,
    required this.rescheduledAt,
    this.reason,
  });

  final DateTime previousAt;
  final DateTime newAt;
  final DateTime rescheduledAt;
  final String? reason;

  Map<String, Object?> toMap(String roundId) => {
        'round_id': roundId,
        'previous_at': previousAt.toIso8601String(),
        'new_at': newAt.toIso8601String(),
        'rescheduled_at': rescheduledAt.toIso8601String(),
        'reason': reason,
      };

  factory RoundRescheduleEntry.fromMap(Map<String, Object?> map) {
    return RoundRescheduleEntry(
      previousAt: DateTime.parse(map['previous_at'] as String),
      newAt: DateTime.parse(map['new_at'] as String),
      rescheduledAt: DateTime.parse(map['rescheduled_at'] as String),
      reason: map['reason'] as String?,
    );
  }
}

/// Individual round belonging to a tracked application.
class RecruitmentRound {
  const RecruitmentRound({
    required this.id,
    required this.applicationId,
    required this.roundType,
    required this.title,
    required this.scheduledAt,
    this.venueOrLink = '',
    this.isCompleted = false,
    this.result = RoundResult.pending,
    this.rescheduleHistory = const [],
  });

  final String id;
  final String applicationId;
  final RoundType roundType;
  final String title;
  final DateTime scheduledAt;
  final String venueOrLink;
  final bool isCompleted;
  final RoundResult result;
  final List<RoundRescheduleEntry> rescheduleHistory;

  RecruitmentRound copyWith({
    RoundType? roundType,
    String? title,
    DateTime? scheduledAt,
    String? venueOrLink,
    bool? isCompleted,
    RoundResult? result,
    List<RoundRescheduleEntry>? rescheduleHistory,
  }) {
    return RecruitmentRound(
      id: id,
      applicationId: applicationId,
      roundType: roundType ?? this.roundType,
      title: title ?? this.title,
      scheduledAt: scheduledAt ?? this.scheduledAt,
      venueOrLink: venueOrLink ?? this.venueOrLink,
      isCompleted: isCompleted ?? this.isCompleted,
      result: result ?? this.result,
      rescheduleHistory: rescheduleHistory ?? this.rescheduleHistory,
    );
  }

  Map<String, Object?> toMap() => {
        'id': id,
        'application_id': applicationId,
        'round_type': roundType.name,
        'title': title,
        'scheduled_at': scheduledAt.toIso8601String(),
        'venue_or_link': venueOrLink,
        'is_completed': isCompleted ? 1 : 0,
        'result': result.name,
      };

  factory RecruitmentRound.fromMap(
    Map<String, Object?> map, {
    List<RoundRescheduleEntry> rescheduleHistory = const [],
  }) {
    return RecruitmentRound(
      id: map['id'] as String,
      applicationId: map['application_id'] as String,
      roundType: RoundType.fromName(map['round_type'] as String?),
      title: map['title'] as String,
      scheduledAt: DateTime.parse(map['scheduled_at'] as String),
      venueOrLink: (map['venue_or_link'] as String?) ?? '',
      isCompleted: ((map['is_completed'] as int?) ?? 0) == 1,
      result: RoundResult.fromName(map['result'] as String?),
      rescheduleHistory: rescheduleHistory,
    );
  }
}
