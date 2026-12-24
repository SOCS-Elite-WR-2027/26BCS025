class PrepNote {
  const PrepNote({
    required this.id,
    required this.title,
    required this.category,
    required this.body,
    required this.author,
    this.isCompleted = false,
    this.isPersonal = false,
  });

  final String id;
  final String title;
  final String category;
  final String body;
  final String author;
  final bool isCompleted;
  final bool isPersonal;

  PrepNote copyWith({bool? isCompleted}) => PrepNote(
        id: id,
        title: title,
        category: category,
        body: body,
        author: author,
        isCompleted: isCompleted ?? this.isCompleted,
        isPersonal: isPersonal,
      );

  Map<String, dynamic> toJson() => {
        'id': id,
        'title': title,
        'category': category,
        'body': body,
        'author': author,
        'isCompleted': isCompleted,
        'isPersonal': isPersonal,
      };

  factory PrepNote.fromJson(Map<String, dynamic> json) => PrepNote(
        id: json['id'] as String,
        title: json['title'] as String,
        category: json['category'] as String,
        body: json['body'] as String,
        author: json['author'] as String,
        isCompleted: (json['isCompleted'] as bool?) ?? false,
        isPersonal: (json['isPersonal'] as bool?) ?? false,
      );
}
