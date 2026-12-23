/// Local student academic details used strictly on-device for eligibility checks.
class StudentProfile {
  const StudentProfile({
    this.id = 'default',
    this.degree,
    this.department,
    this.graduationYear,
    this.cgpa,
    this.percentage,
    this.backlogs,
    required this.updatedAt,
  });

  final String id;
  final String? degree;
  final String? department;
  final int? graduationYear;
  final double? cgpa;
  final double? percentage;
  final int? backlogs;
  final DateTime updatedAt;

  bool get isEmpty =>
      (degree == null || degree!.trim().isEmpty) &&
      (department == null || department!.trim().isEmpty) &&
      graduationYear == null &&
      cgpa == null &&
      percentage == null &&
      backlogs == null;

  Map<String, Object?> toMap() => {
        'id': id,
        'degree': degree,
        'department': department,
        'graduation_year': graduationYear,
        'cgpa': cgpa,
        'percentage': percentage,
        'backlogs': backlogs,
        'updated_at': updatedAt.toIso8601String(),
      };

  factory StudentProfile.fromMap(Map<String, Object?> map) {
    return StudentProfile(
      id: (map['id'] as String?) ?? 'default',
      degree: map['degree'] as String?,
      department: map['department'] as String?,
      graduationYear: (map['graduation_year'] as num?)?.toInt(),
      cgpa: (map['cgpa'] as num?)?.toDouble(),
      percentage: (map['percentage'] as num?)?.toDouble(),
      backlogs: (map['backlogs'] as num?)?.toInt(),
      updatedAt: DateTime.parse(map['updated_at'] as String),
    );
  }
}
