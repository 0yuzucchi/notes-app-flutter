// models/note_model.dart
class Note {
  String id;
  String title;
  String content;
  String date;         // Tanggal display (String)
  DateTime updatedAt;  // Untuk sorting
  
  // Fitur Baru
  bool isPinned;
  bool isTrashed;
  String category;     // Folder/Label
  List<String> images; // Path gambar lokal

  Note({
    required this.id,
    required this.title,
    required this.content,
    required this.date,
    required this.updatedAt,
    this.isPinned = false,
    this.isTrashed = false,
    this.category = 'General',
    this.images = const [],
  });

  Map<String, dynamic> toJson() => {
        'id': id,
        'title': title,
        'content': content,
        'date': date,
        'updatedAt': updatedAt.toIso8601String(),
        'isPinned': isPinned,
        'isTrashed': isTrashed,
        'category': category,
        'images': images,
      };

  factory Note.fromJson(Map<String, dynamic> json) => Note(
        id: json['id'],
        title: json['title'],
        content: json['content'],
        date: json['date'],
        updatedAt: DateTime.parse(json['updatedAt']),
        isPinned: json['isPinned'] ?? false,
        isTrashed: json['isTrashed'] ?? false,
        category: json['category'] ?? 'General',
        images: List<String>.from(json['images'] ?? []),
      );

  Note copyWith({
    String? title,
    String? content,
    String? date,
    DateTime? updatedAt,
    bool? isPinned,
    bool? isTrashed,
    String? category,
    List<String>? images,
  }) {
    return Note(
      id: id,
      title: title ?? this.title,
      content: content ?? this.content,
      date: date ?? this.date,
      updatedAt: updatedAt ?? this.updatedAt,
      isPinned: isPinned ?? this.isPinned,
      isTrashed: isTrashed ?? this.isTrashed,
      category: category ?? this.category,
      images: images ?? this.images,
    );
  }
}