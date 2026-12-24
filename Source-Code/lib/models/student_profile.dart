import 'enums.dart';

class StudentProfile {
  const StudentProfile({
    required this.name,
    required this.branch,
    required this.cgpa,
    required this.graduationYear,
    required this.backlogs,
    this.themeMode = ThemeModeChoice.system,
  });

  final String name;
  final String branch;
  final double cgpa;
  final int graduationYear;
  final int backlogs;
  final ThemeModeChoice themeMode;

  StudentProfile copyWith({
    String? name,
    String? branch,
    double? cgpa,
    int? graduationYear,
    int? backlogs,
    ThemeModeChoice? themeMode,
  }) =>
      StudentProfile(
        name: name ?? this.name,
        branch: branch ?? this.branch,
        cgpa: cgpa ?? this.cgpa,
        graduationYear: graduationYear ?? this.graduationYear,
        backlogs: backlogs ?? this.backlogs,
        themeMode: themeMode ?? this.themeMode,
      );

  Map<String, dynamic> toJson() => {
        'name': name,
        'branch': branch,
        'cgpa': cgpa,
        'graduationYear': graduationYear,
        'backlogs': backlogs,
        'themeMode': themeMode.name,
      };

  factory StudentProfile.fromJson(Map<String, dynamic> json) => StudentProfile(
        name: (json['name'] as String?) ?? 'Student',
        branch: (json['branch'] as String?) ?? 'CSE',
        cgpa: (json['cgpa'] as num?)?.toDouble() ?? 0.0,
        graduationYear: (json['graduationYear'] as num?)?.toInt() ?? 2027,
        backlogs: (json['backlogs'] as num?)?.toInt() ?? 0,
        themeMode: ThemeModeChoice.values.firstWhere(
          (e) => e.name == json['themeMode'],
          orElse: () => ThemeModeChoice.system,
        ),
      );
}
