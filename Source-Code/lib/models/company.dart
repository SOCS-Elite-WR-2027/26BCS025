/// Represents a recruiting company in the CampusPlace catalogue.
class Company {
  const Company({
    required this.id,
    required this.name,
    required this.industry,
    this.website,
    this.isSample = true,
  });

  final String id;
  final String name;
  final String industry;
  final String? website;
  final bool isSample;

  Map<String, Object?> toMap() => {
        'id': id,
        'name': name,
        'industry': industry,
        'website': website,
        'is_sample': isSample ? 1 : 0,
      };

  factory Company.fromMap(Map<String, Object?> map) => Company(
        id: map['id'] as String,
        name: map['name'] as String,
        industry: (map['industry'] as String?) ?? '',
        website: map['website'] as String?,
        isSample: ((map['is_sample'] as int?) ?? 1) == 1,
      );
}
