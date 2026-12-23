import 'dart:convert';

/// Configurable eligibility constraints attached to a placement drive.
class EligibilityRule {
  const EligibilityRule({
    this.allowedDegrees = const [],
    this.allowedDepartments = const [],
    this.graduationYears = const [],
    this.minCgpa,
    this.minPercentage,
    this.maxBacklogs,
  });

  final List<String> allowedDegrees;
  final List<String> allowedDepartments;
  final List<int> graduationYears;
  final double? minCgpa;
  final double? minPercentage;
  final int? maxBacklogs;

  Map<String, Object?> toJson() => {
        'allowedDegrees': allowedDegrees,
        'allowedDepartments': allowedDepartments,
        'graduationYears': graduationYears,
        'minCgpa': minCgpa,
        'minPercentage': minPercentage,
        'maxBacklogs': maxBacklogs,
      };

  String toJsonString() => jsonEncode(toJson());

  factory EligibilityRule.fromJson(Map<String, dynamic> map) {
    return EligibilityRule(
      allowedDegrees: (map['allowedDegrees'] as List<dynamic>? ?? const [])
          .map((e) => e.toString())
          .toList(),
      allowedDepartments:
          (map['allowedDepartments'] as List<dynamic>? ?? const [])
              .map((e) => e.toString())
              .toList(),
      graduationYears: (map['graduationYears'] as List<dynamic>? ?? const [])
          .map((e) => (e as num).toInt())
          .toList(),
      minCgpa: (map['minCgpa'] as num?)?.toDouble(),
      minPercentage: (map['minPercentage'] as num?)?.toDouble(),
      maxBacklogs: (map['maxBacklogs'] as num?)?.toInt(),
    );
  }

  factory EligibilityRule.fromJsonString(String raw) {
    if (raw.trim().isEmpty) return const EligibilityRule();
    return EligibilityRule.fromJson(jsonDecode(raw) as Map<String, dynamic>);
  }
}

/// Outcome of checking a student's profile against a drive's eligibility rule.
enum EligibilityStatus {
  eligible('Eligible'),
  notEligible('Not Eligible'),
  needsVerification('Needs Verification');

  const EligibilityStatus(this.label);
  final String label;
}

/// Transparent eligibility result with human-readable reasons.
class EligibilityResult {
  const EligibilityResult({
    required this.status,
    required this.reasons,
  });

  final EligibilityStatus status;
  final List<String> reasons;
}
