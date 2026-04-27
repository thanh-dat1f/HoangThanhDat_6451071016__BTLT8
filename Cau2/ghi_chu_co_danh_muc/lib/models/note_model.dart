class Note {
  final int? id;
  final String title;
  final String content;
  final int categoryId;
  // Tên category (join từ bảng categories)
  final String? categoryName;

  Note({
    this.id,
    required this.title,
    required this.content,
    required this.categoryId,
    this.categoryName,
  });

  Map<String, dynamic> toMap() => {
    'id': id,
    'title': title,
    'content': content,
    'categoryId': categoryId,
  };

  factory Note.fromMap(Map<String, dynamic> map) => Note(
    id: map['id'] as int?,
    title: map['title'] as String,
    content: map['content'] as String,
    categoryId: map['categoryId'] as int,
    categoryName: map['categoryName'] as String?,
  );
}