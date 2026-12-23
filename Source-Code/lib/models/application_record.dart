/// Self-reported application statuses tracked locally by the student.
enum ApplicationStatus {
  notApplied('Not Applied'),
  applied('Applied'),
  shortlisted('Shortlisted'),
  interviewing('Interviewing'),
  offered('Offered'),
  rejected('Rejected'),
  withdrawn('Withdrawn');

  const ApplicationStatus(this.label);
  final String label;

  static ApplicationStatus fromName(String? value) {
    return ApplicationStatus.values.firstWhere(
      (e) => e.name == value,
      orElse: () => ApplicationStatus.notApplied,
    );
  }
}

/// Historical entry recording a status transition and timestamp.
class StatusHistoryEntry {
  const StatusHistoryEntry({
    required this.status,
    required this.changedAt,
    this.note,
  });

  final ApplicationStatus status;
  final DateTime changedAt;
  final String? note;

  Map<String, Object?> toMap(String applicationId) => {
        'application_id': applicationId,
        'status': status.name,
        'changed_at': changedAt.toIso8601String(),
        'note': note,
      };

  factory StatusHistoryEntry.fromMap(Map<String, Object?> map) {
    return StatusHistoryEntry(
      status: ApplicationStatus.fromName(map['status'] as String?),
      changedAt: DateTime.parse(map['changed_at'] as String),
      note: map['note'] as String?,
    );
  }
}

/// Student's saved/tracked application for a specific placement drive.
class ApplicationRecord {
  const ApplicationRecord({
    required this.id,
    required this.driveId,
    required this.status,
    required this.updatedAt,
    this.isSaved = true,
    this.isSelfReported = true,
    this.history = const [],
  });

  final String id;
  final String driveId;
  final ApplicationStatus status;
  final bool isSaved;
  final bool isSelfReported;
  final DateTime updatedAt;
  final List<StatusHistoryEntry> history;

  ApplicationRecord copyWith({
    ApplicationStatus? status,
    bool? isSaved,
    DateTime? updatedAt,
    List<StatusHistoryEntry>? history,
  }) {
    return ApplicationRecord(
      id: id,
      driveId: driveId,
      status: status ?? this.status,
      isSaved: isSaved ?? this.isSaved,
      isSelfReported: isSelfReported,
      updatedAt: updatedAt ?? this.updatedAt,
      history: history ?? this.history,
    );
  }

  Map<String, Object?> toMap() => {
        'id': id,
        'drive_id': driveId,
        'status': status.name,
        'is_saved': isSaved ? 1 : 0,
        'is_self_reported': isSelfReported ? 1 : 0,
        'updated_at': updatedAt.toIso8601String(),
      };

  factory ApplicationRecord.fromMap(
    Map<String, Object?> map, {
    List<StatusHistoryEntry> history = const [],
  }) {
    return ApplicationRecord(
      id: map['id'] as String,
      driveId: map['drive_id'] as String,
      status: ApplicationStatus.fromName(map['status'] as String?),
      isSaved: ((map['is_saved'] as int?) ?? 1) == 1,
      isSelfReported: ((map['is_self_reported'] as int?) ?? 1) == 1,
      updatedAt: DateTime.parse(map['updated_at'] as String),
      history: history,
    );
  }
}
