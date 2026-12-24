class Experience {
  const Experience({
    required this.id,
    required this.company,
    required this.role,
    required this.round,
    required this.difficulty,
    required this.outcome,
    required this.body,
    required this.author,
    required this.tags,
    required this.year,
    this.helpfulCount = 0,
  });

  final String id;
  final String company;
  final String role;
  final String round;
  final String difficulty;
  final String outcome;
  final String body;
  final String author;
  final List<String> tags;
  final int year;
  final int helpfulCount;

  Experience copyWith({int? helpfulCount}) => Experience(
        id: id,
        company: company,
        role: role,
        round: round,
        difficulty: difficulty,
        outcome: outcome,
        body: body,
        author: author,
        tags: tags,
        year: year,
        helpfulCount: helpfulCount ?? this.helpfulCount,
      );

  Map<String, dynamic> toJson() => {
        'id': id,
        'company': company,
        'role': role,
        'round': round,
        'difficulty': difficulty,
        'outcome': outcome,
        'body': body,
        'author': author,
        'tags': tags,
        'year': year,
        'helpfulCount': helpfulCount,
      };

  factory Experience.fromJson(Map<String, dynamic> json) => Experience(
        id: json['id'] as String,
        company: json['company'] as String,
        role: json['role'] as String,
        round: json['round'] as String,
        difficulty: json['difficulty'] as String,
        outcome: json['outcome'] as String,
        body: json['body'] as String,
        author: json['author'] as String,
        tags: List<String>.from(json['tags'] as List),
        year: (json['year'] as num).toInt(),
        helpfulCount: (json['helpfulCount'] as num?)?.toInt() ?? 0,
      );
}
