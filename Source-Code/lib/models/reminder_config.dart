/// Target entity type for a local reminder notification.
enum ReminderTargetType {
  deadline('Application Deadline'),
  drive('Placement Drive'),
  round('Interview Round');

  const ReminderTargetType(this.label);
  final String label;

  static ReminderTargetType fromName(String? value) {
    return ReminderTargetType.values.firstWhere(
      (e) => e.name == value,
      orElse: () => ReminderTargetType.deadline,
    );
  }
}

/// Configurable local reminder attached to a deadline, drive, or round.
class ReminderConfig {
  const ReminderConfig({
    required this.id,
    required this.targetType,
    required this.targetId,
    required this.title,
    required this.scheduledAt,
    required this.notificationId,
    this.leadMinutes = 60,
    this.isEnabled = true,
  });

  final String id;
  final ReminderTargetType targetType;
  final String targetId;
  final String title;
  final DateTime scheduledAt;
  final int leadMinutes;
  final bool isEnabled;
  final int notificationId;

  DateTime get triggerAt => scheduledAt.subtract(Duration(minutes: leadMinutes));

  ReminderConfig copyWith({
    String? title,
    DateTime? scheduledAt,
    int? leadMinutes,
    bool? isEnabled,
  }) {
    return ReminderConfig(
      id: id,
      targetType: targetType,
      targetId: targetId,
      title: title ?? this.title,
      scheduledAt: scheduledAt ?? this.scheduledAt,
      notificationId: notificationId,
      leadMinutes: leadMinutes ?? this.leadMinutes,
      isEnabled: isEnabled ?? this.isEnabled,
    );
  }

  Map<String, Object?> toMap() => {
        'id': id,
        'target_type': targetType.name,
        'target_id': targetId,
        'title': title,
        'scheduled_at': scheduledAt.toIso8601String(),
        'lead_minutes': leadMinutes,
        'is_enabled': isEnabled ? 1 : 0,
        'notification_id': notificationId,
      };

  factory ReminderConfig.fromMap(Map<String, Object?> map) {
    return ReminderConfig(
      id: map['id'] as String,
      targetType: ReminderTargetType.fromName(map['target_type'] as String?),
      targetId: map['target_id'] as String,
      title: map['title'] as String,
      scheduledAt: DateTime.parse(map['scheduled_at'] as String),
      leadMinutes: (map['lead_minutes'] as num?)?.toInt() ?? 60,
      isEnabled: ((map['is_enabled'] as int?) ?? 1) == 1,
      notificationId: (map['notification_id'] as num).toInt(),
    );
  }
}
