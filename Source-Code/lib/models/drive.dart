import 'enums.dart';

class DriveRound {
  const DriveRound({
    required this.name,
    required this.type,
    required this.date,
    this.notes = '',
  });

  final String name;
  final RoundType type;
  final DateTime date;
  final String notes;

  Map<String, dynamic> toJson() => {
        'name': name,
        'type': type.name,
        'date': date.toIso8601String(),
        'notes': notes,
      };

  factory DriveRound.fromJson(Map<String, dynamic> json) => DriveRound(
        name: json['name'] as String,
        type: RoundType.values.firstWhere(
          (e) => e.name == json['type'],
          orElse: () => RoundType.technical,
        ),
        date: DateTime.parse(json['date'] as String),
        notes: (json['notes'] as String?) ?? '',
      );
}

class Drive {
  const Drive({
    required this.id,
    required this.company,
    required this.role,
    required this.packageLakh,
    required this.location,
    required this.registrationDeadline,
    required this.driveDate,
    required this.minCgpa,
    required this.allowedBranches,
    required this.maxBacklogs,
    required this.rounds,
    required this.description,
    this.isOpen = true,
  });

  final String id;
  final String company;
  final String role;
  final double packageLakh;
  final String location;
  final DateTime registrationDeadline;
  final DateTime driveDate;
  final double minCgpa;
  final List<String> allowedBranches;
  final int maxBacklogs;
  final List<DriveRound> rounds;
  final String description;
  final bool isOpen;

  Map<String, dynamic> toJson() => {
        'id': id,
        'company': company,
        'role': role,
        'packageLakh': packageLakh,
        'location': location,
        'registrationDeadline': registrationDeadline.toIso8601String(),
        'driveDate': driveDate.toIso8601String(),
        'minCgpa': minCgpa,
        'allowedBranches': allowedBranches,
        'maxBacklogs': maxBacklogs,
        'rounds': rounds.map((r) => r.toJson()).toList(),
        'description': description,
        'isOpen': isOpen,
      };

  factory Drive.fromJson(Map<String, dynamic> json) => Drive(
        id: json['id'] as String,
        company: json['company'] as String,
        role: json['role'] as String,
        packageLakh: (json['packageLakh'] as num).toDouble(),
        location: json['location'] as String,
        registrationDeadline: DateTime.parse(json['registrationDeadline'] as String),
        driveDate: DateTime.parse(json['driveDate'] as String),
        minCgpa: (json['minCgpa'] as num).toDouble(),
        allowedBranches: List<String>.from(json['allowedBranches'] as List),
        maxBacklogs: (json['maxBacklogs'] as num).toInt(),
        rounds: (json['rounds'] as List)
            .map((r) => DriveRound.fromJson(r as Map<String, dynamic>))
            .toList(),
        description: (json['description'] as String?) ?? '',
        isOpen: (json['isOpen'] as bool?) ?? true,
      );
}
