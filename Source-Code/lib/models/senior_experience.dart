/// Origin label for senior interview experience entries and prep notes.
enum ResourceSourceType {
  sample('Sample Fictional Data'),
  localDemo('Local Demo Submission (Device Only)'),
  unverified('Unverified Resource');

  const ResourceSourceType(this.label);
  final String label;

  static ResourceSourceType fromName(String? value) {
    return ResourceSourceType.values.firstWhere(
      (e) => e.name == value,
      orElse: () => ResourceSourceType.sample,
    );
  }
}

/// Senior-shared interview experience record.
class SeniorExperience {
  const SeniorExperience({
    required this.id,
    required this.companyName,
    required this.role,
    required this.year,
    required this.roundName,
    required this.summary,
    required this.preparationTips,
    required this.createdAt,
    this.authorName,
    this.authorConsent = false,
    this.sourceType = ResourceSourceType.sample,
  });

  final String id;
  final String companyName;
  final String role;
  final int year;
  final String roundName;
  final String summary;
  final String preparationTips;
  final String? authorName;
  final bool authorConsent;
  final ResourceSourceType sourceType;
  final DateTime createdAt;

  String get displayAuthor =>
      authorConsent && authorName != null && authorName!.trim().isNotEmpty
          ? authorName!.trim()
          : 'Anonymous Senior';

  Map<String, Object?> toMap() => {
        'id': id,
        'company_name': companyName,
        'role': role,
        'year': year,
        'round_name': roundName,
        'summary': summary,
        'preparation_tips': preparationTips,
        'author_name': authorConsent ? authorName : null,
        'author_consent': authorConsent ? 1 : 0,
        'source_type': sourceType.name,
        'created_at': createdAt.toIso8601String(),
      };

  factory SeniorExperience.fromMap(Map<String, Object?> map) {
    return SeniorExperience(
      id: map['id'] as String,
      companyName: map['company_name'] as String,
      role: map['role'] as String,
      year: (map['year'] as num).toInt(),
      roundName: map['round_name'] as String,
      summary: map['summary'] as String,
      preparationTips: map['preparation_tips'] as String,
      authorName: map['author_name'] as String?,
      authorConsent: ((map['author_consent'] as int?) ?? 0) == 1,
      sourceType: ResourceSourceType.fromName(map['source_type'] as String?),
      createdAt: DateTime.parse(map['created_at'] as String),
    );
  }
}
