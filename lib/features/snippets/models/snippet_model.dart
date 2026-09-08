class SnippetModel {
  final int? id;
  final String title;
  final String code;
  final String language;
  final String tags;
  final bool isFavorite;
  final DateTime createdAt;
  final DateTime updatedAt;

  const SnippetModel({
    this.id,
    required this.title,
    required this.code,
    required this.language,
    this.tags = '',
    this.isFavorite = false,
    required this.createdAt,
    required this.updatedAt,
  });

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'title': title,
      'code': code,
      'language': language,
      'tags': tags,
      'is_favorite': isFavorite ? 1 : 0,
      'created_at': createdAt.millisecondsSinceEpoch,
      'updated_at': updatedAt.millisecondsSinceEpoch,
    };
  }

  factory SnippetModel.fromMap(Map<String, dynamic> map) {
    return SnippetModel(
      id: map['id'] as int?,
      title: map['title'] as String,
      code: map['code'] as String,
      language: map['language'] as String,
      tags: map['tags'] as String? ?? '',
      isFavorite: (map['is_favorite'] as int? ?? 0) == 1,
      createdAt: DateTime.fromMillisecondsSinceEpoch(
        map['created_at'] as int,
      ),
      updatedAt: DateTime.fromMillisecondsSinceEpoch(
        map['updated_at'] as int,
      ),
    );
  }

  SnippetModel copyWith({
    int? id,
    String? title,
    String? code,
    String? language,
    String? tags,
    bool? isFavorite,
    DateTime? createdAt,
    DateTime? updatedAt,
  }) {
    return SnippetModel(
      id: id ?? this.id,
      title: title ?? this.title,
      code: code ?? this.code,
      language: language ?? this.language,
      tags: tags ?? this.tags,
      isFavorite: isFavorite ?? this.isFavorite,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }
}
