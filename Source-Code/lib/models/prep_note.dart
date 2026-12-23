import 'senior_experience.dart';

/// Company-specific or general preparation note with bookmark and private notes.
class PrepNote {
  const PrepNote({
    required this.id,
    required this.title,
    required this.category,
    required this.content,
    required this.updatedAt,
    this.companyName,
    this.sourceType = ResourceSourceType.sample,
    this.isBookmarked = false,
    this.isRead = false,
    this.privateNote = '',
  });

  final String id;
  final String? companyName;
  final String category;
  final String title;
  final String content;
  final ResourceSourceType sourceType;
  final bool isBookmarked;
  final bool isRead;
  final String privateNote;
  final DateTime updatedAt;

  PrepNote copyWith({
    bool? isBookmarked,
    bool? isRead,
    String? privateNote,
    DateTime? updatedAt,
  }) {
    return PrepNote(
      id: id,
      companyName: companyName,
      category: category,
      title: title,
      content: content,
      sourceType: sourceType,
      isBookmarked: isBookmarked ?? this.isBookmarked,
      isRead: isRead ?? this.isRead,
      privateNote: privateNote ?? this.privateNote,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }

  Map<String, Object?> toMap() => {
        'id': id,
        'company_name': companyName,
        'category': category,
        'title': title,
        'content': content,
        'source_type': sourceType.name,
        'is_bookmarked': isBookmarked ? 1 : 0,
        'is_read': isRead ? 1 : 0,
        'private_note': privateNote,
        'updated_at': updatedAt.toIso8601String(),
      };

  factory PrepNote.fromMap(Map<String, Object?> map) {
    return PrepNote(
      id: map['id'] as String,
      companyName: map['company_name'] as String?,
      category: map['category'] as String,
      title: map['title'] as String,
      content: map['content'] as String,
      sourceType: ResourceSourceType.fromName(map['source_type'] as String?),
      isBookmarked: ((map['is_bookmarked'] as int?) ?? 0) == 1,
      isRead: ((map['is_read'] as int?) ?? 0) == 1,
      privateNote: (map['private_note'] as String?) ?? '',
      updatedAt: DateTime.parse(map['updated_at'] as String),
    );
  }
}
