class Note {
  final String id;
  String title;
  String content;
  DateTime date;

  // Tambahan agar mirip UI referensi (chip tags + accent color)
  List<String> tags;
  int colorValue;

  Note({
    required this.id,
    required this.title,
    required this.content,
    required this.date,
    this.tags = const [],
    this.colorValue = 0xFF4F46E5, // default indigo
  });

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'title': title,
      'content': content,
      'date': date.toIso8601String(),
      'tags': tags,
      'colorValue': colorValue,
    };
  }

  factory Note.fromMap(Map<String, dynamic> map) {
    final rawTags = map['tags'];
    return Note(
      id: (map['id'] ?? '') as String,
      title: (map['title'] ?? '') as String,
      content: (map['content'] ?? '') as String,
      date: DateTime.parse(map['date'] as String),
      tags: rawTags is List ? rawTags.map((e) => e.toString()).toList() : <String>[],
      colorValue: (map['colorValue'] is int) ? map['colorValue'] as int : 0xFF4F46E5,
    );
  }
}
