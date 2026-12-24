import 'enums.dart';

class Application {
  const Application({
    required this.id,
    required this.driveId,
    required this.status,
    required this.appliedOn,
    this.notes = '',
    required this.updatedAt,
  });

  final String id;
  final String driveId;
  final ApplicationStatus status;
  final DateTime appliedOn;
  final String notes;
  final DateTime updatedAt;

  Application copyWith({
    ApplicationStatus? status,
    String? notes,
    DateTime? updatedAt,
  }) =>
      Application(
        id: id,
        driveId: driveId,
        status: status ?? this.status,
        appliedOn: appliedOn,
        notes: notes ?? this.notes,
        updatedAt: updatedAt ?? this.updatedAt,
      );

  Map<String, dynamic> toJson() => {
        'id': id,
        'driveId': driveId,
        'status': status.name,
        'appliedOn': appliedOn.toIso8601String(),
        'notes': notes,
        'updatedAt': updatedAt.toIso8601String(),
      };

  factory Application.fromJson(Map<String, dynamic> json) => Application(
        id: json['id'] as String,
        driveId: json['driveId'] as String,
        status: ApplicationStatus.values.firstWhere(
          (e) => e.name == json['status'],
          orElse: () => ApplicationStatus.saved,
        ),
        appliedOn: DateTime.parse(json['appliedOn'] as String),
        notes: (json['notes'] as String?) ?? '',
        updatedAt: DateTime.parse(json['updatedAt'] as String),
      );
}
