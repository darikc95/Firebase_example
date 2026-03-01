class NoteItem {
  const NoteItem({
    required this.id,
    required this.uid,
    required this.title,
    required this.description,
    required this.status,
    required this.category,
    required this.tags,
    required this.createdAt,
    required this.updatedAt,
  });

  final String id;
  final String uid;
  final String title;
  final String description;
  final String status;
  final String category;
  final List<String> tags;
  final DateTime createdAt;
  final DateTime updatedAt;

  NoteItem copyWith({
    String? id,
    String? uid,
    String? title,
    String? description,
    String? status,
    String? category,
    List<String>? tags,
    DateTime? createdAt,
    DateTime? updatedAt,
  }) {
    return NoteItem(
      id: id ?? this.id,
      uid: uid ?? this.uid,
      title: title ?? this.title,
      description: description ?? this.description,
      status: status ?? this.status,
      category: category ?? this.category,
      tags: tags ?? this.tags,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }
}
