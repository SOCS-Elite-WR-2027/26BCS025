import 'dart:convert';

import 'eligibility_rule.dart';

/// Indicates whether a drive record is coordinator-approved or fictional sample data.
enum DriveSourceType {
  official('Official / Coordinator-Approved'),
  demo('Sample Demo Data');

  const DriveSourceType(this.label);
  final String label;

  static DriveSourceType fromName(String? value) {
    return DriveSourceType.values.firstWhere(
      (e) => e.name == value,
      orElse: () => DriveSourceType.demo,
    );
  }
}

/// Represents a campus placement drive and its eligibility criteria.
class PlacementDrive {
  const PlacementDrive({
    required this.id,
    required this.companyId,
    required this.companyName,
    required this.role,
    required this.location,
    required this.packageSummary,
    required this.deadlineAt,
    required this.driveAt,
    required this.venue,
    required this.eligibilityRule,
    this.applicationUrl,
    this.sourceType = DriveSourceType.demo,
    this.verifiedAt,
    this.isArchived = false,
    this.plannedRounds = const [],
  });

  final String id;
  final String companyId;
  final String companyName;
  final String role;
  final String location;
  final String packageSummary;
  final String? applicationUrl;
  final DateTime deadlineAt;
  final DateTime driveAt;
  final String venue;
  final DriveSourceType sourceType;
  final DateTime? verifiedAt;
  final bool isArchived;
  final EligibilityRule eligibilityRule;
  final List<String> plannedRounds;

  bool isExpiredAt(DateTime now) => deadlineAt.isBefore(now);

  bool isStaleAt(DateTime now, {Duration maxAge = const Duration(days: 14)}) {
    if (verifiedAt == null) return true;
    return now.difference(verifiedAt!) > maxAge;
  }

  Map<String, Object?> toMap() => {
        'id': id,
        'company_id': companyId,
        'company_name': companyName,
        'role': role,
        'location': location,
        'package_summary': packageSummary,
        'application_url': applicationUrl,
        'deadline_at': deadlineAt.toIso8601String(),
        'drive_at': driveAt.toIso8601String(),
        'venue': venue,
        'source_type': sourceType.name,
        'verified_at': verifiedAt?.toIso8601String(),
        'is_archived': isArchived ? 1 : 0,
        'eligibility_rule_json': eligibilityRule.toJsonString(),
        'planned_rounds_json': jsonEncode(plannedRounds),
      };

  factory PlacementDrive.fromMap(Map<String, Object?> map) {
    final roundsRaw = map['planned_rounds_json'] as String? ?? '[]';
    final decodedRounds = (jsonDecode(roundsRaw) as List<dynamic>)
        .map((e) => e.toString())
        .toList();
    return PlacementDrive(
      id: map['id'] as String,
      companyId: map['company_id'] as String,
      companyName: map['company_name'] as String,
      role: map['role'] as String,
      location: map['location'] as String,
      packageSummary: map['package_summary'] as String,
      applicationUrl: map['application_url'] as String?,
      deadlineAt: DateTime.parse(map['deadline_at'] as String),
      driveAt: DateTime.parse(map['drive_at'] as String),
      venue: map['venue'] as String,
      sourceType: DriveSourceType.fromName(map['source_type'] as String?),
      verifiedAt: map['verified_at'] != null
          ? DateTime.tryParse(map['verified_at'] as String)
          : null,
      isArchived: ((map['is_archived'] as int?) ?? 0) == 1,
      eligibilityRule: EligibilityRule.fromJsonString(
        (map['eligibility_rule_json'] as String?) ?? '',
      ),
      plannedRounds: decodedRounds,
    );
  }
}
